local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local ContextActionService = game:GetService("ContextActionService")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local LocalizationService = game:GetService("LocalizationService")

local Utility = require(RobloxGui.Modules.Settings.Utility)
local leaveGame = require(RobloxGui.Modules.Settings.leaveGame)
local React = require(CorePackages.Packages.React)
local ReactRoblox = require(CorePackages.Packages.ReactRoblox)

local ReactFocusNavigation = require(CorePackages.Packages.ReactFocusNavigation)
local useFocusGuiObject = ReactFocusNavigation.useFocusGuiObject

local Responsive = require(CorePackages.Workspace.Packages.Responsive)
local Input = Responsive.Input
local useLastInput = Responsive.useLastInput

local Localization = require(CorePackages.Workspace.Packages.InExperienceLocales).Localization
local Localization2 = require(CorePackages.Workspace.Packages.Localization)
local LocalizationProvider = Localization2.LocalizationProvider
local useLocalization = Localization2.Hooks.useLocalization

local Foundation = require(CorePackages.Packages.Foundation)

local enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled()
local Service = if enabled then require(RobloxGui.Modules.Chrome.Service) else nil
local Constants = if enabled then require(RobloxGui.Modules.Chrome.ChromeShared.Unibar.Constants) else nil

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)

RobloxGui:WaitForChild("Modules"):WaitForChild("TenFootInterface")
local FFlagResponsiveUnitsDeprecateTenFoot = SharedFlags.FFlagResponsiveUnitsDeprecateTenFoot
local textheadinglarge = require(RobloxGui.Modules.TenFootInterface):IsEnabled()
	and not FFlagResponsiveUnitsDeprecateTenFoot

local rbxAnalyticsServiceExposePlaySessionId = game:GetEngineFeature("RbxAnalyticsServiceExposePlaySessionId")

local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls
local FFlagChromeShortcutRemoveRespawnOnLeavePage = SharedFlags.FFlagChromeShortcutRemoveRespawnOnLeavePage
local isPioneerLaunch = require(CorePackages.Workspace.Packages.PioneerUtils).isPioneerLaunch
local PioneerLeaveReason = require(CorePackages.Workspace.Packages.PioneerUtils).PioneerLeaveReason
local FFlagPioneerLeaveLogsOut = SharedFlags.FFlagPioneerLeaveLogsOut

local FFlagLeaveGameButtonKeepsFocusWhileLeaving = require(RobloxGui.Modules.Settings.Flags.FFlagLeaveGameButtonKeepsFocusWhileLeaving)

local ResourcesConstants = require(
	RobloxGui.Modules:WaitForChild("InGameMenu"):WaitForChild("Resources"):WaitForChild("Constants")
)

local InExperienceSideSheet = require(CorePackages.Workspace.Packages.InExperienceSideSheet)
local LocalizationKeys = InExperienceSideSheet.Constants.LocalizationKeys
local FFlagPioneerLogoutButtonLabel = InExperienceSideSheet.Flags.FFlagPioneerLogoutButtonLabel

local focusNavigationService = ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)

local FoundationProvider = Foundation.FoundationProvider
local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize
local Text = Foundation.Text
local View = Foundation.View

