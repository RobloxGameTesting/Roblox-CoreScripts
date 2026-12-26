local ChromeShared = script:FindFirstAncestor("ChromeShared")

local CorePackages = game:GetService("CorePackages")
local LocalizationService = game:GetService("LocalizationService")
local UserInputService = game:GetService("UserInputService")
local GamepadService = game:GetService("GamepadService")

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)

local AppCommonLib = require(CorePackages.Workspace.Packages.AppCommonLib)
local Localization = require(CorePackages.Workspace.Packages.InExperienceLocales).Localization

local Chrome = require(CorePackages.Workspace.Packages.Chrome)
local SideSheetOpenBehavior = Chrome.Enums.SideSheetOpenBehavior
local SideSheetPlacement = Chrome.Enums.SideSheetPlacement

local Signal = AppCommonLib.Signal
local FocusUtils = Chrome.FocusUtils
local FocusOnChromeSignal = FocusUtils.FocusOnChromeSignal
local FocusOffChromeSignal = FocusUtils.FocusOffChromeSignal
local ChromeUtils = require(ChromeShared.Service.ChromeUtils)
local LocalStore = require(ChromeShared.Service.LocalStore)
local ViewportUtil = require(ChromeShared.Service.ViewportUtil)
local WindowSizeSignal = require(ChromeShared.Service.WindowSizeSignal)
local ObservableValue = ChromeUtils.ObservableValue
local NotifySignal = ChromeUtils.NotifySignal
local AvailabilitySignal = ChromeUtils.AvailabilitySignal
local Constants = require(ChromeShared.Unibar.Constants)
local ShortcutService = require(ChromeShared.Service.ShortcutService)

local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls

local isInExperienceUIVREnabled = require(CorePackages.Workspace.Packages.SharedExperimentDefinition).isInExperienceUIVREnabled
local isPioneerLaunch = require(CorePackages.Workspace.Packages.PioneerUtils).isPioneerLaunch
local FFlagIntegrationsChromeShortcutTelemetry = require(ChromeShared.Parent.Flags.FFlagIntegrationsChromeShortcutTelemetry)
local defineFastFlag = game:DefineFastFlag("ChromeDeprecateMRUs", false)
local isSideSheetEnabled = require(CorePackages.Workspace.Packages.InExperienceSideSheetUtils.isSideSheetEnabled)
local FFlagEnableSideSheetWidgets = SharedFlags.FFlagEnableSideSheetWidgets
local FFlagAllowGrayUnsupportedFeatures = SharedFlags.FFlagAllowGrayUnsupportedFeatures
local FFlagKeepSideSheetOpenBesideMenu = SharedFlags.FFlagKeepSideSheetOpenBesideMenu
local FFlagSideSheetUnifiedMenuOrder = SharedFlags.FFlagSideSheetUnifiedMenuOrder
local FFlagEnableChromeWindowsNotInMenu = require(ChromeShared.Flags).FFlagEnableChromeWindowsNotInMenu
local FFlagChromeNineDotActivityIndicator = require(ChromeShared.Flags).FFlagChromeNineDotActivityIndicator

local InExperienceSideSheet = require(CorePackages.Workspace.Packages.InExperienceSideSheet)
local toggleSideSheet = InExperienceSideSheet.toggleSideSheet
local getSideSheetVisibility = InExperienceSideSheet.getSideSheetVisibility
local registerSideSheetIntegrations = InExperienceSideSheet.registerSideSheetIntegrations

local ChromeService = ({})
ChromeService.__index = ChromeService

ChromeService.AvailabilitySignal = ChromeUtils.AvailabilitySignalState
ChromeService.IntegrationStatus = {
	None = 0,
	Icon = 1,
	Window = 2,
}

function noop() end

local integration = {
	id = "div",
	label = "div",
	initialAvailability = ChromeService.AvailabilitySignal.Unavailable,
	availability = AvailabilitySignal.new(ChromeService.AvailabilitySignal.Unavailable),
	notification = NotifySignal.new(),
	components = {},
	hideNotificationCountWhileOpen = false,
	sideSheetPlacement = if isSideSheetEnabled then SideSheetPlacement.None else nil,
}

function createUnibarLayoutInfo(vector2: Vector2, vector2_2: Vector2): Rect
	return Rect.new(vector2, vector2 + vector2_2)
