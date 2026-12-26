local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local VRService = game:GetService("VRService")

local Package = script.Parent.Parent
local parent = Package.Parent
local Components = Package.Components
local Presentation = Components.Presentation
local Chrome = Package.Parent.Chrome

local Constants = require(Package.Constants)
local ExperienceAgeRatingPolicy = require(Package.ExperienceAgeRatingPolicy)
local ExperienceAgeRatingBadge = require(CorePackages.Workspace.Packages.InExperienceTopBar.ExperienceAgeRatingBadge)
local InExperienceCloudPlay = CorePackages.Workspace.Packages.InExperienceCloudPlay
local FFlagEnableRestyleTopBar = require(InExperienceCloudPlay.FFlagEnableRestyleTopBar)
local RestyleTimer = if FFlagEnableRestyleTopBar then require(Presentation.RestyleTimer) else nil

local fFlagExperienceAgeRatingBadge = require(CorePackages.Workspace.Packages.InExperienceTopBar).Flags.FFlagExperienceAgeRatingBadge

local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local CoreScriptsRoactCommon = require(CorePackages.Workspace.Packages.CoreScriptsRoactCommon)
local Foundation = require(CorePackages.Packages.Foundation)
local Display = require(CorePackages.Workspace.Packages.Display)
local React = require(CorePackages.Packages.React)
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local SignalsReact = require(CorePackages.Packages.SignalsReact)
local Songbird = require(CorePackages.Workspace.Packages.Songbird)
local SwitchServer = require(CorePackages.Workspace.Packages.SwitchServer)
local Traversal = CoreScriptsRoactCommon.Traversal
local UIBlox = require(CorePackages.Packages.UIBlox)
local UniversalAppPolicy = require(CorePackages.Workspace.Packages.UniversalAppPolicy)

local FFlagAddMenuNavigationToggleDialog = SharedFlags.FFlagAddMenuNavigationToggleDialog
local FFlagGamepadNavigationDialogABTest = require(Package.Flags.FFlagGamepadNavigationDialogABTest)
local FFlagEnablePlaytestModeUnibar = SharedFlags.FFlagEnablePlaytestModeUnibar
local FFlagUseUIOverlayForCloudPlay = SharedFlags.FFlagUseUIOverlayForCloudPlay
local FFlagEnableTeamTestLua = SharedFlags.FFlagEnableTeamTestLua
local FFlagAddTraversalBackButton = Traversal.Flags.FFlagAddTraversalBackButton
local GetFFlagEnableCrossExpVoice = SharedFlags.GetFFlagEnableCrossExpVoice

local GetFFlagFixSeamlessVoiceIntegrationWithPrivateVoice = SharedFlags.GetFFlagFixSeamlessVoiceIntegrationWithPrivateVoice

local isInExperienceUIVREnabled = require(CorePackages.Workspace.Packages.SharedExperimentDefinition).isInExperienceUIVREnabled
local isSpatial = require(CorePackages.Workspace.Packages.AppCommonLib).isSpatial
local isSideSheetEnabled = require(CorePackages.Workspace.Packages.InExperienceSideSheetUtils.isSideSheetEnabled)

local FFlagAppNavMyStatsTab = SharedFlags.FFlagAppNavMyStatsTab
local InExperienceShop = require(CorePackages.Workspace.Packages.InExperienceShop)
local FFlagEnableInExperienceShop = SharedFlags.FFlagEnableInExperienceShop
local v = InExperienceShop.FFlagEnableExperienceShopGlobalIcon and FFlagEnableInExperienceShop
local FFlagCenterInExperienceShopWindow = InExperienceShop.FFlagCenterInExperienceShopWindow
local FFlagExperienceShopNewIconography = InExperienceShop.FFlagExperienceShopNewIconography
local FFlagShowSwitchServerButton = SharedFlags.FFlagShowSwitchServerButton
local isPioneerLaunch = require(CorePackages.Workspace.Packages.PioneerUtils).isPioneerLaunch

local v2 = isSideSheetEnabled and (FFlagShowSwitchServerButton or isPioneerLaunch())
local ShopGlobalIcon = InExperienceShop.ShopGlobalIcon
local FFlagEnableFreeTrialTopBarChip = InExperienceShop.FFlagEnableFreeTrialTopBarChip
local FreeTrialChipHost = require(Presentation.FreeTrialChipHost)
local FFlagTopBarShopIconV2 = require(Package.Flags.FFlagTopBarShopIconV2)
local ShopIcon
if FFlagTopBarShopIconV2 then
	ShopIcon = require(Components.Presentation.ShopIcon)
end

