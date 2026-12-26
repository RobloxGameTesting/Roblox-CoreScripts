local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local IXPService = game:GetService("IXPService")
local LocalizationService = game:GetService("LocalizationService")

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagBuildExperienceInGameShell = SharedFlags.FFlagBuildExperienceInGameShell
local shouldSkipHistoricalMessage = require(CorePackages.Workspace.Packages.ExpChat).shouldSkipHistoricalMessage

local FFlagAddTopBarScrim = require(script.Flags.FFlagAddTopBarScrim)

local Localization = require(CorePackages.Workspace.Packages.InExperienceLocales).Localization
local LocalizationProvider = require(CorePackages.Workspace.Packages.Localization).LocalizationProvider
local DesignTokenProvider = require(CorePackages.Workspace.Packages.Style).DesignTokenProvider
local CrossExperienceVoice = require(CorePackages.Workspace.Packages.CrossExperienceVoice)
local ReactSceneUnderstanding = require(CorePackages.Packages.ReactSceneUnderstanding)

local React = require(CorePackages.Packages.React)
local Roact = require(CorePackages.Packages.Roact)
local Rodux = require(CorePackages.Packages.Rodux)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local Signals = if FFlagBuildExperienceInGameShell then require(CorePackages.Packages.Signals) else nil
local UIBlox = require(CorePackages.Packages.UIBlox)

local Foundation = require(CorePackages.Packages.Foundation)
local ColorMode = Foundation.Enums.ColorMode

local UniversalAppPolicy = require(CorePackages.Workspace.Packages.UniversalAppPolicy)
local RoactAppPolicy = UniversalAppPolicy.RoactAppPolicy
local AppFeaturePolicies = UniversalAppPolicy.AppFeaturePolicies

local Constants = UIBlox.App.Style.Constants
local Display = require(CorePackages.Workspace.Packages.Display)
local UiModeStyleProvider = require(CorePackages.Workspace.Packages.Style).UiModeStyleProvider
local VoiceStateContext = require(RobloxGui.Modules.VoiceChat.VoiceStateContext)

local Utility = require(RobloxGui.Modules.Settings.Utility)
local TenFootInterface = require(RobloxGui.Modules.TenFootInterface)
local isNewInGameMenuEnabled = require(RobloxGui.Modules.isNewInGameMenuEnabled)
local enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled()
local Service
local TopBarScrim
if enabled then
	Service = require(RobloxGui.Modules.Chrome.Service)
	TopBarScrim = require(script.Components.TopBarScrim)
end
local Constants2 = require(script.Constants)
local MenuNavigationPromptTokenMapper = require(script.TokenMappers.MenuNavigationPromptTokenMapper)

local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local InExperienceTopBar = require(CorePackages.Workspace.Packages.InExperienceTopBar)
local FFlagTopBarSignalizeSetCores = InExperienceTopBar.Flags.FFlagTopBarSignalizeSetCores
local FFlagTopBarSignalizeMenuOpen = CoreGuiCommon.Flags.FFlagTopBarSignalizeMenuOpen
local FFlagTopBarDeprecateGameInfoRodux = require(script.Flags.FFlagTopBarDeprecateGameInfoRodux)

local FFlagTopBarDeprecateGamepadNavigationDialogRodux = require(script.Flags.FFlagTopBarDeprecateGamepadNavigationDialogRodux)

local CoreScriptsErrorBoundary = require(CorePackages.Workspace.Packages.CoreScriptsErrorBoundary)
local coreScriptsErrorBoundary = CoreScriptsErrorBoundary.CoreScriptsErrorBoundary
local Surfaces = CoreScriptsErrorBoundary.Surfaces

local FFlagCoreScriptsReactTreeCrashCounter = CoreScriptsErrorBoundary.Flags.FFlagCoreScriptsReactTreeCrashCounter

local FFlagTopBarDeprecateChatRodux = require(script.Flags.FFlagTopBarDeprecateChatRodux)
local FFlagTopBarDeprecateDisplayOptionsRodux = require(script.Flags.FFlagTopBarDeprecateDisplayOptionsRodux)
local fFlagTopBarRefactor = require(CorePackages.Workspace.Packages.InExperienceTopBar).Flags.FFlagTopBarRefactor
local FFlagEnablePlaytestModeUnibar = SharedFlags.FFlagEnablePlaytestModeUnibar

local effect
if enabled then
	if FFlagBuildExperienceInGameShell then
		local displayStore = Display.GetDisplayStore(false)
		displayStore.setGuiInset(function(data)
			return {
				left = data.left,
				top = Constants2.ApplyDisplayScale(Constants2.TopBarHeight),
				right = data.right,
				bottom = data.bottom,
			}
		end)
		effect = Signals.createEffect(function(p)
			local guiInset = displayStore.getGuiInset(p)
			GuiService:SetGlobalGuiInset(guiInset.left, guiInset.top, guiInset.right, guiInset.bottom)
		end)
	else
		local function SetGlobalGuiInset()
			local topLeftInset, bottomRightInset = GuiService:GetGuiInset()
			GuiService:SetGlobalGuiInset(
				topLeftInset.X,
				Constants2.ApplyDisplayScale(Constants2.TopBarHeight),
				bottomRightInset.X,
				bottomRightInset.Y
			)
			Display.GetDisplayStore().setGuiInset({
				left = topLeftInset.X,
				top = Constants2.ApplyDisplayScale(Constants2.TopBarHeight),
				right = bottomRightInset.X,
				bottom = bottomRightInset.Y,
			})
		end
		SetGlobalGuiInset()
	end