end

function ChromeService.new()
	local robloxLocaleId = LocalizationService.RobloxLocaleId
	local v = {
		_shortcutService = if FFlagEnableConsoleExpControls then ShortcutService.new() else nil,

		_layout = ChromeUtils.ObservableValue.new(createUnibarLayoutInfo(Vector2.zero, Vector2.zero)),
		_menuAbsolutePosition = Vector2.zero,
		_menuAbsoluteSizeOpen = Vector2.zero,
		_currentSubMenu = ChromeUtils.ObservableValue.new(nil),
		_selectedItem = ChromeUtils.ObservableValue.new(nil),
		_selectedItemIdx = 0,
		_integrations = {},
		_integrationsConnections = {},
		_integrationsStatus = {},
		_menuConfig = {},
		_subMenuConfig = {},
		_subMenuNotifications = {},
		_menuList = ObservableValue.new({}),
		_windowList = ObservableValue.new({}),
		_dragConnection = {},
		_windowPositions = ObservableValue.new({}),
		_totalNotifications = NotifySignal.new(true),
		_mostRecentlyUsedAndPinnedLimit = -1,
		_localization = Localization.new(robloxLocaleId),
		_localizedLabelKeys = {},
		_currentShortcutBar = ObservableValue.new(nil),

		_notificationIndicator = ObservableValue.new(nil),
		_nineDotActivityIndicatorVisible =
			if FFlagChromeNineDotActivityIndicator then ObservableValue.new(false) else nil,

		_nineDotActivityIndicatorKeys = if FFlagChromeNineDotActivityIndicator then {} else nil,
		_orderAlignment = ObservableValue.new(Enum.HorizontalAlignment.Left),

		_onIntegrationRegistered = Signal.new(),
		_onIntegrationActivated = Signal.new(),
		_onIntegrationStatusChanged = Signal.new(),
		_onIntegrationHovered = Signal.new(),
		_triggerMenuIcon = Signal.new(),
		_triggerVRToggleButton = if isInExperienceUIVREnabled then Signal.new() else nil,
		_topBarVisibility = if isInExperienceUIVREnabled then ObservableValue.new(nil) else nil,

		_inFocusNav = ObservableValue.new(false),
	}
	local self = setmetatable(v, ChromeService)

	ViewportUtil.viewport:connect(function(data)
		if defineFastFlag then
			self:updateWindowSizeSignals()
		else
			self:updateScreenSize(
				data.size,
				data.isMobileDevice,
				data.portraitOrientation,
				data.tinyPortrait
			)
		end
	end, true)

	if FFlagEnableConsoleExpControls then
		v._shortcutService.onShortcutBarChanged:connect(function(p)
			self._currentShortcutBar:set(p)
		end)
	end

	if FFlagChromeNineDotActivityIndicator then
		v._currentSubMenu:connect(function()
			self:updateNineDotActivityIndicatorVisible()
		end)
	end

	FocusOnChromeSignal:connect(function(selected)
		if selected and not v._subMenuConfig.nine_dot[selected] then
			self:setSelected(selected)
		end
		self:enableFocusNav()
	end)
	FocusOffChromeSignal:connect(function()
		self:disableFocusNav()
		if FFlagEnableConsoleExpControls then
			self:setShortcutBar(nil)
		end
	end)

	return self
end

function ChromeService:storeChromeInteracted()
	if LocalStore.isEnabled() then
		LocalStore.storeForLocalPlayer("ChromeInteracted3", true)
	end
end

function ChromeService:updateScreenSize(
	_: Vector2,
	isMobileDevice: boolean,
	portraitOrientation: boolean,
	tinyPortrait: boolean
)
	local mostRecentlyUsedAndPinnedLimit
	if isMobileDevice then
		mostRecentlyUsedAndPinnedLimit = if tinyPortrait
			then Constants.MOBILE_TINY_PORTRAIT_SLOTS - Constants.CORE_SLOTS
			elseif portraitOrientation then Constants.MOBILE_PORTRAIT_SLOTS - Constants.CORE_SLOTS
			else Constants.MOBILE_LANDSCAPE_SLOTS - Constants.CORE_SLOTS
	else
		mostRecentlyUsedAndPinnedLimit = Constants.NON_MOBILE_SLOTS - Constants.CORE_SLOTS
	end

	if mostRecentlyUsedAndPinnedLimit ~= self._mostRecentlyUsedAndPinnedLimit then
		self._mostRecentlyUsedAndPinnedLimit = mostRecentlyUsedAndPinnedLimit

		self:updateMenuList()
		self:updateNotificationTotals()
	end

	self:updateWindowSizeSignals()