local View = Foundation.View
local SelectionCursorProvider = UIBlox.App.SelectionImage.SelectionCursorProvider

local GamepadConnector = require(Components.GamepadConnector)
local GamepadNavigationDialog = require(Presentation.GamepadNavigationDialog)
local HealthBar = CoreGuiCommon.Components.HealthBar
local MenuIcon = require(Package.ComponentsV2.MenuIcon)
local MenuIconContext = require(Components.MenuIconContext)
local MenuNavigationToggleDialog = require(Presentation.GamepadMenu.MenuNavigationToggleDialog)
local TraversalBackButton = require(Components.TraversalBackButton)
local PlaytestModeTooltip = require(Presentation.PlaytestModeTooltip)

local v3 =
	if isInExperienceUIVREnabled then require(Components.VRBottomUnibar) else require(parent.VR.VRBottomBar.VRBottomBar)
local BuildExperience = require(CorePackages.Workspace.Packages.BuildExperience)
local BuildModeLaunch = require(CorePackages.Workspace.Packages.BuildExperiencePlaytestLaunch.BuildModeLaunch)
local BuildPillMenuPortalHost = BuildExperience.BuildPillMenuPortalHost
local UnpublishedPlaytestModeTooltip = BuildExperience.UnpublishedPlaytestModeTooltip
local Analytics = if game:GetEngineFeature("InGameChromeSignalAPI") then require(Chrome.ChromeShared.Analytics) else nil

local JoinVoiceBinder = if game:GetEngineFeature("VoiceChatSupported") and GetFFlagFixSeamlessVoiceIntegrationWithPrivateVoice()
	then require(Chrome.Integrations.JoinVoiceBinder)
	else nil

local PartyMicBinder = require(Chrome.Integrations.Party.PartyMicBinder)
local Unibar = require(Chrome.ChromeShared.Unibar)
local default = require(parent.VoiceChat.VoiceChatServiceManager).default
local VoiceStateContext = require(parent.VoiceChat.VoiceStateContext)
local Service = if v then require(Chrome.Service) else nil

local Constants2 = if v then require(Chrome.ChromeShared.Unibar.Constants) else nil

local CommonIcon = if v then require(Chrome.Integrations.CommonIcon) else nil

local useMappedSignal = if v then require(CorePackages.Workspace.Packages.Chrome).Hooks.useMappedSignal else nil

local mappedSignal = if v and Service and Constants2
	then require(Chrome.ChromeShared.Service.ChromeUtils).MappedSignal.new(
		Service:onIntegrationStatusChanged(),
		function()
			return Service:isWindowOpen(Constants2.IN_EXPERIENCE_SHOP_ID)
		end
	)
	else nil

local toggleInExperienceShopWindow =
	if v then require(Chrome.Integrations.InExperienceShop.ShopWindowLayout).toggleInExperienceShopWindow else nil

local SwitchServerConfirmation = SwitchServer.SwitchServerConfirmation
local GetSwitchServerStore = SwitchServer.GetSwitchServerStore

local function getShopGlobalIconEnabled(p)
	if not v then
		return false
	end
	local getShopGlobalIconStore = InExperienceShop.GetShopGlobalIconStore
	return if getShopGlobalIconStore then getShopGlobalIconStore(p).getEnabled(p) else false
end

local function getShopGlobalStatusIndicatorEnabled(p)
	if not v then
		return false
	end
	local getShopGlobalIconStore = InExperienceShop.GetShopGlobalIconStore
	return if getShopGlobalIconStore then getShopGlobalIconStore(p).getStatusIndicatorEnabled(p) else false
end

local function handleShopGlobalIconActivated()
	if not v then
		return
	end
	if FFlagCenterInExperienceShopWindow then
		if toggleInExperienceShopWindow then
			toggleInExperienceShopWindow()
		end
	elseif Service and Constants2 then
		Service:toggleWindow(Constants2.IN_EXPERIENCE_SHOP_ID)
	end
end

local function canShowAssistantBuild() -- 1 equivalent call inferred from this helper
	return BuildModeLaunch:hasBuildMode() and not VRService.VREnabled
end

local function getShouldEnableSwitchServer(player)
	if not v2 then
		return false
	end

	return if GetSwitchServerStore then GetSwitchServerStore(player).shouldEnableSwitchServer(player) else false
end

local function getIsConfirmationOpen(p)
	if not v2 then
		return false
	end

	return if GetSwitchServerStore then GetSwitchServerStore(p).isConfirmationOpen(p) else false
end

