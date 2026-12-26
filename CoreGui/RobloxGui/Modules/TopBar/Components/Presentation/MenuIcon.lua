local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local VRService = game:GetService("VRService")
local GamepadService = game:GetService("GamepadService")
local ContextActionService = game:GetService("ContextActionService")

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls
local FFlagReduceTopBarInsetsWhileHidden = SharedFlags.FFlagReduceTopBarInsetsWhileHidden
local FFlagShowUnibarOnVirtualCursor = SharedFlags.FFlagShowUnibarOnVirtualCursor
local FFlagAddUILessMode = SharedFlags.FFlagAddUILessMode
local FIntAddUILessModeVariant = SharedFlags.FIntAddUILessModeVariant

local Signals = require(CorePackages.Packages.Signals)
local Display = require(CorePackages.Workspace.Packages.Display)

local Roact = require(CorePackages.Packages.Roact)
local React = require(CorePackages.Packages.React)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)
local UIBlox = require(CorePackages.Packages.UIBlox)
local Images = UIBlox.App.ImageSet.Images
local withTooltip = UIBlox.App.Dialog.TooltipV2.withTooltip
local TooltipOrientation = UIBlox.App.Dialog.Enum.TooltipOrientation
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Chrome = RobloxGui.Modules.Chrome
local FocusUtils = require(CorePackages.Workspace.Packages.Chrome).FocusUtils
local Enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled

local isInExperienceUIVREnabled = require(CorePackages.Workspace.Packages.SharedExperimentDefinition).isInExperienceUIVREnabled
local Service =
	if Enabled() and (FFlagEnableConsoleExpControls or isInExperienceUIVREnabled) then require(Chrome.Service) else nil
local Constants =
	if Enabled() and FFlagEnableConsoleExpControls then require(Chrome.ChromeShared.Unibar.Constants) else nil
local TenFootInterface = require(RobloxGui.Modules.TenFootInterface)
local isNewInGameMenuEnabled = require(RobloxGui.Modules.isNewInGameMenuEnabled)
local InGameMenuConstants = require(RobloxGui.Modules.InGameMenuConstants)
local PlayerListManager = require(RobloxGui.Modules.PlayerList.PlayerListManager)
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
local BadgeOver12 = require(script.Parent.BadgeOver12)
local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local Stores = CoreGuiCommon.Stores
local Signals2 = require(CorePackages.Packages.Signals)
local SettingsShowSignal = require(CorePackages.Workspace.Packages.CoreScriptsCommon).SettingsShowSignal
local createEffect = Signals2.createEffect

local VRHub = require(CorePackages.Workspace.Packages.VrCommon).VRHub

local isSubjectToDesktopPolicies = SharedFlags.isSubjectToDesktopPolicies

local ExternalEventConnection = require(CorePackages.Workspace.Packages.RoactUtils).ExternalEventConnection

local CoreGuiCommon2 = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local FFlagTopBarSignalizeKeepOutAreas = CoreGuiCommon2.Flags.FFlagTopBarSignalizeKeepOutAreas
local defineFastFlag = game:DefineFastFlag("EnableReferralRewardTooltip", false)
local FFlagTopBarSignalizeMenuOpen = CoreGuiCommon2.Flags.FFlagTopBarSignalizeMenuOpen
local FFlagTopBarDeprecateDisplayOptionsRodux = require(script.Parent.Parent.Parent.Flags.FFlagTopBarDeprecateDisplayOptionsRodux)

local parent = script.Parent.Parent
local actions = parent.Parent.Actions
local Constants2 = require(parent.Parent.Constants)
local SetGamepadMenuOpen = require(actions.SetGamepadMenuOpen)
local SetKeepOutArea = require(actions.SetKeepOutArea)
local menuIconHoveredSignal = require(script.Parent.menuIconHoveredSignal)
local GamepadConnector =
	if not FFlagEnableConsoleExpControls or Enabled() then require(script.Parent.Parent.GamepadConnector) else nil