end

function ChromeService:updateWindowSizeSignals()
	for _, integration in self._integrations do
		if integration.windowSize then
			integration.windowSize:updateConstraints()
		end
	end
end

function ChromeService:notificationIndicator()
	return self._notificationIndicator
end

function ChromeService:nineDotActivityIndicatorVisible()
	return self._nineDotActivityIndicatorVisible
end

function ChromeService:setNineDotActivityIndicatorVisible(key: string, visible: boolean)
	self._nineDotActivityIndicatorKeys[key] = if visible then true else nil
	self:updateNineDotActivityIndicatorVisible()
end

function ChromeService:updateNineDotActivityIndicatorVisible()
	local hasKey = next(self._nineDotActivityIndicatorKeys) ~= nil

	if self._currentSubMenu:get() == "nine_dot" then
		hasKey = false
	end

	self._nineDotActivityIndicatorVisible:set(hasKey)
end

function ChromeService:toggleSubMenu(key)
	if isSideSheetEnabled and toggleSideSheet then
		toggleSideSheet(true)
		return
	end

	if not self._subMenuConfig[key] then
		warn("Not a valid subMenuId:" .. key)
		return
	end

	if self._currentSubMenu:get() == key then
		self._currentSubMenu:set(nil)
	else
		self._currentSubMenu:set(key)
	end
end

function ChromeService:currentSubMenu()
	return self._currentSubMenu
end

function ChromeService:inFocusNav()
	return self._inFocusNav
end

function ChromeService:enableFocusNav()
	if GamepadService.GamepadCursorEnabled then
		return
	end
	if not self._inFocusNav:get() then
		self._inFocusNav:set(true)
	end

	if FFlagEnableConsoleExpControls then
		self:setShortcutBar(Constants.UNIBAR_SHORTCUTBAR_ID)
	end
end

function ChromeService:disableFocusNav()
	if GamepadService.GamepadCursorEnabled then
		return
	end
	if self._inFocusNav:get() then
		self._inFocusNav:set(false)
		self._selectedItem:set(nil)

		self._currentSubMenu:set(nil)
	end
end

function ChromeService:toggleWindow(key)
	local window = self._integrations[key].components.Window
	if window then
		if
			not self._integrationsStatus[key]
			or self._integrationsStatus[key] == ChromeService.IntegrationStatus.None
			or self._integrationsStatus[key] == ChromeService.IntegrationStatus.Icon
		then
			self._integrationsStatus[key] = ChromeService.IntegrationStatus.Window
		else
			self._integrationsStatus[key] = ChromeService.IntegrationStatus.Icon
		end
		self._onIntegrationStatusChanged:fire(key, self._integrationsStatus[key])
	end

	if LocalStore.isEnabled() and self._integrations[key] and self._integrations[key].persistWindowState then
		local loaded = LocalStore.loadForLocalPlayer("ChromeWindowStatus") or {}
		loaded[key] = self._integrationsStatus[key] == ChromeService.IntegrationStatus.Window
		LocalStore.storeForLocalPlayer("ChromeWindowStatus", loaded)
	end

	self:updateMenuList()
end

function ChromeService:isWindowOpen(key)
	local window = self._integrations[key].components.Window
	return window and self._integrationsStatus[key] == ChromeService.IntegrationStatus.Window
end
function ChromeService:menuList()
	return self._menuList
end

function ChromeService:windowList()
	return self._windowList
end

function ChromeService:dragConnection(key)
	if self._integrations[key] then
		return self._dragConnection[key]
	end
	return nil
end

function ChromeService:updateLocalization(state)
	self._localizedLabelKeys[state.id] = {}

	self._localizedLabelKeys[state.id].label = state.label
	local label = state.label
	local success, result = pcall(function()
		label = self._localization:Format(label)
	end)
	if not success then
		label = state.label
		warn(result)
	end

	state.label = label

	if state.secondaryAction then
		self._localizedLabelKeys[state.id].secondaryActionLabel = state.secondaryAction.label
		local label2 = state.secondaryAction.label
		local success2, result2 = pcall(function()
			label2 = self._localization:Format(label2)
		end)
		if not success2 then
			label2 = state.secondaryAction.label
			warn(result2)
		end
		state.secondaryAction.label = label2
	end

	return state
