local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)

local Service = require(Chrome.Service)
local ChromeUtils = require(Chrome.ChromeShared.Service.ChromeUtils)
local ChromeIntegrationUtils = require(Chrome.Integrations.ChromeIntegrationUtils)
local RespawnUtils = require(Chrome.Integrations.RespawnUtils)
local MappedSignal = ChromeUtils.MappedSignal
local UnibarStyle = require(CorePackages.Workspace.Packages.Chrome).UnibarStyle

local Chrome2 = require(CorePackages.Workspace.Packages.Chrome)
local SideSheetOpenBehavior = Chrome2.Enums.SideSheetOpenBehavior
local SideSheetPlacement = Chrome2.Enums.SideSheetPlacement

local CommonIcon = require(Chrome.Integrations.CommonIcon)
local CommonFtuxTooltip = require(Chrome.Integrations.CommonFtuxTooltip)
local AvatarSwitcherFtuxTooltip = require(Chrome.Integrations.AvatarSwitcher.AvatarSwitcherFtuxTooltip)
local RunService = game:GetService("RunService")
local VRService = game:GetService("VRService")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local PlayerListManager = require(RobloxGui.Modules.PlayerList.PlayerListManager)
local EmotesMenuMaster = require(RobloxGui.Modules.EmotesMenu.EmotesMenuMaster)
local FFlagEnableNewBackpack = require(CorePackages.Workspace.Packages.SharedFlags).FFlagEnableNewBackpack
local Signal = require(CorePackages.Workspace.Packages.AppCommonLib).Signal
local features = if FFlagEnableNewBackpack then require(CorePackages.Workspace.Packages.System).Features else nil
local BackpackScript = if not FFlagEnableNewBackpack then require(RobloxGui.Modules.BackpackScript) else nil
local useMappedSignal = Chrome2.Hooks.useMappedSignal
local GetFFlagIsSquadEnabled = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagIsSquadEnabled

local UniversalAppPolicy = require(CorePackages.Workspace.Packages.UniversalAppPolicy)
local useAppPolicy = UniversalAppPolicy.useAppPolicy

local MenuIcon = require(RobloxGui.Modules.TopBar.ComponentsV2.MenuIcon)

local UIBlox = require(CorePackages.Packages.UIBlox)
local Images = UIBlox.App.ImageSet.Images
local useStyle = UIBlox.Core.Style.useStyle
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local SelectionCursorProvider = UIBlox.App.SelectionImage.SelectionCursorProvider

local Constants = require(Chrome.ChromeShared.Unibar.Constants)
local TooltipContext = require(Chrome.ChromeShared.Unibar.Tooltips.TooltipContext)
local isSpatial = require(CorePackages.Workspace.Packages.AppCommonLib).isSpatial

local SelfieView = require(RobloxGui.Modules.SelfieView)

local GetFStringConnectTooltipLocalStorageKey = require(Chrome.Flags.GetFStringConnectTooltipLocalStorageKey)
local GetFIntRobloxConnectFtuxShowDelayMs = require(Chrome.Flags.GetFIntRobloxConnectFtuxShowDelayMs)
local GetFIntRobloxConnectFtuxDismissDelayMs = require(Chrome.Flags.GetFIntRobloxConnectFtuxDismissDelayMs)

local GetFFlagEnableAppChatInExperience = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagEnableAppChatInExperience
local GetShouldShowPlatformChatBasedOnPolicy = require(Chrome.Flags.GetShouldShowPlatformChatBasedOnPolicy)

local Flags = require(Chrome.ChromeShared.Flags)
local FFlagTokenizeUnibarConstantsWithStyleProvider = Flags.FFlagTokenizeUnibarConstantsWithStyleProvider

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagKeepSideSheetOpenBesideMenu = SharedFlags.FFlagKeepSideSheetOpenBesideMenu

local fFlagExperienceAgeRatingBadge = require(CorePackages.Workspace.Packages.InExperienceTopBar).Flags.FFlagExperienceAgeRatingBadge
local MenuIconContext = require(script.Parent.Parent.Parent.TopBar.Components.MenuIconContext)
local isSideSheetEnabled = require(CorePackages.Workspace.Packages.InExperienceSideSheetUtils.isSideSheetEnabled)
local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls

