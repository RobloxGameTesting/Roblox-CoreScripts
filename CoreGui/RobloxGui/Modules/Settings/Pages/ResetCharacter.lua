local AvatarEditorService = game:GetService("AvatarEditorService")
local CoreGui = game:GetService("CoreGui")
local ContextActionService = game:GetService("ContextActionService")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Players = game:GetService("Players")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local CorePackages = game:GetService("CorePackages")
local LocalizationService = game:GetService("LocalizationService")

local Utility = require(RobloxGui.Modules.Settings.Utility)
local Cryo = require(CorePackages.Packages.Cryo)
local React = require(CorePackages.Packages.React)
local ReactRoblox = require(CorePackages.Packages.ReactRoblox)

local ReactFocusNavigation = require(CorePackages.Packages.ReactFocusNavigation)
local useFocusGuiObject = ReactFocusNavigation.useFocusGuiObject

local Responsive = require(CorePackages.Workspace.Packages.Responsive)
local Input = Responsive.Input
local useLastInput = Responsive.useLastInput

local Localization = require(CorePackages.Workspace.Packages.InExperienceLocales).Localization
local LocalizationProvider = require(CorePackages.Workspace.Packages.Localization).LocalizationProvider
local useLocalization = require(CorePackages.Workspace.Packages.Localization).Hooks.useLocalization

local Foundation = require(CorePackages.Packages.Foundation)

local enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled()
local Service = if enabled then require(RobloxGui.Modules.Chrome.Service) else nil
local Constants = if enabled then require(RobloxGui.Modules.Chrome.ChromeShared.Unibar.Constants) else nil

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)

RobloxGui:WaitForChild("Modules"):WaitForChild("TenFootInterface")
local FFlagResponsiveUnitsDeprecateTenFoot = SharedFlags.FFlagResponsiveUnitsDeprecateTenFoot
local textheadinglarge = require(RobloxGui.Modules.TenFootInterface):IsEnabled()
	and not FFlagResponsiveUnitsDeprecateTenFoot

local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls
local FFlagChromeShortcutRemoveLeaveOnRespawnPage = SharedFlags.FFlagChromeShortcutRemoveLeaveOnRespawnPage
local FFlagRespawnActionChromeShortcutTelemetry = require(RobloxGui.Modules.Chrome.Flags.FFlagRespawnActionChromeShortcutTelemetry)

local ResourcesConstants = require(
	RobloxGui.Modules:WaitForChild("InGameMenu"):WaitForChild("Resources"):WaitForChild("Constants")
)

local focusNavigationService = ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)

local FoundationProvider = Foundation.FoundationProvider
local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize
local Text = Foundation.Text
local View = Foundation.View

local function ResetCharacterButtonsContainer(props)
	local ref = React.useRef(nil)

	local lastInput = useLastInput()
	local focusGuiObject = useFocusGuiObject()

	local localization = useLocalization({
		ConfirmResetCharacter = ResourcesConstants.ConfirmResetCharacterLocalizedKey,
		ResetCharacter = ResourcesConstants.RespawnLocalizedKey,
		DontResetCharacter = ResourcesConstants.DontResetCharacterLocalizedKey,
	})

	React.useEffect(function()
		if lastInput ~= Input.Touch then
			focusGuiObject(ref.current)
		else
			focusGuiObject(nil)
		end
	end, { lastInput, focusGuiObject })

	local onActivated = React.useCallback(function()
		props.dontResetCharFromButton(Utility:IsUsingGamepad())
	end, { Utility, props.dontResetCharFromButton })

	return React.createElement(View, {
		Position = UDim2.new(0, 0, 0, if textheadinglarge then 100 else 0),
		tag = "size-full-0 auto-y col",
	}, {
		ResetCharacterText = React.createElement(Text, {
			Text = localization.ConfirmResetCharacter,
			Size = UDim2.new(1, 0, 0, if Utility:IsSmallTouchScreen() then 100 else 200),
			LayoutOrder = 1,
			tag = {
				["text-wrap"] = true,
				["text-heading-medium"] = not Utility:IsSmallTouchScreen() and not textheadinglarge,
				["text-heading-small"] = Utility:IsSmallTouchScreen(),
				["text-heading-large"] = textheadinglarge,
			},
		}),
		ButtonsContainer = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "size-full-0 auto-y row align-x-center gap-xlarge wrap" },
			{
				ResetCharacterButton = React.createElement(Button, {
					text = localization.ResetCharacter,
					size = InputSize.Large,
					variant = ButtonVariant.SoftEmphasis,
					width = UDim.new(0, if textheadinglarge then 300 else 200),
					LayoutOrder = 1,
					ref = ref,
					onActivated = props.onResetFunction,
				}),
				DontResetCharacterButton = React.createElement(Button, {
					text = localization.DontResetCharacter,
					size = InputSize.Large,
					variant = ButtonVariant.Subtle,
					width = UDim.new(0, if textheadinglarge then 300 else 200),
					LayoutOrder = 2,
					onActivated = onActivated,
				}),
			}
		),
	})
end