local function TopBarApp(_)
	local appPolicy = UniversalAppPolicy.useAppPolicy(function(p)
		return p.getShowGameAgeRating()
	end)

	local signalState = SignalsReact.useSignalState(function(p)
		return CoreGuiCommon.Stores.GetKeepOutAreasStore(p)
	end)
	local signalState2 = SignalsReact.useSignalState(function(p)
		return Display.GetDisplayStore(p).getUIScale(p)
	end)

	local signalState3
	local showStatusIndicator
	local onActivated
	local isActive
	if v and not FFlagTopBarShopIconV2 then
		signalState3 = SignalsReact.useSignalState(getShopGlobalIconEnabled)
		showStatusIndicator = SignalsReact.useSignalState(getShopGlobalStatusIndicatorEnabled)
		onActivated = handleShopGlobalIconActivated
		React.useEffect(function()
			return InExperienceShop.initShopGlobalIcon and InExperienceShop.initShopGlobalIcon() or function() end
		end, {})
		local fn = useMappedSignal or function() end
		isActive = fn(mappedSignal)
	end

	local ref = React.useRef(nil)
	local spatial = isSpatial()
	local setState
	if fFlagExperienceAgeRatingBadge then
		spatial, setState = React.useState(spatial)
	end
	local eligible = ExperienceAgeRatingPolicy.isEligible(appPolicy, true, true, spatial)
	local ref2 = React.useRef(nil)

	local showTopBar = GamepadConnector:getShowTopBar()
	local state, setState2 = React.useBinding(showTopBar:get())

	React.useEffect(function()
		if not isSpatial() then
			GamepadConnector:connectToTopbar()
		end
		local vREnabledChangedConnection = VRService:GetPropertyChangedSignal("VREnabled"):Connect(function()
			if fFlagExperienceAgeRatingBadge then
				setState(isSpatial())
			end
			if isSpatial() then
				GamepadConnector:disconnectFromTopbar()
			else
				GamepadConnector:connectToTopbar()
			end
		end)

		local connection = showTopBar:connect(function()
			setState2(showTopBar:get())
		end)
		return function()
			if vREnabledChangedConnection then
				vREnabledChangedConnection:Disconnect()
			end
			GamepadConnector:disconnectFromTopbar()
			if signalState then
				signalState.cleanup()
			end
			connection:disconnect()
		end
	end, {})

	local callback = React.useCallback(function(guiObject)
		signalState.setKeepOutArea(Constants.TopBarKeepOutAreaId, guiObject.AbsolutePosition, guiObject.AbsoluteSize)
	end, { signalState })

	local xOffset = Constants.ScreenSideOffset * signalState2
	local yOffset = Constants.TopBarHeight * signalState2
	local buttonSize = Constants.TopBarButtonHeight * signalState2
	local yOffset2 = Constants.TopBarTopMargin * signalState2

	local signalState4, signalState5
	local setConfirmationOpen
	if v2 then
		signalState4 = SignalsReact.useSignalState(getShouldEnableSwitchServer)
		signalState5 = SignalsReact.useSignalState(getIsConfirmationOpen)
		setConfirmationOpen = GetSwitchServerStore(false).setConfirmationOpen
	end

	local controls = React.createElement(View, {
		tag = "anchor-top-left auto-x row gap-small",
		Size = UDim2.fromOffset(0, buttonSize),
		onAbsoluteSizeChanged = if fFlagExperienceAgeRatingBadge then nil else callback,
		onAbsolutePositionChanged = if fFlagExperienceAgeRatingBadge then nil else callback,
		Position = if fFlagExperienceAgeRatingBadge then nil else UDim2.new(0, xOffset, 0, yOffset2),
		Visible = state,
	}, {
		MenuIcon = if not isSideSheetEnabled
			then React.createElement(SelectionCursorProvider, {}, {
				Icon = React.createElement(MenuIcon, {
					buttonSize = if fFlagExperienceAgeRatingBadge then buttonSize else nil,
					showBadgeOver12 = appPolicy and not eligible,
					menuIconRef = ref2,
					unibarMenuRef = ref,
				}),
			})
			else nil,
		TraversalBackButton = if FFlagAddTraversalBackButton then React.createElement(TraversalBackButton) else nil,
		UnibarFrame = React.createElement(MenuIconContext.Provider, {
			value = {
				menuIconRef = ref2,
				replacesAgeRating = eligible,
			},
		}, {
			React.createElement(Unibar, {
				layoutOrder = 2,
				onMinWidthChanged = function() end,
				onAreaChanged = function() end,
				menuRef = ref,
			}),
		}),
		ShopIcon = if FFlagTopBarShopIconV2 and v
			then React.createElement(ShopIcon, {
				buttonSize = buttonSize,
				layoutOrder = 3,
			})
			else nil,

		ShopGlobalIcon = if not FFlagTopBarShopIconV2 and v and signalState3 and ShopGlobalIcon ~= nil
			then React.createElement(ShopGlobalIcon, {
				buttonSize = buttonSize,
				layoutOrder = 3,
				showStatusIndicator = showStatusIndicator,
				onActivated = onActivated,
				isActive = isActive,
				icon = if not FFlagExperienceShopNewIconography and CommonIcon and mappedSignal
					then CommonIcon("BuildingStore", nil, mappedSignal)
					else nil,
			})
			else nil,

		RestyleTimer = if FFlagEnableRestyleTopBar and FFlagUseUIOverlayForCloudPlay
			then React.createElement(RestyleTimer, {
				buttonSize = buttonSize,
				layoutOrder = 4,
				showTopBar = showTopBar,
			})
			else nil,
	})

	return React.createElement("ScreenGui", {
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 6,
	}, {
		Popups = React.createElement(
			View,
			{ tag = "size-full" },
			{
				MenuNavigationToggleDialog = if FFlagAddMenuNavigationToggleDialog
					then React.createElement(MenuNavigationToggleDialog, {
						Position = UDim2.fromScale(0.5, 0.1),
						GamepadConnector = GamepadConnector,
					})
					else nil,

				GamepadNavigationDialog =
					if FFlagGamepadNavigationDialogABTest then React.createElement(GamepadNavigationDialog) else nil,

				SwitchServerConfirmation = if signalState4 and signalState5
					then React.createElement(SwitchServerConfirmation, {
						setSwitchServerConfirmationOpen = setConfirmationOpen,
					})
					else nil,
			}
		),

		Binders = React.createElement(
			React.Fragment,
			{},
			{
				JoinVoiceBinder = if JoinVoiceBinder then React.createElement(JoinVoiceBinder) else nil,

				PartyMicBinder = if GetFFlagEnableCrossExpVoice() then React.createElement(PartyMicBinder) else nil,

				ChromeAnalytics = if Analytics then React.createElement(Analytics) else nil,
			}
		),
		PlaytestTooltip =
			if FFlagEnablePlaytestModeUnibar then React.createElement(PlaytestModeTooltip, {
				anchorRef = ref,
			}) else nil,

		UnpublishedPlaytestTooltip = if FFlagEnableTeamTestLua
			then React.createElement(UnpublishedPlaytestModeTooltip, {
				anchorRef = ref,
				isVisible = state,
			})
			else nil,

		TopBarFrame = React.createElement(View, { Size = UDim2.new(1, 0, 0, yOffset) }, {
			TopLeftFrame = if fFlagExperienceAgeRatingBadge
				then React.createElement(View, {
					tag = "row align-y-center gap-small auto-x",
					Size = UDim2.fromOffset(0, buttonSize),
					Position = UDim2.new(0, xOffset, 0, yOffset2),
					onAbsoluteSizeChanged = callback,
					onAbsolutePositionChanged = callback,
				}, {
					Controls = controls,
					AgeRating = if eligible
						then React.createElement(ExperienceAgeRatingBadge, {
							universeId = tostring(game.GameId),
							layoutOrder = 1,
						})
						else nil,
				})
				else controls,

			TopRightFrame = React.createElement(View, {
				tag = "anchor-top-right auto-x",
				Size = UDim2.fromOffset(0, buttonSize),
				Position = UDim2.new(1, -xOffset, 0, yOffset2),
			}, {
				BuildPillMenu = if FFlagAppNavMyStatsTab and canShowAssistantBuild() -- inferred equivalent call
					then React.createElement(BuildPillMenuPortalHost)
					else nil,

				HealthBar = React.createElement(HealthBar),
			}),
			FreeTrialChipHost = if FFlagEnableFreeTrialTopBarChip
				then React.createElement(FreeTrialChipHost, {
					position = UDim2.new(1, -xOffset, 0, yOffset2),
					size = UDim2.new(0.5, -xOffset, 0, buttonSize),
					visible = state,
				})
				else nil,
		}),

		VRBottomBar = if VRService.VREnabled
			then React.createElement(VoiceStateContext.Provider, {}, {
				VRBottomBar = VoiceStateContext.withVoiceState(function(p)
					return React.createElement(v3, {
						voiceChatServiceManager = default,
						voiceEnabled = p.voiceEnabled,
						voiceState = p.voiceState,
						showBadgeOver12 = if isInExperienceUIVREnabled then appPolicy else nil,
					})
				end),
			})
			else nil,
	})
end

return TopBarApp