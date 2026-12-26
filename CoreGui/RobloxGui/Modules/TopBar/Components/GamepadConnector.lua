local CorePackages = game:GetService("CorePackages")
local ContextActionService = game:GetService("ContextActionService")
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local GamepadService = game:GetService("GamepadService")
local AppCommonLib = require(CorePackages.Workspace.Packages.AppCommonLib)
local Responsive = require(CorePackages.Workspace.Packages.Responsive)
local inputModeStore = Responsive.GetInputModeStore(false)
local IXPServiceWrapper = require(CorePackages.Workspace.Packages.IxpServiceWrapper).IXPServiceWrapper
local AppUserLayers = require(CorePackages.Workspace.Packages.ExperimentLayers).AppUserLayers
local Signals = require(CorePackages.Packages.Signals)

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls
local FFlagShowUnibarOnVirtualCursor = SharedFlags.FFlagShowUnibarOnVirtualCursor
local FFlagConsoleChatUseChromeFocusUtils = SharedFlags.FFlagConsoleChatUseChromeFocusUtils
local FFlagExperienceMenuGamepadExposureEnabled = SharedFlags.FFlagExperienceMenuGamepadExposureEnabled
local ptfBackButtonAlwaysAsButtonB = game:GetEngineFeature("PTFBackButtonAlwaysAsButtonB")

local parent = script.Parent.Parent.Parent
local topBar = parent.TopBar

local FFlagAddTopBarScrim = require(topBar.Flags.FFlagAddTopBarScrim)
local FFlagUseObservableDefaultForChromeFocused = require(topBar.Flags.FFlagUseObservableDefaultForChromeFocused)
local FFlagVRFlatPresentationCoreScripts = require(parent.Flags.FFlagVRFlatPresentationCoreScripts)

local VRService = if FFlagVRFlatPresentationCoreScripts and game:GetEngineFeature("VRFlatPresentationModeAvailable")
	then game:GetService("VRService")
	else nil
local IsFlatVRPresentation = require(topBar.IsFlatVRPresentation)

local isSpatial = AppCommonLib.isSpatial
local Telemetry = require(topBar:WaitForChild("Telemetry"))
local LogGamepadOpenExperienceControlsMenu = Telemetry.LogGamepadOpenExperienceControlsMenu
local chrome = parent.Chrome
local enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled()
local Service = if enabled then require(chrome.Service) else nil
local ChromeUtils = require(chrome.ChromeShared.Service.ChromeUtils)
local FocusUtils = require(CorePackages.Workspace.Packages.Chrome).FocusUtils

local observableValue = if FFlagUseObservableDefaultForChromeFocused or enabled and FFlagEnableConsoleExpControls
	then ChromeUtils.ObservableValue
	else nil

local Constants = if enabled then require(chrome.ChromeShared.Unibar.Constants) else nil
local ToastNotificationConstants = require(CorePackages.Workspace.Packages.ToastNotification).ToastNotificationConstants
local Constants2 = require(script.Parent.Parent.Constants)
local SettingsShowSignal = require(CorePackages.Workspace.Packages.CoreScriptsCommon).SettingsShowSignal
local playerList = parent.PlayerList
local PlayerListManager = require(playerList.PlayerListManager)
local MenuIconSelectedSignal = FocusUtils.MenuIconSelectedSignal
local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local FFlagEnableUISelector = CoreGuiCommon.Flags.FFlagEnableUISelector

local getUiSelectorSignalStore = if FFlagEnableUISelector then CoreGuiCommon.Stores.GetUiSelectorSignalStore else nil

local ExpChat = require(CorePackages.Workspace.Packages.ExpChat)
local focusNavigationStore = ExpChat.Stores.GetFocusNavigationStore(false)

local isSideSheetEnabled = require(CorePackages.Workspace.Packages.InExperienceSideSheetUtils.isSideSheetEnabled)
local getSideSheetVisibility = require(CorePackages.Workspace.Packages.InExperienceSideSheet).getSideSheetVisibility