local function LeaveButtonsContainer(props)
	local ref = React.useRef(nil)
	local state, setState
	if FFlagLeaveGameButtonKeepsFocusWhileLeaving then
		state, setState = React.useState(false)
	end

	local ref2 = if FFlagLeaveGameButtonKeepsFocusWhileLeaving then React.useRef(false) else nil
	local function setLeaving(current: boolean) -- 3 equivalent calls inferred from this helper
		ref2.current = current
		setState(current)
	end

	local lastInput = useLastInput()
	local focusGuiObject = useFocusGuiObject()

	local localization = useLocalization({
		ConfirmLeaveGame = if isPioneerLaunch() and not FFlagPioneerLeaveLogsOut
			then LocalizationKeys.QuitConfirmation
			elseif FFlagPioneerLogoutButtonLabel and isPioneerLaunch() and FFlagPioneerLeaveLogsOut
			then LocalizationKeys.LogoutConfirmation
			else ResourcesConstants.ConfirmLeaveGameLocalizedKey,
		LeaveGame = if isPioneerLaunch() and not FFlagPioneerLeaveLogsOut
			then LocalizationKeys.QuitButton
			elseif FFlagPioneerLogoutButtonLabel and isPioneerLaunch() and FFlagPioneerLeaveLogsOut
			then LocalizationKeys.LogoutButton
			else ResourcesConstants.LeaveGameLocalizedKey,
		DontLeaveGame = if isPioneerLaunch() and not FFlagPioneerLeaveLogsOut
			then LocalizationKeys.Resume
			else ResourcesConstants.DontLeaveGameLocalizedKey,
	})

	local confirmLeaveGame = localization.ConfirmLeaveGame
	local localizationLeaveGame = localization.LeaveGame

	React.useEffect(function()
		if lastInput ~= Input.Touch then
			focusGuiObject(ref.current)
		else
			focusGuiObject(nil)
		end
	end, { lastInput, focusGuiObject })

	if FFlagLeaveGameButtonKeepsFocusWhileLeaving then
		local setShowLeaving = props.setShowLeaving
		React.useEffect(function()
			if not setShowLeaving then
				return nil
			end
			setShowLeaving(function(current: boolean): boolean
				if current and ref2.current then
					return false
				end
				setLeaving(current) -- inferred equivalent call
				if current then
					focusGuiObject(ref.current)
				end
				return true
			end)
			return function()
				setShowLeaving(nil)
			end
		end, { setShowLeaving, focusGuiObject })
	end

	local onActivated = React.useCallback(function()
		if FFlagLeaveGameButtonKeepsFocusWhileLeaving then
			if ref2.current then
				return
			end
			setLeaving(true) -- inferred equivalent call
		end
		if FFlagPioneerLeaveLogsOut and isPioneerLaunch() then
			leaveGame(false, {
				leaveReason = PioneerLeaveReason.Logout,
				inhibitAppRating = true,
				keepSelection = if FFlagLeaveGameButtonKeepsFocusWhileLeaving then true else nil,
			})
		elseif isPioneerLaunch() then
			leaveGame(false, {
				shouldNativeExit = true,
				keepSelection = if FFlagLeaveGameButtonKeepsFocusWhileLeaving then true else nil,
			})
		else
			leaveGame(true, if FFlagLeaveGameButtonKeepsFocusWhileLeaving then { keepSelection = true } else nil)
		end
		if FFlagLeaveGameButtonKeepsFocusWhileLeaving and isPioneerLaunch() then
			setLeaving(false) -- inferred equivalent call
		end
	end, { leaveGame })

	local onActivated2 = React.useCallback(function()
		props.dontLeaveFromButton(Utility:IsUsingGamepad())
	end, { Utility, props.dontLeaveFromButton })

	return React.createElement(View, {
		Position = UDim2.new(0, 0, 0, if textheadinglarge then 100 else 0),
		tag = "size-full-0 auto-y col",
	}, {
		LeaveGameText = React.createElement(Text, {
			Text = confirmLeaveGame,
			Size = UDim2.new(1, 0, 0, if Utility:IsSmallTouchScreen() then 100 else 200),
			LayoutOrder = 1,
			tag = {
				["text-wrap"] = true,
				["text-heading-medium"] = not Utility:IsSmallTouchScreen() and not textheadinglarge,
				["text-heading-small"] = Utility:IsSmallTouchScreen(),
				["text-heading-large"] = textheadinglarge,
			},
		}),
		LeaveButtonsContainer = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "size-full-0 auto-y row align-x-center gap-xlarge wrap" },
			{
				LeaveGameButton = React.createElement(Button, {
					text = localizationLeaveGame,
					size = InputSize.Large,
					variant = ButtonVariant.SoftEmphasis,
					width = UDim.new(0, if textheadinglarge then 300 else 200),
					LayoutOrder = 1,
					ref = ref,
					onActivated = onActivated,
					isLoading = if FFlagLeaveGameButtonKeepsFocusWhileLeaving then state else nil,
					testId = FFlagPioneerLogoutButtonLabel and "--leave-game-page-button-leave" or nil,
				}),
				DontLeaveGameButton = React.createElement(Button, {
					text = localization.DontLeaveGame,
					size = InputSize.Large,
					variant = ButtonVariant.Subtle,
					width = UDim.new(0, if textheadinglarge then 300 else 200),
					LayoutOrder = 2,
					onActivated = onActivated2,
					testId = FFlagPioneerLogoutButtonLabel and "--leave-game-page-button-dont-leave" or nil,
				}),
			}
		),
	})