local InGameMenuInit
if isNewInGameMenuEnabled() then
	InGameMenuInit = require(RobloxGui.Modules.InGameMenuInit)
end

local isNewTiltIconEnabled = require(RobloxGui.Modules.isNewTiltIconEnabled)

local TooltipCallout
local isSpatial
local Panel3DInSpatialUI
local panelType
local SPATIAL_TOOLTIP_SPACING

local fn
if isInExperienceUIVREnabled then
	isSpatial = require(CorePackages.Workspace.Packages.AppCommonLib).isSpatial
	TooltipCallout = UIBlox.App.Dialog.TooltipCallout
	local VrSpatialUi = require(CorePackages.Workspace.Packages.VrSpatialUi)
	local uiManager = VrSpatialUi.UIManager
	Panel3DInSpatialUI = VrSpatialUi.Panel3DInSpatialUI
	panelType = VrSpatialUi.Constants.PanelType
	SPATIAL_TOOLTIP_SPACING = VrSpatialUi.Constants.SPATIAL_TOOLTIP_SPACING
	fn = function(): boolean
		if isInExperienceUIVREnabled and isSpatial() then
			local result = Service:showTopBar()
			local bottomBarInteractionOnAnimationSupported = uiManager.getInstance():isBottomBarInteractionOnAnimationSupported()
			return not result and not bottomBarInteractionOnAnimationSupported
		end
		return false
	end
end

local IconButton = require(script.Parent.IconButton)

local withReferralRewardTooltipInfo = require(script.Parent.withReferralRewardTooltipInfo)

local MenuIcon = Roact.PureComponent:extend("MenuIcon")

local enabled = Enabled()
local v = if enabled then 0.65 else 0.4
local hotkeyCodes = { Enum.KeyCode.Escape }

MenuIcon.validateProps = t.strictInterface({
	layoutOrder = t.integer,
	setGamepadMenuOpen = if FFlagTopBarDeprecateDisplayOptionsRodux then nil else t.callback,
	iconScale = if FFlagTopBarSignalizeMenuOpen then nil else t.optional(t.number),
	onAreaChanged = t.optional(t.callback),
	showBadgeOver12 = t.optional(t.boolean),
	menuIconRef = if Enabled() and FFlagEnableConsoleExpControls then t.optional(t.any) else nil,
	unibarMenuRef = if Enabled() and FFlagEnableConsoleExpControls then t.optional(t.any) else nil,
	referralRewardTooltipText = t.optional(t.string),
})