end

function ChromeService:register(state)
	if self._integrations[state.id] then
		warn(string.format(state.id .. "already registered", debug.traceback()))
		for _, v in self._integrationsConnections[state.id] do
			v:disconnect()
		end
	end

	self._integrationsConnections[state.id] = {}
	local integrationsConnection = self._integrationsConnections[state.id]

	if isSideSheetEnabled then
		if state.sideSheetPlacement == nil then
			state.sideSheetPlacement = SideSheetPlacement.BelowFold
		end
		if FFlagKeepSideSheetOpenBesideMenu and state.sideSheetOpenBehavior == nil then
			state.sideSheetOpenBehavior = SideSheetOpenBehavior.CloseSheet
		end
	end

	if state.initialAvailability == nil then
		state.initialAvailability = ChromeService.AvailabilitySignal.Unavailable
	end

	if state.availability == nil then
		state.availability = AvailabilitySignal.new(
			state.initialAvailability or ChromeService.AvailabilitySignal.Unavailable
		)
	end

	if state.notification == nil then
		state.notification = NotifySignal.new()
	end

	if state.components == nil then
		state.components = {}
	end

	if state.availability then
		integrationsConnection[#integrationsConnection + 1] = state.availability:connect(function()
			self:availabilityChanged(state)
		end)
	end

	if state.notification and not state.notification:excludeFromTotalCounts() then
		integrationsConnection[#integrationsConnection + 1] = state.notification:connect(function()
			self:updateNotificationTotals()
		end)
	end

	if state.windowSize == nil and state.components and state.components.Window then
		state.windowSize = WindowSizeSignal.new()
	end

	if ChromeService:getWindowStatusFromStore(state.id) and state.persistWindowState or state.windowDefaultOpen then
		self._integrationsStatus[state.id] = ChromeService.IntegrationStatus.Window
		self._onIntegrationStatusChanged:fire(state.id, self._integrationsStatus[state.id])
	end

	local windowPosition = UDim2.fromOffset(Constants.MENU_ICON_SCREEN_SIDE_OFFSET, Constants.WINDOW_DEFAULT_PADDING)
	if state.startingWindowPosition then
		if state.persistWindowState then
			windowPosition = self:getWindowPositionFromStore(state.id) or state.startingWindowPosition
		else
			windowPosition = state.startingWindowPosition
		end
	end
	self._windowPositions[state.id] = windowPosition

	state = self:updateLocalization(state)

	local state2 = state
	self._integrations[state.id] = state2

	if FFlagEnableConsoleExpControls and state.selected then
		integrationsConnection[#integrationsConnection + 1] = self:selectedItem():connect(function(id)
			if state2.id == id then
				if GamepadService.GamepadCursorEnabled then
					return
				end
				state.selected(state2)
			end
		end)
	end

	return state2
end

function ChromeService:createIconProps(id, value: number?)
	local order = value or 0
	if self._integrations[id] then
		return {
			id = id,
			children = {},
			order = order,
			component = self._integrations[id].components.Icon,
			integration = self._integrations[id],
			isDivider = false,
			activated = function()
				self:activate(id)
			end,
		}
	end
	return {
		id = id,
		children = {},
		order = order,
		activated = noop,
		integration = integration,
	}
end

function ChromeService:createWidgetProps(id, order: number?)
	local integration = self._integrations[id]
	if not integration or not integration.components.Widget then
		return nil
	end

	return {
		id = id,
		children = {},
		order = order or 0,
		component = integration.components.Widget,
		integration = integration,
		activated = noop,
	}
end

function ChromeService:isIntegrationValid(key)
	local integration = self._integrations[key]
	if integration then
		local availability = integration.availability
		return availability and availability:get() ~= ChromeService.AvailabilitySignal.Unavailable
	end
	return false
end