local defineFastFlag = game:DefineFastFlag("AppChatEnabledChromeDropdownFtuxTooltip", false)
local defineFastFlag2 = game:DefineFastFlag("AvatarSwitcherFtuxTooltip", false)
local fFlagEnableInExperienceShop = game:DefineFastFlag("InExperienceShopFtuxTooltip", false)
	and SharedFlags.FFlagEnableInExperienceShop

local FFlagEnableAnyFreeTrialToolTip = require(CorePackages.Workspace.Packages.InExperienceShop.FFlagEnableAnyFreeTrialToolTip)

local fFlagChromeNineDotActivityIndicator = SharedFlags.FFlagOfferNineDotActivityIndicator
	and Flags.FFlagChromeNineDotActivityIndicator

local FFlagEnableFreeTrialBlueDot = require(CorePackages.Workspace.Packages.InExperienceShop.FFlagEnableFreeTrialBlueDot)

local fFlagChromeNineDotActivityIndicator2 = FFlagEnableFreeTrialBlueDot and Flags.FFlagChromeNineDotActivityIndicator
local useInExperienceOfferExposure = require(Chrome.Integrations.InExperienceShop.useInExperienceOfferExposure)

local useOfferNineDotActivityIndicator
if fFlagChromeNineDotActivityIndicator then
	useOfferNineDotActivityIndicator = require(Chrome.Integrations.InExperienceShop.useOfferNineDotActivityIndicator)
end

local useFreeTrialNineDotActivityIndicator
if fFlagChromeNineDotActivityIndicator2 then
	useFreeTrialNineDotActivityIndicator = require(Chrome.Integrations.InExperienceShop.useFreeTrialNineDotActivityIndicator)
end

local InExperienceShopFtuxTooltip
if fFlagEnableInExperienceShop then
	InExperienceShopFtuxTooltip = require(Chrome.Integrations.InExperienceShop.InExperienceShopFtuxTooltip)
end

local MenuOfferTooltip = require(Chrome.Integrations.InExperienceShop.MenuOfferTooltip)
local usePublishShopAvailability = require(Chrome.Integrations.InExperienceShop.usePublishShopAvailability)

local FreeTrialToolTip
local openInExperienceShopWindow
if FFlagEnableAnyFreeTrialToolTip then
	FreeTrialToolTip = require(CorePackages.Workspace.Packages.InExperienceShop.FreeTrialToolTip)

	openInExperienceShopWindow = require(Chrome.Integrations.InExperienceShop.ShopWindowLayout).openInExperienceShopWindow
end

local priority = game:DefineFastInt("UnibarConnectTooltipPriority", 2000)

local priority2 = game:DefineFastInt("TrialAvailableTooltipPriority", 1400)

local FreeTrialToolTipChrome
if FFlagEnableAnyFreeTrialToolTip then
	function FreeTrialToolTipChrome(props)
		local tooltip = React.useContext(TooltipContext)
		return React.createElement(FreeTrialToolTip, {
			anchorRef = props.anchorRef,
			visible = props.visible,
			onOpenShop = props.onOpenShop,
			tooltipQueue = tooltip,
			priority = priority2,
		})
	end
end

local shouldShowPlatformChatBasedOnPolicy = GetFFlagEnableAppChatInExperience()
	and defineFastFlag
	and GetShouldShowPlatformChatBasedOnPolicy()

local isInExperienceUIVREnabled = require(CorePackages.Workspace.Packages.SharedExperimentDefinition).isInExperienceUIVREnabled
local InExperienceUIVRIXP = require(CorePackages.Workspace.Packages.SharedExperimentDefinition).InExperienceUIVRIXP

local SELFIE_VIEW_ID = Constants.SELFIE_VIEW_ID

local mappedSignal = MappedSignal.new(PlayerListManager:GetSetVisibleChangedEvent().Event, function()
	return PlayerListManager:GetSetVisible()
end)