end

local TopBarApp =
	if fFlagTopBarRefactor then require(script.ComponentsV2.TopBarApp) else require(script.Components.TopBarApp)
local Reducer = require(script.Reducer)

local SetSmallTouchDevice = require(script.Actions.SetSmallTouchDevice)
local SetInspectMenuOpen = require(script.Actions.SetInspectMenuOpen)
local SetGamepadMenuOpen = require(script.Actions.SetGamepadMenuOpen)
local SetGamepadNavigationDialogOpen = require(script.Actions.SetGamepadNavigationDialogOpen)
local UpdateUnreadMessagesBadge = require(script.Actions.UpdateUnreadMessagesBadge)

local GetCanChat = require(script.Thunks.GetCanChat)
local GetGameName = require(script.Thunks.GetGameName)

local registerSetCores = require(script.registerSetCores)

local GlobalConfig = require(script.GlobalConfig)

local RoactAppExperiment = require(CorePackages.Packages.RoactAppExperiment)
local FFlagAddMenuNavigationToggleDialog = SharedFlags.FFlagAddMenuNavigationToggleDialog
local FFlagGamepadNavigationDialogABTest = require(script.Flags.FFlagGamepadNavigationDialogABTest)

local GetFFlagEnableCrossExpVoice = SharedFlags.GetFFlagEnableCrossExpVoice
local Component = CrossExperienceVoice.Component

local ftux = RobloxGui.Modules.FTUX
local GetFFlagEnableVRFTUXExperience = require(ftux.Flags.GetFFlagEnableVRFTUXExperience)
local GetFFlagDebugEnableVRFTUXExperienceInStudio = require(ftux.Flags.GetFFlagDebugEnableVRFTUXExperienceInStudio)
local PlatformEnum = require(ftux.Enums.PlatformEnum)
local IsFTUXExperience = require(ftux.Utility.IsFTUXExperience)
local FTUX = require(script.Parent.FTUX)
local isRunningInStudio = require(CorePackages.Workspace.Packages.AppCommonLib).isRunningInStudio
local isSpatial = require(CorePackages.Workspace.Packages.AppCommonLib).isSpatial
local connectToIsSpatialChanged = require(CorePackages.Workspace.Packages.AppCommonLib).connectToIsSpatialChanged
local FFlagStudioDeviceSimVRSwitchFixes = SharedFlags.FFlagStudioDeviceSimVRSwitchFixes

local function SpatialRemountGate()
	local state, setState = React.useState(isSpatial())
	React.useEffect(function()
		local connection = connectToIsSpatialChanged(setState, true)
		return function()
			connection:Disconnect()
		end
	end, {})

	return React.createElement(React.Fragment, {
		key = state and "spatial" or "flat",
	}, { TopBarApp = React.createElement(TopBarApp) })
end

local class = {}
class.__index = class
if FFlagBuildExperienceInGameShell then
	class._disposeGlobalGuiInsetEffect = effect
end