function ChromeService:updateMenuList()
	local count = 0
	local order = 0

	local function iconProps(item) -- 1 equivalent call inferred from this helper
		order += 1
		return self:createIconProps(item, order)
	end

	local function windowProps(id)
		order += 1
		if self._integrations[id] then
			return {
				id = id,
				children = {},
				order = order,
				component = self._integrations[id].components.Window,
				activated = noop,
				integration = self._integrations[id],
			}
		end
		return {
			id = id,
			children = {},
			order = order,
			activated = noop,
			integration = integration,
		}
	end

	local function divider(_)
		count += 1
		order += 1
		return {
			id = "DIV" .. count,
			order = order,
			isDivider = true,
			children = {},
			activated = noop,
			integration = integration,
		}
	end

	local function collectMenu(menuConfig, p, list)
		local count2 = 0
		for k, item in pairs(menuConfig) do
			if type(item) == "table" then
				if not #p.children then
					table.insert(p.children, divider(count))
				end
				if collectMenu(item, p, list) > 0 then
					table.insert(p.children, divider(count))
				end
			else
				if typeof(item) ~= "string" then
					error(`Only tables or strings should be passed into the items list, received {item} (at key {k})`)
				end

				if not isSideSheetEnabled and self._subMenuConfig[item] then
					if self:isIntegrationValid(item) then
						local child = iconProps(item) -- inferred equivalent call
						count2 += 1
						collectMenu(self._subMenuConfig[item], child, list)
						if #child.children > 0 then
							table.insert(p.children, child)
						end
					end
				elseif self:isIntegrationValid(item) then
					local windowOpen = self:isWindowOpen(item)
					if windowOpen then
						table.insert(list, windowProps(item))
					end

					table.insert(p.children, iconProps(item))
					count2 += 1
				end
			end
		end

		return count2
	end

	local v = { children = {} }
	local list = {}
	collectMenu(self._menuConfig, v, list)

	if #v.children and v.children[#v.children] and v.children[#v.children].isDivider then
		table.remove(v.children, #v.children)
	end

	if FFlagEnableChromeWindowsNotInMenu then
		local idSet = {}
		for _, item in list do
			idSet[item.id] = true
		end
		for k, _ in self._integrations do
			if self:isWindowOpen(k) and not idSet[k] then
				table.insert(list, windowProps(k))
			end
		end
	end

	self._menuList:set(v.children)
	self._windowList:set(list)
	self:repairSelected()
end

if isSideSheetEnabled then
	function ChromeService:updateSideSheet()
		local count = 0
		local aboveFoldIntegrations = {}
		local unibarIntegrations = {}
		local belowFoldIntegrations = {}
		local sessionActionIntegrations = {}
		local scrollableContentTopWidgetIntegrations = {}
		local scrollableContentBottomWidgetIntegrations = {}

		local function addIntegration(id)
			local integration = self._integrations[id]

			if
				not integration
				or integration.sideSheetPlacement == SideSheetPlacement.None
				or not self:isIntegrationValid(id)
			then
				return
			end

			if integration.sideSheetPlacement == SideSheetPlacement.Unibar then
				table.insert(unibarIntegrations, self:createIconProps(id, count))
			elseif
				integration.sideSheetPlacement == SideSheetPlacement.BelowFold
				or FFlagSideSheetUnifiedMenuOrder and integration.sideSheetPlacement == SideSheetPlacement.AboveFold
			then
				table.insert(belowFoldIntegrations, self:createIconProps(id, count))
			elseif integration.sideSheetPlacement == SideSheetPlacement.AboveFold then
				table.insert(aboveFoldIntegrations, self:createIconProps(id, count))
			elseif integration.sideSheetPlacement == SideSheetPlacement.SessionAction then
				table.insert(sessionActionIntegrations, self:createIconProps(id, count))
			elseif integration.sideSheetPlacement == SideSheetPlacement.ScrollableContentTop then
				if FFlagEnableSideSheetWidgets or isPioneerLaunch() then
					local widgetProps = self:createWidgetProps(id, count)
					if widgetProps then
						table.insert(scrollableContentTopWidgetIntegrations, widgetProps)
					end
				end
			elseif
				integration.sideSheetPlacement == SideSheetPlacement.ScrollableContentBottom
				and (FFlagEnableSideSheetWidgets or isPioneerLaunch())
			then
				local widgetProps = self:createWidgetProps(id, count)
				if widgetProps then
					table.insert(scrollableContentBottomWidgetIntegrations, widgetProps)
				end
			end
		end

		for _, value in self._menuConfig do
			for _, id in value do
				count += 1
				addIntegration(id)
			end
		end

		for _, value in self._subMenuConfig do
			for _, id in value do
				count += 1
				addIntegration(id)
			end
		end

		registerSideSheetIntegrations({
			unibarIntegrations = unibarIntegrations,
			aboveFoldIntegrations = aboveFoldIntegrations,
			belowFoldIntegrations = belowFoldIntegrations,
			sessionActionIntegrations = sessionActionIntegrations,
			scrollableContentTopWidgetIntegrations = scrollableContentTopWidgetIntegrations,
			scrollableContentBottomWidgetIntegrations = scrollableContentBottomWidgetIntegrations,
		})
	end
end

function ChromeService:availabilityChanged(_)
	self:updateNotificationTotals()
	self:updateMenuList()
	if isSideSheetEnabled then
		self:updateSideSheet()
	end
end

function ChromeService:subMenuNotifications(key)
	if not self._subMenuNotifications[key] then
		self._subMenuNotifications[key] = NotifySignal.new(true)
	end
	return self._subMenuNotifications[key]
end

function ChromeService:totalNotifications()
	return self._totalNotifications
end

function ChromeService:onIntegrationRegistered()
	return self._onIntegrationRegistered
end

function ChromeService:onIntegrationActivated()
	return self._onIntegrationActivated
end

function ChromeService:onIntegrationHovered()
	return self._onIntegrationHovered
end

function ChromeService:onIntegrationStatusChanged()
	return self._onIntegrationStatusChanged
end

function ChromeService:integrations()
	return self._integrations
end

function ChromeService:updateNotificationTotals()
	local sum = 0
	for _, integration in self._integrations do
		if
			integration.availability:get() ~= ChromeService.AvailabilitySignal.Unavailable
			and integration.availability:get() ~= ChromeService.AvailabilitySignal.Pinned
			and not integration.notification:excludeFromTotalCounts()
		then
			local notificationValue = integration.notification:get()
			if notificationValue and notificationValue.type == "count" then
				assert(typeof(notificationValue.value) == "number", "Expected count value to be number")
				sum += notificationValue.value
			end
		end
	end
	self._totalNotifications:fireCount(sum)

	for k, subMenuNotification in self._subMenuNotifications do
		local menu = self:withinCurrentTopLevelMenu(k)
		local sum2 = 0

		if menu then
			for _, child in menu.children do
				local menu2 = self:withinCurrentTopLevelMenu(child.id)

				if
					not menu2
					and child.integration.availability:get() ~= ChromeService.AvailabilitySignal.Unavailable
					and not child.integration.notification:excludeFromTotalCounts()
				then
					local notificationValue = child.integration.notification:get()
					if notificationValue and notificationValue.type == "count" then
						assert(typeof(notificationValue.value) == "number", "Expected count value to be number")
						sum2 += notificationValue.value
					end
				end
			end
			subMenuNotification:fireCount(sum2)
		end
	end
end

function ChromeService:configureMenu(menuConfig)
	self._menuConfig = menuConfig
	self:updateNotificationTotals()
	self:updateMenuList()
end

function ChromeService:configureSubMenu(key, p)
	self._subMenuConfig[key] = p
	if not self._subMenuNotifications[key] then
		self._subMenuNotifications[key] = NotifySignal.new(true)
	end
	self:updateNotificationTotals()
	self:updateMenuList()
	if isSideSheetEnabled then
		self:updateSideSheet()
	end
end

if FFlagEnableConsoleExpControls then
	function ChromeService:registerShortcut(p)
		self._shortcutService:registerShortcut(p)
		local shortcut = self._shortcutService:getShortcut(p.id)
		if shortcut.integration and self._integrations[shortcut.integration] then
			local integration = self._integrations[shortcut.integration]
			if integration.availability:get() == ChromeService.AvailabilitySignal.Unavailable then
				shortcut.availability:unavailable()
			end
			integration.availability:connect(function()
				local availabilityValue = integration.availability:get()
				if availabilityValue == ChromeService.AvailabilitySignal.Unavailable then
					shortcut.availability:unavailable()
				elseif
					availabilityValue == ChromeService.AvailabilitySignal.Available
					or availabilityValue == ChromeService.AvailabilitySignal.Pinned
				then
					shortcut.availability:available()
				end
			end)
		end
	end

	function ChromeService:activateShortcut(p)
		local shortcut = self._shortcutService:getShortcut(p)
		if shortcut.integration then
			if shortcut.activated then
				if FFlagIntegrationsChromeShortcutTelemetry then
					self._shortcutService:activateShortcut(p)
					self._onIntegrationActivated:fire(shortcut.integration, { fromShortcut = true })
				end
			elseif FFlagIntegrationsChromeShortcutTelemetry then
				self:activate(shortcut.integration, { fromShortcut = true })
			else
				self:activate(shortcut.integration)
			end
		else
			self._shortcutService:activateShortcut(p)
		end
	end

	function ChromeService:configureShortcutBar(options, p)
		self._shortcutService:configureShortcutBar(options, p)
	end

	function ChromeService:setShortcutBar(shortcutBar)
		self._shortcutService:setShortcutBar(shortcutBar)
	end

	function ChromeService:getCurrentShortcutBar()
		return self._currentShortcutBar
	end

	function ChromeService:getShortcutsFromBar(currentShortcutBar)
		return self._shortcutService:getShortcutsFromBar(currentShortcutBar, self._integrations)
	end

	function ChromeService:getCurrentShortcuts()
		return self:getShortcutsFromBar(self._currentShortcutBar:get())
	end

	function ChromeService:onShortcutBarChanged()
		return self._shortcutService.onShortcutBarChanged
	end

	function ChromeService:selectMenuIcon()
		self._triggerMenuIcon:fire()
	end

	function ChromeService:onTriggerMenuIcon()
		return self._triggerMenuIcon
	end

	function ChromeService:setHideShortcutBar(p, flag: boolean?)
		self._shortcutService:setHideShortcutBar(p, flag)
	end

	function ChromeService:getHideShortcutBar()
		return self._shortcutService:getHideShortcutBar()
	end
end

if isInExperienceUIVREnabled then
	function ChromeService:onTriggerVRToggleButton()
		return self._triggerVRToggleButton
	end

	function ChromeService:showTopBar()
		return self._topBarVisibility:get()
	end

	function ChromeService:getTopBarVisibiity()
		return self._topBarVisibility
	end

	function ChromeService:connectTopBarVisibility(topBarVisibility)
		self._topBarVisibility = topBarVisibility
	end
end

function ChromeService:gesture(key, connection, inputObject)
	if self._integrations[key] then
		self._dragConnection[key] = {
			connection = connection,
			inputObject = inputObject,
		}
	end
end

function ChromeService:withinCurrentTopLevelMenu(id)
	local menuList = self._menuList:get()
	for k, menu in menuList do
		if menu.id == id then
			return menu, k
		end
	end
	return nil, 0
end

function ChromeService:withinCurrentSubmenu(id): boolean
	local currentSubMenu = self._currentSubMenu:get()
	if not currentSubMenu then
		return false
	end

	local menuList = self._menuList:get()

	local children
	for _, menu in menuList do
		if menu.id == currentSubMenu then
			children = menu.children
			break
		end
	end

	if not children then
		return false
	end

	for _, child in children do
		if child.id == id then
			return true
		end
	end

	return false
end

if isSideSheetEnabled then
	function ChromeService:withinOpenSideSheet(id): boolean
		if not getSideSheetVisibility() then
			return false
		end

		for _, integration in self._integrations do
			if integration.id == id and integration.sideSheetPlacement ~= SideSheetPlacement.None then
				return true
			end
		end

		return false
	end
end

function ChromeService:windowPosition(key)
	return self._windowPositions[key]
end

function ChromeService:updateWindowPosition(key, windowPosition: UDim2)
	if LocalStore.isEnabled() and self._integrations[key] and self._integrations[key].persistWindowState then
		local loaded = LocalStore.loadForLocalPlayer("ChromeWindowPosition") or {}

		loaded[key] = {
			windowPosition.X.Scale,
			windowPosition.X.Offset,
			windowPosition.Y.Scale,
			windowPosition.Y.Offset,
		}
		LocalStore.storeForLocalPlayer("ChromeWindowPosition", loaded)
	end

	self._windowPositions[key] = windowPosition
end

function ChromeService:getWindowStatusFromStore(id)
	if LocalStore.isEnabled() then
		local loaded = LocalStore.loadForLocalPlayer("ChromeWindowStatus") or {}
		return loaded[id] or false
	end

	return nil
end

function ChromeService:getWindowPositionFromStore(id): UDim2?
	if LocalStore.isEnabled() then
		local loaded = LocalStore.loadForLocalPlayer("ChromeWindowPosition") or {}
		local v = loaded[id] or nil
		return if v then UDim2.new(v[1], v[2], v[3], v[4]) else nil
	end

	return nil
end

function ChromeService:activate(key, p)
	local message

	if self._integrations[key] then
		local integration = self._integrations[key]
		if FFlagAllowGrayUnsupportedFeatures and integration.isDisabled then
			if integration.disabledActivated then
				integration.disabledActivated(integration)
			end
			return
		end

		local activated = self._integrations[key].activated
		if FFlagIntegrationsChromeShortcutTelemetry then
			self._onIntegrationActivated:fire(key, p)
		else
			self._onIntegrationActivated:fire(key)
		end

		self:storeChromeInteracted()

		if activated then
			local success, result = pcall(function()
				activated(self._integrations[key])
				if not FFlagEnableConsoleExpControls then
					self:disableFocusNav()
				end
			end)
			if not success then
				warn("ChromeService: activate error thrown for " .. key)
				message = result
			end
		else
			if self._subMenuConfig[key] then
				self:toggleSubMenu(key)
			end
			self:toggleWindow(key)
		end

		if self._currentSubMenu:get() ~= key then
			self._currentSubMenu:set(nil)
		end
	end
	if message then
		error(message)
	end
end

function ChromeService:selectedItem()
	return self._selectedItem
end

function ChromeService:setSelected(value: string?)
	local menu, selectedItemIdx = self:withinCurrentTopLevelMenu(value or "")
	if not menu then
		return
	end

	local lastInputType = UserInputService:GetLastInputType()
	local isMouseButton1 = lastInputType == Enum.UserInputType.MouseButton1 or lastInputType == Enum.UserInputType.Touch

	local currentSubMenu = self._currentSubMenu:get()
	if currentSubMenu and currentSubMenu ~= value and not isMouseButton1 then
		self:toggleSubMenu(currentSubMenu)
	end

	self._selectedItemIdx = selectedItemIdx
	self._selectedItem:set(value)
end

function ChromeService:setSelectedByOffset(selectedByOffset: number)
	local menuList = self._menuList:get()
	local _, v = self:withinCurrentTopLevelMenu(self._selectedItem:get() or "")
	if v > 0 then
		v = math.clamp(v + selectedByOffset, 1, #menuList)
		self:setSelected(menuList[v].id)
	end
end

function ChromeService:repairSelected()
	local selectedItem = self._selectedItem:get()
	if selectedItem then
		local _, value = self:withinCurrentTopLevelMenu(self._selectedItem:get() or "")
		if value == 0 then
			value = self._selectedItemIdx
		end
		local menuList = self._menuList:get()
		value = math.clamp(value, 1, #menuList)
		self:setSelected(menuList[value].id)
	end
end
function ChromeService:configureOrderAlignment(options)
	if self._orderAlignment:get() ~= options then
		self._orderAlignment:set(options)
		self:updateMenuList()
	end
end

function ChromeService:orderAlignment()
	return self._orderAlignment
end

function ChromeService:setMenuAbsolutePosition(menuAbsolutePosition: Vector2)
	if menuAbsolutePosition ~= self._menuAbsolutePosition then
		self._menuAbsolutePosition = menuAbsolutePosition
		self._layout:set(createUnibarLayoutInfo(menuAbsolutePosition, self._menuAbsoluteSizeOpen))
	end
end

function ChromeService:setMenuAbsoluteSize(menuAbsoluteSizeOpen: Vector2)
	if menuAbsoluteSizeOpen ~= self._menuAbsoluteSizeOpen then
		self._menuAbsoluteSizeOpen = menuAbsoluteSizeOpen
		self._layout:set(createUnibarLayoutInfo(self._menuAbsolutePosition, menuAbsoluteSizeOpen))
	end
end

function ChromeService:layout()
	return self._layout
end

return ChromeService