local ToastNotification
local toastNotificationWrapper
local toast
task.spawn(function()
	ToastNotification = CoreGui:WaitForChild("ToastNotification", 3)
	if ToastNotification ~= nil then
		toastNotificationWrapper = ToastNotification:WaitForChild("ToastNotificationWrapper", 3)
	else
		toastNotificationWrapper = nil
	end
	toast = if toastNotificationWrapper ~= nil then toastNotificationWrapper:FindFirstChild("Toast", true) else nil
end)

local function createSelectedCoreObject() -- 1 equivalent call inferred from this helper
	local selectedCoreObject = observableValue.new(GuiService.SelectedCoreObject)
	GuiService:GetPropertyChangedSignal("SelectedCoreObject"):Connect(function()
		selectedCoreObject:set(GuiService.SelectedCoreObject)
	end)

	return selectedCoreObject
end

local function isInputGamepad(lastInputType): boolean -- 2 equivalent calls inferred from this helper
	for _, gamepadInputType in Constants2.GamepadInputTypes do
		if lastInputType == gamepadInputType then
			return true
		end
	end
	return false
end

local GamepadConnector = ({})
GamepadConnector.__index = GamepadConnector

function GamepadConnector.new()
	local self = {}
	self._loggedExperienceMenuGamepadExposure = false
	self._devSetCoreGuiNavEnabled = GuiService.CoreGuiNavigationEnabled
	if Service then
		self._chromeFocused = Service:inFocusNav()
	elseif FFlagUseObservableDefaultForChromeFocused then
		self._chromeFocused = observableValue.new(false)
	else
		self._chromeFocused = false
	end

	self._lastMenuButtonPress = 0
	self._dismissFocusConnections = {}
	if enabled and FFlagEnableConsoleExpControls then
		self._selectedCoreObject = createSelectedCoreObject() -- inferred equivalent call
	else
		self._selectedCoreObject = nil
	end

	self._connections = {}
	if enabled and FFlagEnableConsoleExpControls then
		self._gamepadActive = observableValue.new(isInputGamepad(UserInputService:GetLastInputType())) -- inferred equivalent call
		self._tiltMenuOpen = observableValue.new(false)
		self._playerListModalOpen = observableValue.new(false)
		self._showTopBar = observableValue.new(true)

		UserInputService.LastInputTypeChanged:Connect(function(lastInputType)
			self._gamepadActive:set(isInputGamepad(lastInputType)) -- inferred equivalent call
		end)

		SettingsShowSignal:connect(function(p)
			self._tiltMenuOpen:set(p)
		end)

		PlayerListManager:GetVisibilityChangedEvent().Event:Connect(function()
			local isModal = PlayerListManager:GetIsModal()
			self._playerListModalOpen:set(isModal and PlayerListManager:GetVisibility())
		end)

		if not isSpatial() then
			local function fn()
				local v = not self._gamepadActive:get()
					or self._chromeFocused:get()
					or self._selectedCoreObject:get() ~= nil
						and (not FFlagEnableUISelector or not getUiSelectorSignalStore(false).getVisibility())
					or UserInputService.TouchEnabled
					or self._tiltMenuOpen:get()
					or self._playerListModalOpen:get()
					or FFlagShowUnibarOnVirtualCursor and GamepadService.GamepadCursorEnabled
					or GamepadService.GamepadCursorEnabled
					or IsFlatVRPresentation(VRService)
				self._showTopBar:set(v)
				if v then
					GuiService.CoreGuiNavigationEnabled = true
				else
					GuiService.CoreGuiNavigationEnabled = self._devSetCoreGuiNavEnabled
				end
			end

			self._selectedCoreObject:connect(fn)
			self._chromeFocused:connect(fn)
			self._tiltMenuOpen:connect(fn)
			GamepadService:GetPropertyChangedSignal("GamepadCursorEnabled"):Connect(fn)
			if VRService then
				VRService:GetPropertyChangedSignal("VRSessionActive"):Connect(fn)
				VRService:GetPropertyChangedSignal("VREnabled"):Connect(fn)
			end
			self._gamepadActive:connect(fn, true)
		end
	end

	if FFlagEnableConsoleExpControls then
		GuiService:GetPropertyChangedSignal("CoreGuiNavigationEnabled"):Connect(function()
			self._devSetCoreGuiNavEnabled = GuiService.CoreGuiNavigationEnabled
		end)
	end
	function self._isTopBarFocused()
		if GamepadService.GamepadCursorEnabled then
			return false
		end
		return self._chromeFocused:get() or MenuIconSelectedSignal:get()
	end

	if FFlagAddTopBarScrim then
		local topBarFocused = self._isTopBarFocused()
		self._topBarFocused, self._setTopBarFocused = Signals.createSignal(topBarFocused)
	end

	return setmetatable(self, GamepadConnector)