local result = Service:register({
	id = "leaderboard",
	label = "CoreScripts.TopBar.Leaderboard",
	sideSheetPlacement = SideSheetPlacement.BelowFold,
	sideSheetOpenBehavior = if FFlagKeepSideSheetOpenBesideMenu then SideSheetOpenBehavior.CloseSheet else nil,
	activated = function(_)
		if not isInExperienceUIVREnabled and VRService.VREnabled then
			local InGameMenu = require(RobloxGui.Modules.InGameMenu)
			InGameMenu.openPlayersPage()
		elseif
			PlayerListManager:GetSetVisible()
			or isInExperienceUIVREnabled and isSpatial() and not InExperienceUIVRIXP:isMovePanelToCenter()
		then
			PlayerListManager:SetVisibility(not PlayerListManager:GetSetVisible())
		else
			ChromeIntegrationUtils.dismissRobloxMenuAndRun(function()
				PlayerListManager:SetVisibility(not PlayerListManager:GetSetVisible())
			end)
		end
	end,
	isActivated = mappedSignal,
	components = {
		Icon = function(_)
			return CommonIcon("icons/controls/leaderboardOff", "icons/controls/leaderboardOn", mappedSignal)
		end,
	},
})
ChromeUtils.setCoreGuiAvailability(result, Enum.CoreGuiType.PlayerList)

local mappedSignal2 = MappedSignal.new(EmotesMenuMaster.EmotesMenuToggled.Event, function()
	return EmotesMenuMaster:isOpen()
end)
local result2 = Service:register({
	id = "emotes",
	label = "CoreScripts.TopBar.Emotes",
	sideSheetPlacement = SideSheetPlacement.BelowFold,
	sideSheetOpenBehavior = if FFlagKeepSideSheetOpenBesideMenu then SideSheetOpenBehavior.CloseSheet else nil,
	activated = function(_)
		if EmotesMenuMaster:isOpen() then
			EmotesMenuMaster:close()
		elseif isInExperienceUIVREnabled and isSpatial() and not InExperienceUIVRIXP:isMovePanelToCenter() then
			EmotesMenuMaster:open()
		else
			ChromeIntegrationUtils.dismissRobloxMenuAndRun(function()
				EmotesMenuMaster:open()
			end)
		end
	end,
	isActivated = mappedSignal2,
	components = {
		Icon = function(_)
			return CommonIcon("icons/controls/emoteOff", "icons/controls/emoteOn", mappedSignal2)
		end,
	},
})

local v = false
local menuIsVisible = EmotesMenuMaster.MenuIsVisible

function updateEmoteAvailability()
	if v and menuIsVisible then
		result2.availability:available()
	else
		result2.availability:unavailable()
	end
end

ChromeUtils.setCoreGuiAvailability(result2, Enum.CoreGuiType.EmotesMenu, function(p)
	v = p
	updateEmoteAvailability()
end)

EmotesMenuMaster.MenuVisibilityChanged.Event:Connect(function()
	menuIsVisible = EmotesMenuMaster.MenuIsVisible
	updateEmoteAvailability()
end)

local mappedSignal3 = if not FFlagEnableNewBackpack
	then MappedSignal.new(BackpackScript.StateChanged.Event, function()
		return BackpackScript.IsOpen
	end)
	else nil

local mappedSignal4

if FFlagEnableNewBackpack then
	local signal = Signal.new()
	features.onVisibilityChanged(features.FeatureName.Backpack, function()
		signal:fire()
		return nil
	end)
	mappedSignal4 = MappedSignal.new(signal, function()
		return features.getVisibility(features.FeatureName.Backpack)
	end)
else
	mappedSignal4 = mappedSignal3
end

if isSideSheetEnabled and FFlagEnableConsoleExpControls then
	mappedSignal4:connect(function(p)
		Service:setHideShortcutBar("Backpack", p)
	end)
end