function MenuIcon:init()
	self:setState({
		vrShowMenuIcon = false,
		showTooltip = false,
		isHovering = false,
		clickLatched = if enabled then false else nil,
		enableFlashingDot = false,
	})
	self.disposeUiScaleEffect = Signals2.createEffect(function(p)
		local displayStore = Display.GetDisplayStore(p)
		self:setState({ UiScale = displayStore.getUIScale(p) })
	end)

	if FFlagTopBarSignalizeMenuOpen then
		SettingsShowSignal:connect(function(tiltMenuOpen)
			self:setState({ tiltMenuOpen = tiltMenuOpen })
		end)
	end

	if not Enabled() then
		task.spawn(function()
			self:setState({ enableFlashingDot = true })
		end)
	end

	function self.menuIconActivated()
		self:setState({
			showTooltip = false,
			isHovering = if enabled then nil else false,
			clickLatched = if enabled then true else nil,
		})

		if isInExperienceUIVREnabled then
			if fn() then
				return
			end
			local SettingsHub = require(RobloxGui.Modules.Settings.SettingsHub)
			if FFlagAddUILessMode then
				SettingsHub:ToggleVisibility(nil, InGameMenuConstants.AnalyticsMenuOpenTypes.TopbarButton)
			else
				SettingsHub:ToggleVisibility(InGameMenuConstants.AnalyticsMenuOpenTypes.TopbarButton)
			end
		elseif
			VRService.VREnabled and (VRHub.ShowTopBar or GamepadService.GamepadCursorEnabled)
			or isNewInGameMenuEnabled()
		then
			InGameMenuInit.openInGameMenu(InGameMenuConstants.MainPagePageKey)
		else
			local SettingsHub = require(RobloxGui.Modules.Settings.SettingsHub)
			if FFlagAddUILessMode then
				SettingsHub:ToggleVisibility(nil, InGameMenuConstants.AnalyticsMenuOpenTypes.TopbarButton)
			else
				SettingsHub:ToggleVisibility(InGameMenuConstants.AnalyticsMenuOpenTypes.TopbarButton)
			end
		end
	end
	function self.fireMenuIconHoveredSignal(p)
		menuIconHoveredSignal:fire(p)
	end
	function self.menuIconOnHover()
		if isInExperienceUIVREnabled and fn() then
			return
		end
		if enabled then
			self:setState({ isHovering = true })
			self.fireMenuIconHoveredSignal(true)

			delay(v, function()
				if self.state.isHovering and not self.state.clickLatched then
					if isInExperienceUIVREnabled and fn() then
						return
					end
					self:setState({ showTooltip = true })
				end
			end)
		else
			self.fireMenuIconHoveredSignal(false)
		end

		if isNewInGameMenuEnabled() then
			if not isSubjectToDesktopPolicies() then
				return
			end
			InGameMenuInit.openInGameMenu(InGameMenuConstants.InitalPageKey)
			InGameMenuInit.setMenuIconTooltipOpen(false)
		end
	end

	function self.menuIconOnHoverEnd()
		self:setState({
			showTooltip = false,
			isHovering = false,
			clickLatched = if enabled then false else nil,
		})
	end

	function self.showTopBarCallback()
		if self.state.vrShowMenuIcon ~= false then
			self:setState({ vrShowMenuIcon = false })
		end
	end

	if Enabled() and FFlagEnableConsoleExpControls then
		function self.onMenuIconSelectionChanged(_, flag: boolean, _, p)
			if FFlagEnableConsoleExpControls then
				if GamepadService.GamepadCursorEnabled then
					return
				end
				if
					(not FFlagShowUnibarOnVirtualCursor or not GamepadService.GamepadCursorEnabled)
					and p
					and string.find(p.Name, Constants.ICON_NAME_PREFIX)
				then
					Service:enableFocusNav()
				end
				FocusUtils.MenuIconSelectedSignal:set(flag)
			else
				local function unfocusTilt(_, userInputState, _)
					if
						not FFlagEnableConsoleExpControls and userInputState == Enum.UserInputState.End
						or FFlagEnableConsoleExpControls and userInputState == Enum.UserInputState.Begin
					then
						GuiService.SelectedCoreObject = nil
						return Enum.ContextActionResult.Sink
					end

					return Enum.ContextActionResult.Pass
				end

				if flag then
					ContextActionService:BindCoreAction("Unfocus_Tilt", unfocusTilt, false, Enum.KeyCode.ButtonB)
				else
					ContextActionService:UnbindCoreAction("Unfocus_Tilt")

					if
						(not FFlagShowUnibarOnVirtualCursor or not GamepadService.GamepadCursorEnabled)
						and p
						and string.find(p.Name, Constants.ICON_NAME_PREFIX)
					then
						Service:enableFocusNav()
					end
				end
			end
		end
	end

	if
		(if FFlagEnableConsoleExpControls then Enabled() and GamepadConnector else Enabled)
		and FFlagEnableConsoleExpControls
	then
		local showTopBar = GamepadConnector:getShowTopBar()

		self.showIcon, self.setShowIcon = Roact.createBinding(showTopBar:get())

		if FFlagReduceTopBarInsetsWhileHidden then
			self.priorAbsolutePosition = Vector2.zero
			self.priorAbsoluteSize = Vector2.zero
		end

		showTopBar:connect(function()
			local showIcon = showTopBar:get()
			self.setShowIcon(showIcon)

			if FFlagReduceTopBarInsetsWhileHidden then
				if showIcon then
					self.props.onAreaChanged(
						Constants2.MenuIconKeepOutAreaId,
						self.priorAbsolutePosition,
						self.priorAbsoluteSize
					)
				else
					self.props.onAreaChanged(Constants2.MenuIconKeepOutAreaId, Vector2.zero, Vector2.zero)
				end
			end
		end)
	end

	if Enabled() and FFlagEnableConsoleExpControls then
		Service:onTriggerMenuIcon():connect(function()
			GuiService.SelectedCoreObject = self.props.menuIconRef:getValue()
			FocusUtils.MenuIconSelectedSignal:set(true)
		end)
	end

	if FFlagAddUILessMode and FIntAddUILessModeVariant ~= 0 and Stores.GetUILessStore then
		self.uiLessStore = Stores.GetUILessStore(false)

		if self.uiLessStore.getUILessModeEnabled(false) then
			self.showIcon, self.setShowIcon = Roact.createBinding(true)

			self.priorAbsolutePosition = Vector2.zero
			self.priorAbsoluteSize = Vector2.zero

			self.disposeEffect = createEffect(function(p)
				local uiVisible = self.uiLessStore.getUIVisible(p)
				self.setShowIcon(uiVisible)

				if uiVisible then
					self.props.onAreaChanged(
						Constants2.MenuIconKeepOutAreaId,
						self.priorAbsolutePosition,
						self.priorAbsoluteSize
					)
				else
					self.props.onAreaChanged(Constants2.MenuIconKeepOutAreaId, Vector2.zero, Vector2.zero)
				end
			end)
		end
	end