end

function GamepadConnector:connectToTopbar()
	if enabled then
		if FFlagEnableConsoleExpControls then
			self:disconnectFromTopbar()
		end
		ContextActionService:BindCoreAction(
			"FocusGamepadToTopbar",
			self:_bindSelf(self._toggleTopbar),
			false,
			Enum.KeyCode.ButtonStart
		)
		if ptfBackButtonAlwaysAsButtonB then
			ContextActionService:BindCoreAction(
				"ToggleUISelector",
				self:_bindSelf(self._toggleUiSelector),
				false,
				Enum.KeyCode.ButtonB
			)
		end
		local function onChromeFocused()
			local topBarFocused = self:_isTopBarFocused()
			GuiService:SetMenuIsOpen(topBarFocused, "TopbarMenu")
			if FFlagAddTopBarScrim then
				self._setTopBarFocused(topBarFocused)
			end

			if topBarFocused then
				Service:setShortcutBar(Constants.UNIBAR_SHORTCUTBAR_ID)
				self:_addDismissFocusConnections()
			else
				self:_removeDismissFocusConnections()
			end
		end
		table.insert(self._connections, self._chromeFocused:connect(onChromeFocused))
		table.insert(self._connections, MenuIconSelectedSignal:connect(onChromeFocused))
	end
end

function GamepadConnector:disconnectFromTopbar()
	for _, connection in self._connections do
		connection:disconnect()
	end
	self._connections = {}
	self:_removeDismissFocusConnections()

	ContextActionService:UnbindCoreAction("FocusGamepadToTopbar")
	if ptfBackButtonAlwaysAsButtonB then
		ContextActionService:UnbindCoreAction("ToggleUISelector")
	end
end

function GamepadConnector:getSelectedCoreObject()
	return self._selectedCoreObject
end

function GamepadConnector:getShowTopBar()
	return self._showTopBar
end

function GamepadConnector:getGamepadActive()
	return self._gamepadActive
end

function GamepadConnector:topBarFocused(p)
	if not FFlagAddTopBarScrim then
		return
	end
	return self._topBarFocused(p)
end

function GamepadConnector:_addDismissFocusConnections()
	local inputEndedConnection = UserInputService.InputEnded:Connect(
		function(input, gameProcessed: boolean)
			local lastInputType = inputModeStore.getLastInputType(false)
			local flag = lastInputType == Responsive.Input.Pointer
				and input.UserInputType ~= Enum.UserInputType.Keyboard
			local isTouch = lastInputType == Responsive.Input.Touch
			if flag or isTouch and not gameProcessed then
				self:_unfocusGamepadFromTopBar()
			end
		end
	)

	self._dismissFocusConnections = { inputEndedConnection }
end

function GamepadConnector:_removeDismissFocusConnections()
	for _, dismissFocusConnection in self._dismissFocusConnections do
		dismissFocusConnection:Disconnect()
	end
	self._dismissFocusConnections = {}
end

function GamepadConnector:_toggleTopbar(p, userInputState, p2)
	if
		enabled
		and not self:_focusToastNotification(userInputState)
		and (
			not FFlagEnableConsoleExpControls and userInputState == Enum.UserInputState.End
			or FFlagEnableConsoleExpControls and userInputState == Enum.UserInputState.Begin
		)
	then
		if
			not ptfBackButtonAlwaysAsButtonB
			and FFlagEnableUISelector
			and not UserInputService:GamepadSupports(UserInputService:GetLastInputType(), Enum.KeyCode.ButtonSelect)
		then
			return self:_toggleUiSelector(p, userInputState, p2)
		end

		if FFlagEnableConsoleExpControls then
			if Service:integrations().nine_dot == nil then
				return Enum.ContextActionResult.Pass
			end
			if isSideSheetEnabled and getSideSheetVisibility() then
				return Enum.ContextActionResult.Pass
			end
			local topBarFocused = self:_isTopBarFocused()
			local flag = not (topBarFocused or focusNavigationStore.getChatInputBarFocused(false))
			if flag then
				self:_focusGamepadToTopBar()
			else
				self:_unfocusGamepadFromTopBar()
			end
			self:_logExperienceMenuGamepadExposure()
			LogGamepadOpenExperienceControlsMenu(flag)
		else
			self:_toggleUnibarMenu()
		end

		if PlayerListManager:GetIsModal() and PlayerListManager:GetVisibility() then
			PlayerListManager:SetVisibility(false)
		end

		return Enum.ContextActionResult.Sink
	end

	return Enum.ContextActionResult.Pass