end

local function LeaveGameContainer(props)
	local localization = Localization.new(LocalizationService.RobloxLocaleId)

	return React.createElement(LocalizationProvider, { localization = localization }, {
		FoundationProvider = React.createElement(FoundationProvider, {
			colorMode = Foundation.Enums.ColorMode.Dark,
		}, {
			FocusNavigationProvider = React.createElement(
				ReactFocusNavigation.FocusNavigationContext.Provider,
				{ value = focusNavigationService },
				{
					LeaveButtonsContainer = React.createElement(LeaveButtonsContainer, props),
				}
			),
		}),
	})
end

local function Initialize()
	local SettingsPageFactory = require(RobloxGui.Modules.Settings.SettingsPageFactory)
	local newPage = SettingsPageFactory:CreateNewPage()

	newPage.playsessionid = ""
	if rbxAnalyticsServiceExposePlaySessionId then
		newPage.playsessionid = RbxAnalyticsService:GetPlaySessionId()
	end

	function newPage.DontLeaveFunc(p)
		if newPage.HubRef then
			newPage.HubRef:PopMenu(p, true)
		end

		RbxAnalyticsService:SetRBXEventStream(
			ResourcesConstants.AnalyticsTargetName,
			ResourcesConstants.AnalyticsInGameMenuName,
			ResourcesConstants.AnalyticsLeaveGameName,
			{
				confirmed = ResourcesConstants.AnalyticsCancelledName,
				universeid = tostring(game.GameId),
				source = ResourcesConstants.AnalyticsLeaveGameSource,
				playsessionid = newPage.playsessionid,
			}
		)
	end
	function newPage.DontLeaveFromHotkey(_, userInputState, input)
		if userInputState == Enum.UserInputState.Begin then
			local isGamepad1 = input.UserInputType == Enum.UserInputType.Gamepad1
				or input.UserInputType == Enum.UserInputType.Gamepad2
				or input.UserInputType == Enum.UserInputType.Gamepad3
				or input.UserInputType == Enum.UserInputType.Gamepad4

			newPage.DontLeaveFunc(isGamepad1)
		end
	end
	function newPage.DontLeaveFromButton(props)
		newPage.DontLeaveFunc(props)
	end

	newPage.ShowLeaving = nil
	function newPage.SetShowLeaving(showLeaving)
		newPage.ShowLeaving = showLeaving
	end

	newPage.TabHeader = nil

	newPage.Page.Name = "LeaveGamePage"
	newPage.ShouldShowBottomBar = false
	newPage.ShouldShowHubBar = false

	function newPage.RenderPage()
		newPage.PageRoot = ReactRoblox.createRoot(newPage.Page)
		newPage.PageRoot:render(React.createElement(LeaveGameContainer, {
			dontLeaveFromButton = newPage.DontLeaveFromButton,
			setShowLeaving = if FFlagLeaveGameButtonKeepsFocusWhileLeaving then newPage.SetShowLeaving else nil,
		}))
	end

	function newPage.UnmountPage()
		if newPage.PageRoot then
			newPage.PageRoot:unmount()
		end
	end

	newPage.Page.Size = UDim2.new(1, 0, 0, 0)

	return newPage
end

local newPage = Initialize()

newPage.Displayed.Event:connect(function()
	newPage.RenderPage()
	if FFlagEnableConsoleExpControls then
		if enabled then
			if FFlagChromeShortcutRemoveRespawnOnLeavePage then
				Service:setShortcutBar(Constants.TILTMENU_LEAVE_DIALOG_SHORTCUTBAR_ID)
			else
				Service:setShortcutBar(Constants.TILTMENU_DIALOG_SHORTCUTBAR_ID)
			end
		end
	else
		ContextActionService:BindCoreAction(
			"LeaveGameCancelAction",
			newPage.DontLeaveFromHotkey,
			false,
			Enum.KeyCode.ButtonB
		)
	end
end)

newPage.Hidden.Event:connect(function()
	newPage.UnmountPage()
	ContextActionService:UnbindCoreAction("LeaveGameCancelAction")
end)

return newPage