end

function MenuIcon:renderWithTooltipCompat(state, state2, callback)
	if isInExperienceUIVREnabled and isSpatial() then
		local function fn2(guiObject)
			self:setState({
				triggerPointSize = guiObject.AbsoluteSize,
				triggerPointPosition = guiObject.AbsolutePosition,
			})
		end
		local createElement = React.createElement
		local fragment = React.Fragment

		local children = {}
		if state2.active and self.state.triggerPointSize and Panel3DInSpatialUI then
			children.VRSpatialTooltip = React.createElement(Panel3DInSpatialUI, {
				panelType = panelType.ToolTipsContainer,
				renderFunction = function(p)
					return React.createElement(TooltipCallout, {
						textAlignment = Enum.TextXAlignment.Center,
						headerText = state.headerText,
						orientation = TooltipOrientation.Top,
						distanceOffset = 0,
						triggerPointCenter = Vector2.new(
							self.state.triggerPointPosition.X + self.state.triggerPointSize.X / 2,
							p.Y - SPATIAL_TOOLTIP_SPACING
						),
						contentOffsetVector = Vector2.zero,
						triggerPointRadius = Vector2.zero,
					})
				end,
			})
		else
			children.VRSpatialTooltip = nil
		end

		children.MenuIconTriggerPoint = callback(fn2)
		return createElement(fragment, nil, children)
	end

	return withTooltip(state, state2, callback)
end

function MenuIcon:willUnmount()
	if
		FFlagAddUILessMode
		and FIntAddUILessModeVariant ~= 0
		and self.uiLessStore.getUILessModeEnabled(false)
		and self.disposeEffect
	then
		self.disposeEffect()
	end

	if FFlagTopBarSignalizeMenuOpen and self.tiltMenuDisposeEffect then
		self.tiltMenuDisposeEffect()
	end

	if self.disposeUiScaleEffect then
		self.disposeUiScaleEffect()
	end
end