local result3 = Service:register({
	id = "backpack",
	label = "CoreScripts.TopBar.Inventory",
	sideSheetPlacement = SideSheetPlacement.BelowFold,
	sideSheetOpenBehavior = if FFlagKeepSideSheetOpenBesideMenu then SideSheetOpenBehavior.CloseSheet else nil,
	activated = function(_)
		if FFlagEnableNewBackpack then
			if
				features.getVisibility(features.FeatureName.Backpack)
				or isInExperienceUIVREnabled and isSpatial() and not InExperienceUIVRIXP:isMovePanelToCenter()
			then
				features.toggleVisibility(features.FeatureName.Backpack)
			else
				ChromeIntegrationUtils.dismissRobloxMenuAndRun(function()
					features.toggleVisibility(features.FeatureName.Backpack)
				end)
			end
		elseif
			BackpackScript.IsOpen
			or isInExperienceUIVREnabled and isSpatial() and not InExperienceUIVRIXP:isMovePanelToCenter()
		then
			BackpackScript:OpenClose()
		else
			ChromeIntegrationUtils.dismissRobloxMenuAndRun(function()
				BackpackScript:OpenClose()
			end)
		end
	end,
	isActivated = mappedSignal4,
	components = {
		Icon = function(_)
			return CommonIcon("icons/menu/inventoryOff", "icons/menu/inventoryOn", mappedSignal3)
		end,
	},
})
ChromeUtils.setCoreGuiAvailability(result3, Enum.CoreGuiType.Backpack)

local result4 = Service:register({
	id = "respawn",
	label = "CoreScripts.InGameMenu.QuickActions.Respawn",
	sideSheetPlacement = SideSheetPlacement.BelowFold,
	sideSheetOpenBehavior = if FFlagKeepSideSheetOpenBesideMenu then SideSheetOpenBehavior.CloseSheet else nil,
	activated = function(_)
		RespawnUtils.respawnPage()
	end,
	isActivated = RespawnUtils.respawnPageOpenSignal,
	components = {
		Icon = function(_)
			return CommonIcon("icons/actions/respawn")
		end,
	},
})

function updateRespawn(respawnBehaviour)
	if respawnBehaviour then
		result4.availability:available()
	else
		result4.availability:unavailable()
	end
end

task.defer(function()
	local SettingsHub = require(RobloxGui.Modules.Settings.SettingsHub)
	SettingsHub.RespawnBehaviourChangedEvent.Event:connect(updateRespawn)
	updateRespawn(SettingsHub:GetRespawnBehaviour())
end)

local currentSubMenu = Service:currentSubMenu()
local mappedSignal5 = MappedSignal.new(currentSubMenu:signal(), function()
	return currentSubMenu:get() == "nine_dot"
end)

if Service:orderAlignment():get() == Enum.HorizontalAlignment.Right then
	mappedSignal5:connect(function(minimized)
		PlayerListManager:SetMinimized(minimized)
	end)
end