end

function GamepadConnector:_toggleUiSelector(_, userInputState, _)
	if
		FFlagEnableUISelector
		and enabled
		and not self:_focusToastNotification(userInputState)
		and (
			not FFlagEnableConsoleExpControls and userInputState == Enum.UserInputState.End
			or FFlagEnableConsoleExpControls and userInputState == Enum.UserInputState.Begin
		)
		and not UserInputService:GamepadSupports(UserInputService:GetLastInputType(), Enum.KeyCode.ButtonSelect)
	then
		if GamepadService.GamepadCursorEnabled or GuiService.SelectedObject ~= nil then
			GamepadService:DisableGamepadCursor()
			GuiService.SelectedObject = nil
			return Enum.ContextActionResult.Sink
		end

		local uiSelectorSignalStore = getUiSelectorSignalStore(false)
		if uiSelectorSignalStore.getVisibility(false) then
			uiSelectorSignalStore.setVisibility(false)
			return Enum.ContextActionResult.Sink
		elseif not self:_isTopBarFocused() then
			uiSelectorSignalStore.setVisibility(true)
			return Enum.ContextActionResult.Sink
		end
	end

	return Enum.ContextActionResult.Pass
end

function GamepadConnector:_toggleUnibarMenu()
	local chromeFocused = self._chromeFocused:get()
	if chromeFocused then
		if FFlagEnableConsoleExpControls then
			self:_unfocusGamepadFromTopBar()
		else
			Service:disableFocusNav()
		end
	elseif FFlagEnableConsoleExpControls then
		self:_focusGamepadToTopBar()
	else
		Service:enableFocusNav()
	end

	self:_logExperienceMenuGamepadExposure()
	LogGamepadOpenExperienceControlsMenu(chromeFocused)
end

function GamepadConnector:_focusGamepadToTopBar()
	FocusUtils.FocusOnChrome()
end

function GamepadConnector:_unfocusGamepadFromTopBar()
	FocusUtils.FocusOffChrome(function()
		if FFlagConsoleChatUseChromeFocusUtils and focusNavigationStore.getChatInputBarFocused(false) then
			focusNavigationStore.unfocusChatInputBar()
		end
		GuiService.SelectedCoreObject = nil
	end)
end

function GamepadConnector:_focusToastNotification(userInputState)
	local function buttonHoldTime() -- 1 equivalent call inferred from this helper
		return tick() - self._lastMenuButtonPress
	end

	local visible = toast ~= nil and toast.Visible
	if userInputState == Enum.UserInputState.Begin then
		self._lastMenuButtonPress = tick()
		return false
	end

	return userInputState == Enum.UserInputState.End
		and visible
		and buttonHoldTime() < ToastNotificationConstants.MenuButtonPressHoldTime -- inferred equivalent call
end

function GamepadConnector:_logExperienceMenuGamepadExposure()
	if FFlagExperienceMenuGamepadExposureEnabled and not self._loggedExperienceMenuGamepadExposure then
		IXPServiceWrapper:LogFlagLinkedUserLayerExposure(AppUserLayers.ExperienceMenuGamepadExposureLayer)
		self._loggedExperienceMenuGamepadExposure = true
	end
end

function GamepadConnector:_bindSelf(callback)
	return function(...)
		return callback(self, ...)
	end
end

if FFlagEnableConsoleExpControls then
	local gamepadConnector = GamepadConnector.new()
	return gamepadConnector
end
return GamepadConnector