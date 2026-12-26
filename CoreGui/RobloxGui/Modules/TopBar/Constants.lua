local CorePackages = game:GetService("CorePackages")

local Signals = require(CorePackages.Packages.Signals)
local SignalsReact = require(CorePackages.Packages.SignalsReact)
local Display = require(CorePackages.Workspace.Packages.Display)
local getUIScale = Display.GetDisplayStore(false).getUIScale

local Package = script.Parent.Parent
local TenFootInterface = require(Package.TenFootInterface)
local Enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled
local ChromeShared = Package.Chrome.ChromeShared
local isNewTiltIconEnabled = require(Package.isNewTiltIconEnabled)
local fFlagTopBarRefactor = require(CorePackages.Workspace.Packages.InExperienceTopBar).Flags.FFlagTopBarRefactor
local FFlagResponsiveUnitsDeprecateTenFoot = require(CorePackages.Workspace.Packages.SharedFlags).FFlagResponsiveUnitsDeprecateTenFoot

local isSideSheetEnabled = require(CorePackages.Workspace.Packages.InExperienceSideSheetUtils.isSideSheetEnabled)

local styleTokens = if Enabled() then require(ChromeShared.Utility.GetStyleTokens)() else nil

local function withUIScale(p: number): number -- 1 equivalent call inferred from this helper
	if FFlagResponsiveUnitsDeprecateTenFoot then
		return p
	end
	local v = if TenFootInterface:IsEnabled() then 1.5 else 1
	return if Enabled() then v * p else p
end

local size_900 = if Enabled() then styleTokens.Size.Size_900 else 36
local v = size_900 - 4

local v2 = if Enabled() then withUIScale(58) else 58 -- inferred equivalent call
local size_1100 = if Enabled() then styleTokens.Size.Size_1100 else 44
local function getTopbarHeight() -- 1 equivalent call inferred from this helper
	if not isNewTiltIconEnabled() then
		return size_900
	end

	if Enabled() then
		return v2
	end

	return size_900
end

local topbarHeight = getTopbarHeight() -- inferred equivalent call

local topBarButtonHeight = if Enabled() then size_1100 else v
local xxSmall = if Enabled() then styleTokens.Padding.XXSmall else 2
local large = if Enabled() then styleTokens.Gap.Large else 16
local small = if Enabled() then styleTokens.Padding.Small else 12

local gamepadInputTypes = {
	Enum.UserInputType.Gamepad1,
	Enum.UserInputType.Gamepad2,
	Enum.UserInputType.Gamepad3,
	Enum.UserInputType.Gamepad4,
	Enum.UserInputType.Gamepad5,
	Enum.UserInputType.Gamepad6,
	Enum.UserInputType.Gamepad7,
	Enum.UserInputType.Gamepad8,
}

return {
	ApplyDisplayScale = function(x: number)
		return getUIScale(false) * x
	end,
	useDisplayScaleState = function(x: number)
		return SignalsReact.useSignalState(Signals.createComputed(function(p)
			local getUIScale = Display.GetDisplayStore(p).getUIScale
			return x * getUIScale(p)
		end))
	end,
	TopBarHeight = topbarHeight,
	TopBarHeightTenFoot = if Enabled() then nil else 72,
	TopBarButtonHeight = topBarButtonHeight,
	TopBarButtonPadding = xxSmall,
	TopBarTopMargin =
		if fFlagTopBarRefactor then styleTokens.Gap.Medium else topbarHeight - topBarButtonHeight - 2 * xxSmall,

	LegacyCloseMenuIconSize = if isNewTiltIconEnabled() then topbarHeight - styleTokens.Size.Size_100 else 30,
	MENU_ICON_SIZE = if Enabled() then styleTokens.Size.Size_600 else 24,
	MenuIconOpenScale = 1.25,

	UnibarFrame = {
		PaddingTop = if Enabled() then styleTokens.Padding.XXSmall else 2,
		PaddingBottom = if Enabled() then styleTokens.Padding.XXSmall else 2,
		PaddingLeft = large
			+ small
			+ (isSideSheetEnabled and 0 or topbarHeight)
			+ (if Enabled() then styleTokens.Padding.XXSmall else 2),
		ExtendedSize = topbarHeight - (if Enabled() then styleTokens.Size.Size_100 else 4),
	},
	MenuIconKeepOutAreaId = "roblox-menu-icon",
	HealthBarKeepOutAreaId = "health-bar",
	MoreMenuKeepOutAreaId = "more-menu",
	ChatIconKeepOutAreaId = "chat-icon",
	BackIconKeepOutAreaId = "back-icon",
	TopBarKeepOutAreaId = "roblox-topbar",

	ScreenSideOffset = large,
	ScreenSideOffsetTenFoot = if Enabled() then nil else 48,

	TopBarPadding = small,
	InitialHealth = 100,
	HealthPercentForOverlay = 0.05,

	HealthRedColor = Color3.fromRGB(255, 28, 0),
	HealthYellowColor = Color3.fromRGB(250, 235, 0),
	HealthGreenColor = Color3.fromRGB(27, 252, 107),

	InputType = {
		MouseAndKeyBoard = "MouseAndKeyboard",
		Touch = "Touch",
		Gamepad = "Gamepad",
	},

	GamepadInputTypes = gamepadInputTypes,
	Analytics = {
		ShowGamepadNavigationDialog = "show-gamepad-navigation-dialog",
		DismissGamepadNavigationDialog = "dismiss-gamepad-navigation-dialog",
		EventNameTopBarButtonActivated = "topbar-button-activated",
		ChatButtonName = "chat",
		MoreMenuButtonName = "more-menu",
		InventoryButtonName = "inventory",
		LeaderboardButtonName = "leaderboard",
		EmotesButtonName = "emotes",
		StatusActive = "active",
		StatusInactive = "inactive",
	},

	LocalizedKeys = {
		UILessTooltipTitle = "CoreScripts.TopBar.Label.UILessHintTitle",
		UILessTooltipDescription = "CoreScripts.TopBar.Label.UILessHintDescription",
	},
}