function MenuIcon:render()
	local v = if isInExperienceUIVREnabled then true else not VRService.VREnabled or self.state.vrShowMenuIcon

	local xOffset = Constants2.TopBarButtonHeight * self.state.UiScale
	local product = Constants2.MENU_ICON_SIZE * self.state.UiScale

	local function fn2(guiObject)
		if guiObject then
			if FFlagReduceTopBarInsetsWhileHidden then
				self.priorAbsolutePosition = guiObject.AbsolutePosition
				self.priorAbsoluteSize = guiObject.AbsoluteSize
				if (not FFlagEnableConsoleExpControls or Enabled()) and GamepadConnector:getShowTopBar():get() then
					self.props.onAreaChanged(
						Constants2.MenuIconKeepOutAreaId,
						guiObject.AbsolutePosition,
						guiObject.AbsoluteSize
					)
				end
			elseif
				FFlagAddUILessMode
				and FIntAddUILessModeVariant ~= 0
				and self.uiLessStore.getUILessModeEnabled(false)
			then
				self.priorAbsolutePosition = guiObject.AbsolutePosition
				self.priorAbsoluteSize = guiObject.AbsoluteSize
				if self.uiLessStore.getUIVisible(false) then
					self.props.onAreaChanged(
						Constants2.MenuIconKeepOutAreaId,
						guiObject.AbsolutePosition,
						guiObject.AbsoluteSize
					)
				end
			else
				self.props.onAreaChanged(
					Constants2.MenuIconKeepOutAreaId,
					guiObject.AbsolutePosition,
					guiObject.AbsoluteSize
				)
			end
		end
	end

	local background = Roact.createElement(IconButton, {
		icon = if isNewTiltIconEnabled()
			then Images["icons/logo/block"]
			else "rbxasset://textures/ui/TopBar/coloredlogo.png",

		iconSize = if FFlagTopBarSignalizeMenuOpen
			then product * (if self.state.tiltMenuOpen then Constants2.MenuIconOpenScale else 1)
			else product * (self.props.iconScale or 1),
		useIconScaleAnimation = isNewTiltIconEnabled(),
		onActivated = self.menuIconActivated,
		onHover = self.menuIconOnHover,
		onHoverEnd = if enabled then self.menuIconOnHoverEnd else nil,
		enableFlashingDot = self.state.enableFlashingDot,
		modal = if FFlagAddUILessMode and FIntAddUILessModeVariant == 2 and self.uiLessStore.getUILessModeEnabled(false)
			then true
			else nil,
	})

	local showTopBarListener = GamepadService and Roact.createElement(ExternalEventConnection, {
		event = VRHub.ShowTopBarChanged.Event or GamepadService:GetPropertyChangedSignal("GamepadCursorEnabled"),
		callback = self.showTopBarCallback,
	})

	local badgeOver12 = if self.props.showBadgeOver12 then Roact.createElement(BadgeOver12) else nil

	if enabled then
		local headerText = "Roblox Menu"
		pcall(function()
			headerText = RobloxTranslator:FormatByKey("CoreScripts.TopBar.RobloxMenu")
		end)
		local state = {
			textAlignment = Enum.TextXAlignment.Center,
			headerText = headerText,
			hotkeyCodes = hotkeyCodes,
		}

		if defineFastFlag and self.props.referralRewardTooltipText and self.props.referralRewardTooltipText ~= "" then
			state.headerText = self.props.referralRewardTooltipText
			state.hotkeyCodes = {}
		end

		local state2 = {
			active = self.state.showTooltip,
			guiTarget = CoreGui,
			preferredOrientation = TooltipOrientation.Bottom,
			DisplayOrder = 10,
		}

		if defineFastFlag and self.props.referralRewardTooltipText and self.props.referralRewardTooltipText ~= "" then
			state2.active = true
		end

		return self:renderWithTooltipCompat(state, state2, function(callback)
			local function fn3(guiObject)
				fn2(guiObject)
				callback(guiObject)
			end

			local element
			if
				Enabled()
				and FFlagEnableConsoleExpControls
				and self.props.unibarMenuRef
				and self.props.unibarMenuRef.current
			then
				local entry = Service:menuList():get()[1]
				local childName = if entry then Constants.ICON_NAME_PREFIX .. entry.id else nil
				local child
				if self.props.unibarMenuRef.current and childName then
					child = self.props.unibarMenuRef.current:FindFirstChild(childName, true)
				end

				element = Roact.createElement(IconButton, {
					icon = if isNewTiltIconEnabled()
						then Images["icons/logo/block"]
						else "rbxasset://textures/ui/TopBar/coloredlogo.png",

					iconSize = if FFlagTopBarSignalizeMenuOpen
						then product * (if self.state.tiltMenuOpen then Constants2.MenuIconOpenScale else 1)
						else product * (self.props.iconScale or 1),
					useIconScaleAnimation = isNewTiltIconEnabled(),
					onActivated = self.menuIconActivated,
					onHover = self.menuIconOnHover,
					onHoverEnd = if enabled then self.menuIconOnHoverEnd else nil,
					enableFlashingDot = self.state.enableFlashingDot,
					onSelectionChanged = self.onMenuIconSelectionChanged,
					nextSelectionRightRef = child,
					forwardRef = self.props.menuIconRef,
				})
			end

			return Roact.createElement("Frame", {
				Visible = if Enabled() and FFlagEnableConsoleExpControls or FFlagAddUILessMode and FIntAddUILessModeVariant ~= 0 and self.uiLessStore.getUILessModeEnabled(false)
					then self.showIcon:map(function(value)
						return v and value
					end)
					else v,
				BackgroundTransparency = 1,
				Size = UDim2.new(0, xOffset, 1, 0),
				LayoutOrder = self.props.layoutOrder,
				SelectionGroup = if Enabled() and FFlagEnableConsoleExpControls then true else nil,
				SelectionBehaviorLeft =
					if Enabled() and FFlagEnableConsoleExpControls then Enum.SelectionBehavior.Stop else nil,
				SelectionBehaviorUp =
					if Enabled() and FFlagEnableConsoleExpControls then Enum.SelectionBehavior.Stop else nil,
				SelectionBehaviorDown =
					if Enabled() and FFlagEnableConsoleExpControls then Enum.SelectionBehavior.Stop else nil,
				[Roact.Change.AbsoluteSize] = fn3,
				[Roact.Change.AbsolutePosition] = fn3,
			}, {
				BadgeOver12 = badgeOver12,
				Background = if Enabled() and FFlagEnableConsoleExpControls and self.props.unibarMenuRef and self.props.unibarMenuRef.current
					then nil
					else background,
				IconHitArea = if Enabled() and FFlagEnableConsoleExpControls then element else nil,
				ShowTopBarListener = showTopBarListener,
			})
		end)
	end
	return Roact.createElement("Frame", {
		Visible = if Enabled() and FFlagEnableConsoleExpControls or FFlagAddUILessMode and FIntAddUILessModeVariant ~= 0 and self.uiLessStore.getUILessModeEnabled(false)
			then self.showIcon:map(function(value)
				return v and value
			end)
			else v,
		BackgroundTransparency = 1,
		Size = UDim2.new(0, xOffset, 1, 0),
		LayoutOrder = self.props.layoutOrder,
		[Roact.Change.AbsoluteSize] = fn2,
		[Roact.Change.AbsolutePosition] = fn2,
	}, {
		BadgeOver12 = badgeOver12,
		Background = background,
		ShowTopBarListener = showTopBarListener,
	})
end

local function mapDispatchToProps(callback)
	return {
		setGamepadMenuOpen = if FFlagTopBarDeprecateDisplayOptionsRodux
			then nil
			else function(p)
				return callback(SetGamepadMenuOpen(p))
			end,
		onAreaChanged = if FFlagTopBarSignalizeKeepOutAreas
			then nil
			else function(p, p2, p3)
				return callback(SetKeepOutArea(p, p2, p3))
			end,
	}
end

local result = RoactRodux.UNSTABLE_connect2(nil, mapDispatchToProps)(MenuIcon)

if defineFastFlag then
	return withReferralRewardTooltipInfo(result)
end
return result