function class.new()
	local self = setmetatable({}, class)

	if GlobalConfig.propValidation then
		Roact.setGlobalConfig({ propValidation = true })
	end

	if GlobalConfig.elementTracing then
		Roact.setGlobalConfig({ elementTracing = true })
	end

	if not TenFootInterface:IsEnabled() and not enabled then
		GuiService:SetGlobalGuiInset(0, Constants2.TopBarHeight, 0, 0)
	end

	if FFlagEnablePlaytestModeUnibar then
		local initPlaytestMode = require(script.initPlaytestMode)
		initPlaytestMode()
	end

	self.store = Rodux.Store.new(Reducer, nil, { Rodux.thunkMiddleware })
	if not FFlagTopBarSignalizeSetCores then
		registerSetCores(self.store)
	end

	if not FFlagTopBarDeprecateChatRodux then
		self.store:dispatch(GetCanChat)
	end

	if not FFlagTopBarDeprecateGameInfoRodux then
		self.store:dispatch(GetGameName)
	end

	if GetFFlagDebugEnableVRFTUXExperienceInStudio() and isRunningInStudio() then
		FTUX.mountFtuxMenu(PlatformEnum.QuestVR)
	end

	if GetFFlagEnableVRFTUXExperience() and IsFTUXExperience(PlatformEnum.QuestVR) then
		FTUX.mountFtuxMenu(PlatformEnum.QuestVR)
	end

	if isNewInGameMenuEnabled() then
		local InGameMenuInit = require(RobloxGui.Modules.InGameMenuInit)
		InGameMenuInit.mountInGameMenu()
	end

	if not FFlagTopBarDeprecateDisplayOptionsRodux then
		coroutine.wrap(function()
			self.store:dispatch(SetSmallTouchDevice(Utility:IsSmallTouchScreen()))
		end)()
	end

	local style = {
		themeName = ColorMode.Dark,
		fontName = Constants.FontName.Gotham,
	}

	local function wrapWithUiModeStyleProvider(children)
		return {
			UiModeStyleProvider = Roact.createElement(UiModeStyleProvider, { style = style }, children),
		}
	end

	local topBarApp
	if FFlagStudioDeviceSimVRSwitchFixes then
		topBarApp = Roact.createElement(SpatialRemountGate)
	else
		topBarApp = Roact.createElement(TopBarApp)
	end

	if FFlagAddMenuNavigationToggleDialog or FFlagGamepadNavigationDialogABTest then
		topBarApp = Roact.createElement(
			DesignTokenProvider,
			{
				tokenMappers = {
					MenuNavigationPrompt =
						if FFlagGamepadNavigationDialogABTest then MenuNavigationPromptTokenMapper else nil,
				},
			},
			{ TopBarApp = topBarApp }
		)
	end

	local topBarScrim = Service and FFlagAddTopBarScrim and React.createElement("ScreenGui", {
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = -2,
	}, {
		TopBarScrim = React.createElement(TopBarScrim),
	})

	self.root = Roact.createElement(RoactRodux.StoreProvider, { store = self.store }, {
		PolicyProvider = Roact.createElement(
			RoactAppPolicy.Provider,
			{
				policy = { AppFeaturePolicies },
			},
			wrapWithUiModeStyleProvider({
				LocalizationProvider = Roact.createElement(
					LocalizationProvider,
					{
						localization = Localization.new(LocalizationService.RobloxLocaleId),
					},
					{
						ExperimentProvider = Roact.createFragment({
							RoactAppExperimentProvider = Roact.createElement(
								RoactAppExperiment.Provider,
								{ value = IXPService },
								{
									TopBarApp = topBarApp,
									TopBarScrim = topBarScrim,
								}
							),
							CrossExperienceVoice = GetFFlagEnableCrossExpVoice() and Roact.createElement(
								Component
							) or nil,
						}),
					}
				),
			})
		),
	})

	self.root = Roact.createElement(ReactSceneUnderstanding.SceneAnalysisProvider, nil, self.root)

	self.root = Roact.createElement(VoiceStateContext.Provider, nil, self.root)

	self.root = Roact.createElement("Folder", { Name = "TopBarApp" }, self.root)

	if FFlagCoreScriptsReactTreeCrashCounter then
		self.root = Roact.createElement(coreScriptsErrorBoundary, { surface = Surfaces.TopBar }, self.root)
	end

	if not require(CorePackages.Workspace.Packages.BuildExperiencePlaytestLaunch.teamCreateUtils).isViewer() then
		self.element = Roact.mount(self.root, CoreGui, "TopBar")
	end

	if not FFlagTopBarDeprecateChatRodux then
		local TextChatService = game:GetService("TextChatService")
		TextChatService.MessageReceived:Connect(function(p)
			if shouldSkipHistoricalMessage(p) then
				return
			end
			self.store:dispatch(UpdateUnreadMessagesBadge(1))
		end)
	end

	if FFlagGamepadNavigationDialogABTest and not FFlagTopBarDeprecateGamepadNavigationDialogRodux then
		local UserInputService = game:GetService("UserInputService")
		local gamepadConnectedConnection
		local function disconnectGamepadConnected() -- 1 equivalent call inferred from this helper
			if gamepadConnectedConnection then
				gamepadConnectedConnection:Disconnect()
				gamepadConnectedConnection = nil
			end
		end
		if UserInputService:GetGamepadConnected(Enum.UserInputType.Gamepad1) then
			self:setGamepadNavigationDialogOpen(true)
		else
			gamepadConnectedConnection = UserInputService.GamepadConnected:Connect(function()
				self:setGamepadNavigationDialogOpen(true)
				disconnectGamepadConnected() -- inferred equivalent call
			end)
		end

		GuiService:GetPropertyChangedSignal("MenuIsOpen"):Connect(disconnectGamepadConnected)
	end

	return self
end

function class:setInspectMenuOpen(inspectMenuOpen)
	if FFlagTopBarSignalizeMenuOpen then
		return
	end
	self.store:dispatch(SetInspectMenuOpen(inspectMenuOpen))
end

function class:setGamepadMenuOpen(gamepadMenuOpen)
	self.store:dispatch(SetGamepadMenuOpen(gamepadMenuOpen))
end

function class:setGamepadNavigationDialogOpen(gamepadNavigationDialogOpen)
	if not FFlagTopBarDeprecateDisplayOptionsRodux then
		self.store:dispatch(SetGamepadNavigationDialogOpen(gamepadNavigationDialogOpen))
	end
end

return class.new()