function HamburgerButton(props)
	local toggleTransition = props.toggleTransition
	local style = useStyle()
	local ref = React.useRef(nil)

	if
		not RunService:IsStudio()
		or fFlagChromeNineDotActivityIndicator
		or fFlagChromeNineDotActivityIndicator2
		or FFlagEnableAnyFreeTrialToolTip
	then
		usePublishShopAvailability()
	end

	if not RunService:IsStudio() or fFlagChromeNineDotActivityIndicator then
		useInExperienceOfferExposure()
	end

	if fFlagChromeNineDotActivityIndicator then
		useOfferNineDotActivityIndicator()
	end

	if fFlagChromeNineDotActivityIndicator2 then
		useFreeTrialNineDotActivityIndicator()
	end

	local ICON_SIZE, MEDIUM_ICON_SIZE

	if FFlagTokenizeUnibarConstantsWithStyleProvider then
		local result = UnibarStyle.use()
		ICON_SIZE = result.ICON_SIZE
		MEDIUM_ICON_SIZE = result.MEDIUM_ICON_SIZE
	else
		ICON_SIZE = Constants.ICON_SIZE
		MEDIUM_ICON_SIZE = Constants.MEDIUM_ICON_SIZE
	end

	local mappedSignal = mappedSignal5 and useMappedSignal(mappedSignal5) or false

	local commonFtuxTooltip
	if shouldShowPlatformChatBasedOnPolicy then
		commonFtuxTooltip = CommonFtuxTooltip({
			id = "CONNECT_TOOLTIP",
			priority = priority,
			isIconVisible = props.visible,

			headerKey = GetFFlagIsSquadEnabled() and "CoreScripts.FTUX.Heading.CheckOutRobloxParty"
				or "CoreScripts.FTUX.Heading.CheckOutRobloxConnect",

			bodyKey = GetFFlagIsSquadEnabled() and "CoreScripts.FTUX.Label.PartyWithYourFriendsAnytime"
				or "CoreScripts.FTUX.Label.ChatWithYourFriendsAnytime",

			localStorageKey = GetFStringConnectTooltipLocalStorageKey(),

			showDelay = GetFIntRobloxConnectFtuxShowDelayMs(),
			dismissDelay = GetFIntRobloxConnectFtuxDismissDelayMs(),
		})
	end

	local appPolicy = useAppPolicy(function(p)
		return p.getShowGameAgeRating()
	end)
	local replacesAgeRating = false
	if fFlagExperienceAgeRatingBadge then
		replacesAgeRating = React.useContext(MenuIconContext).replacesAgeRating
	end

	return React.createElement("Frame", {
		Size = UDim2.new(0, ICON_SIZE, 0, ICON_SIZE),
		BorderSizePixel = 0,
		ref = if not RunService:IsStudio() or FFlagEnableAnyFreeTrialToolTip then ref else nil,
		BackgroundColor3 = style.Theme.BackgroundOnHover.Color,
		BackgroundTransparency = toggleTransition:map(function(value)
			return 1 - (1 - style.Theme.BackgroundOnHover.Transparency) * value
		end),
	}, {
		React.createElement("UICorner", {
			Name = "Corner",
			CornerRadius = UDim.new(1, 0),
		}),
		if isSideSheetEnabled
			then React.createElement(SelectionCursorProvider, {}, {
				Icon = React.createElement(MenuIcon, {
					showBadgeOver12 = appPolicy and not replacesAgeRating,
				}),
			})
			else nil,

		if not isSideSheetEnabled
			then React.createElement(ImageSetLabel, {
				Name = "Overflow",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BackgroundTransparency = 1,
				Image = Images["icons/common/hamburgermenu"],
				Size = toggleTransition:map(function(value): UDim2
					value = 1 - value
					return UDim2.new(0, ICON_SIZE * value, 0, ICON_SIZE * value)
				end),
				ImageColor3 = style.Theme.IconEmphasis.Color,

				ImageTransparency = toggleTransition:map(function(value)
					return value * style.Theme.IconEmphasis.Transparency
				end),
			})
			else nil,

		if not isSideSheetEnabled
			then React.createElement(ImageSetLabel, {
				Name = "Close",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BackgroundTransparency = 1,
				Image = Images["icons/navigation/close"],
				Size = toggleTransition:map(function(value)
					return UDim2.new(0, MEDIUM_ICON_SIZE * value, 0, MEDIUM_ICON_SIZE * value)
				end),
				ImageColor3 = style.Theme.IconEmphasis.Color,

				ImageTransparency = toggleTransition:map(function(value)
					return (1 - value) * style.Theme.IconEmphasis.Transparency
				end),
			})
			else nil,

		if SelfieView.useCameraOn() and not Service:isWindowOpen(SELFIE_VIEW_ID) and not mappedSignal
			then React.createElement(SelfieView.CameraStatusDot, {
				Name = "CameraStatusDot",
				Position = UDim2.new(1, -4, 1, -7),
				ZIndex = 2,
			})
			else nil,

		commonFtuxTooltip,
		if defineFastFlag2 then React.createElement(AvatarSwitcherFtuxTooltip, {
			visible = props.visible,
		}) else nil,

		if fFlagEnableInExperienceShop
			then React.createElement(InExperienceShopFtuxTooltip, { visible = props.visible })
			else nil,

		if not RunService:IsStudio()
			then React.createElement(MenuOfferTooltip, {
				anchorRef = ref,
				visible = props.visible,
			})
			else nil,

		if FFlagEnableAnyFreeTrialToolTip then React.createElement(FreeTrialToolTipChrome, {
			anchorRef = ref,
			visible = props.visible,
			onOpenShop = openInExperienceShopWindow,
		}) else nil,
	})
end

return Service:register({
	initialAvailability = Service.AvailabilitySignal.Pinned,
	id = "nine_dot",
	label = isSideSheetEnabled and "CoreScripts.TopBar.RobloxMenu" or "CoreScripts.TopBar.MoreMenu",
	sideSheetPlacement = SideSheetPlacement.None,
	hotkeyCodes = if isSideSheetEnabled then { Enum.KeyCode.Escape } else nil,
	isActivated = mappedSignal5,
	components = {
		Icon = function(props)
			return React.createElement(HamburgerButton, props)
		end,
	},
})