local function ResetCharacterContainer(props)
	local localization = Localization.new(LocalizationService.RobloxLocaleId)

	return React.createElement(LocalizationProvider, { localization = localization }, {
		FoundationProvider = React.createElement(FoundationProvider, {
			colorMode = Foundation.Enums.ColorMode.Dark,
		}, {
			FocusNavigationProvider = React.createElement(
				ReactFocusNavigation.FocusNavigationContext.Provider,
				{ value = focusNavigationService },
				{
					ResetCharacterButtonsContainer = React.createElement(ResetCharacterButtonsContainer, props),
				}
			),
		}),
	})
end

local function Initialize()
	local SettingsPageFactory = require(RobloxGui.Modules.Settings.SettingsPageFactory)
	local newPage = SettingsPageFactory:CreateNewPage()

	function newPage.DontResetCharFunc(p)
		RbxAnalyticsService:SetRBXEventStream(
			ResourcesConstants.AnalyticsTargetName,
			ResourcesConstants.AnalyticsInGameMenuName,
			ResourcesConstants.AnalyticsRespawnCharacterName,
			{ confirmed = ResourcesConstants.AnalyticsCancelledName, universeid = tostring(game.GameId) }
		)

		if newPage.HubRef then
			newPage.HubRef:PopMenu(p, true)
		end
	end
	function newPage.DontResetCharFromHotkey(_, userInputState, input)
		if userInputState == Enum.UserInputState.Begin then
			local isGamepad1 = input.UserInputType == Enum.UserInputType.Gamepad1
				or input.UserInputType == Enum.UserInputType.Gamepad2
				or input.UserInputType == Enum.UserInputType.Gamepad3
				or input.UserInputType == Enum.UserInputType.Gamepad4

			newPage.DontResetCharFunc(isGamepad1)
		end
	end
	function newPage.DontResetCharFromButton(props)
		newPage.DontResetCharFunc(props)
	end

	newPage.TabHeader = nil

	newPage.Page.Name = "ResetCharacter"
	newPage.ShouldShowBottomBar = false
	newPage.ShouldShowHubBar = false

	local function fn(p)
		local localPlayer = Players.LocalPlayer
		if localPlayer then
			local character = localPlayer.Character
			if character then
				local humanoid = character:FindFirstChild("Humanoid")
				if humanoid then
					humanoid.Health = 0
				end
			end
		end

		local v = { confirmed = ResourcesConstants.AnalyticsConfirmedName, universeid = tostring(game.GameId) }
		if FFlagRespawnActionChromeShortcutTelemetry and p and type(p) == "table" and p.resetTelemetryFields then
			v = Cryo.Dictionary.join(v, p.resetTelemetryFields)
		end
		RbxAnalyticsService:SetRBXEventStream(
			ResourcesConstants.AnalyticsTargetName,
			ResourcesConstants.AnalyticsInGameMenuName,
			ResourcesConstants.AnalyticsRespawnCharacterName,
			v
		)
		RbxAnalyticsService:ReportCounter("InGameMenu-ResetCharacter")
	end

	newPage.ResetBindable = true

	local function onResetFunction(p)
		AvatarEditorService:BustAvatarFetchCache()

		if newPage.ResetBindable == true then
			fn(p)
		elseif newPage.ResetBindable then
			newPage.ResetBindable:Fire()
		end
		if newPage.HubRef then
			newPage.HubRef:SetVisibility(false, true)
		end
	end

	if FFlagEnableConsoleExpControls then
		newPage.ResetFunction = onResetFunction
	end

	function newPage.RenderPage()
		newPage.PageRoot = ReactRoblox.createRoot(newPage.Page)
		newPage.PageRoot:render(React.createElement(ResetCharacterContainer, {
			onResetFunction = onResetFunction,
			dontResetCharFromButton = newPage.DontResetCharFromButton,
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

local ResetCharacter = Initialize()
local flag = false

ResetCharacter.Displayed.Event:connect(function()
	flag = true
	ResetCharacter.RenderPage()
	if FFlagEnableConsoleExpControls then
		if enabled then
			if FFlagChromeShortcutRemoveLeaveOnRespawnPage then
				Service:setShortcutBar(Constants.TILTMENU_RESPAWN_DIALOG_SHORTCUTBAR_ID)
			else
				Service:setShortcutBar(Constants.TILTMENU_DIALOG_SHORTCUTBAR_ID)
			end
		end
	else
		ContextActionService:BindCoreAction(
			"ResetCharacterAction",
			ResetCharacter.DontResetCharFromHotkey,
			false,
			Enum.KeyCode.ButtonB
		)
	end
end)

ResetCharacter.Hidden.Event:connect(function()
	flag = false
	ResetCharacter.UnmountPage()
	ContextActionService:UnbindCoreAction("ResetCharacterAction")
end)

function ResetCharacter:SetResetCallback(resetBindable)
	if resetBindable == false and flag then
		ResetCharacter.HubRef:PopMenu(nil, true)
	end
	ResetCharacter.ResetBindable = resetBindable
end

return ResetCharacter