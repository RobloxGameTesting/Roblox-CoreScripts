local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Navigation = require(parent.Navigation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local useOpenWebView = require(parent.WebViewUtils).useOpenWebView
local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)

local GoalLockedActionId = require(BuildExperience.Analytics.Goals.GoalLockedActionId)
local GoalTypes = require(BuildExperience.Analytics.Goals.GoalTypes)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local FFlagBuildAdsManagerUniverseUrl = require(BuildExperience.Flags.FFlagBuildAdsManagerUniverseUrl)
local FFlagBuildExperienceAdsAndRobuxTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceAdsAndRobuxTelemetry)
local FFlagBuildExperienceMonetizationNativeUI = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationNativeUI)
local FFlagEnablePaidAds = require(BuildExperience.Flags.FFlagEnablePaidAds)
local FFlagBuildAdsFundedNotCreatedError = require(parent.SharedFlags).FFlagBuildAdsFundedNotCreatedError
local adCampaignEligibilityUtils = require(BuildExperience.Components.Ads.adCampaignEligibilityUtils)
local adCampaignScheduleUtils = require(BuildExperience.Components.Ads.adCampaignScheduleUtils)
local AdCampaignCreatedToast = require(BuildExperience.Components.Ads.AdCampaignCreatedToast)
local CreateAdCampaignSheetContainer = require(BuildExperience.Components.Ads.CreateAdCampaignSheet.CreateAdCampaignSheetContainer)
local getAdsManagerUrl = require(BuildExperience.Components.Ads.getAdsManagerUrl).getAdsManagerUrl
local useCreateAdCampaign = require(BuildExperience.Components.Ads.useCreateAdCampaign)
local useGetAdCampaignEligibility = require(BuildExperience.Components.Ads.useGetAdCampaignEligibility)
local useGetAdCampaigns = require(BuildExperience.Components.Ads.useGetAdCampaigns)
local ExperienceShareOverlays = require(BuildExperience.Components.ShareAudience.ExperienceShareOverlays)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local BuildNavigationParams = require(BuildExperience.utils.BuildNavigationParams)
local useExperienceShareFlow = require(BuildExperience.utils.useExperienceShareFlow)

local urlBuilder = UrlBuilder.fromString("create:dashboard/creations/experiences/{universeId}/monetization/developer-products")

local function useCreateAdAction(universeId: number)
	local localization = useLocalization({
		adsManager = LocalizationStrings.ADS_STATS_ADS_MANAGER,
		createSuccess = LocalizationStrings.ADS_STATS_CREATE_SUCCESS,
	})
	local openWebView = useOpenWebView()
	local adsManager = localization.adsManager

	local current, kind = useGetAdCampaignEligibility(if FFlagEnablePaidAds then universeId else nil)
	local createAdCampaign = useCreateAdCampaign(universeId)
	local clearCreateError = createAdCampaign.clearCreateError
	local dismissCreateError = createAdCampaign.dismissCreateError
	local createCampaign = createAdCampaign.createCampaign
	local isCreatePending = createAdCampaign.isCreatePending
	local hasCreateError = createAdCampaign.hasCreateError

	local isOpen, setIsOpen = React.useState(false)
	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(nil)
	local state3, setState3 = React.useState(false)
	local ref = React.useRef(nil)

	local canCreateCampaign = adCampaignEligibilityUtils.canCreateCampaign(current)

	local getAdCampaigns, kind2 = useGetAdCampaigns()
	local activeCampaign = kind2 == "Ready"
		and adCampaignScheduleUtils.hasActiveCampaign(getAdCampaigns, universeId, DateTime.now().UnixTimestampMillis)
	local isEligible = not activeCampaign

	local onActivate = React.useCallback(
		function()
			if state3 then
				return
			end

			if not FFlagEnablePaidAds or not canCreateCampaign then
				openWebView(getAdsManagerUrl(universeId), adsManager)
				return
			end

			setState(false)

			setState2(function(p)
				if hasCreateError and p ~= nil then
					return p
				end
				return adCampaignEligibilityUtils.campaignSheetTerms(current, DateTime.now().UnixTimestampMillis)
			end)
			setIsOpen(true)
		end,
		{
			state3,
			canCreateCampaign,
			openWebView,
			universeId,
			adsManager,
			clearCreateError,
			hasCreateError,
			current,
		}
	)

	local onClose = React.useCallback(function()
		setIsOpen(false)
		if FFlagBuildAdsFundedNotCreatedError then
			dismissCreateError()
		else
			clearCreateError()
		end
	end, { clearCreateError, dismissCreateError })

	local onCreate = React.useCallback(function(p)
		ref.current = current
		createCampaign(p)
	end, { current, createCampaign })

	local ref2 = React.useRef(false)
	React.useEffect(function()
		local current = ref2.current
		ref2.current = isCreatePending
		if current and not isCreatePending and not hasCreateError then
			setIsOpen(false)
			setState(true)
			setState3(ref.current ~= nil)
		end
	end, { isCreatePending, hasCreateError })

	React.useEffect(function()
		local flag = kind == "Ready" and current ~= nil and current ~= ref.current
		if state3 and (flag or kind == "Failed") then
			ref.current = nil
			setState3(false)
		end
	end, { state3, kind, current })

	React.useEffect(function()
		ref.current = nil
		setState3(false)
		setState2(nil)
	end, { universeId })

	local onClose2 = React.useCallback(function()
		setState(false)
	end, {})

	local runStartMs = if state2 ~= nil then state2.runStartMs else nil
	local durationDays = if state2 ~= nil then state2.durationDays else nil

	local overlay = if FFlagEnablePaidAds
		then React.createElement(React.Fragment, nil, {
			Sheet = React.createElement(CreateAdCampaignSheetContainer, {
				universeId = if FFlagBuildAdsManagerUniverseUrl or FFlagBuildExperienceAdsAndRobuxTelemetry
					then universeId
					else nil,

				isOpen = isOpen,
				onClose = onClose,
				onCreate = onCreate,
				waitForCreateResult = true,
				isCreatePending = isCreatePending or state3,
				hasCreateError = hasCreateError,
				createErrorKind = createAdCampaign.createErrorKind,
				useLocalRunDates = true,
				campaignDurationDays = durationDays,
				estimatedPriceRobux = if state2 ~= nil then state2.estimatedPriceRobux else nil,
				campaignOffers = if state2 ~= nil then state2.campaignOffers else nil,
				runStartTimeMs = runStartMs,
				runEndTimeMs = if runStartMs ~= nil and durationDays ~= nil
					then adCampaignScheduleUtils.campaignEndMs(runStartMs, durationDays)
					else nil,
			}),

			Toast = if state
				then React.createElement(AdCampaignCreatedToast, {
					onClose = onClose2,
					testId = "GoalAdCampaignCreatedToast",
					title = localization.createSuccess,
				})
				else nil,
		})
		else nil

	local isNotReady = kind2 == "NotReady"

	return React.useMemo(function()
		return { onActivate = onActivate, isEligible = isEligible, isLoading = isNotReady, overlay = overlay }
	end, { onActivate, overlay, isEligible, isNotReady })
end

local function useSellItemsAction(universeId: number, navigation, target)
	local localization = useLocalization({ creatorHub = LocalizationStrings.GAME_CONFIGURATION_CREATOR_HUB })
	local openWebView = useOpenWebView()
	local creatorHub = localization.creatorHub

	local onActivate = React.useCallback(function()
		if FFlagBuildExperienceMonetizationNativeUI and navigation ~= nil and target ~= nil then
			navigation.navigate("BuildMonetization", { target = target })
		else
			openWebView(urlBuilder({ universeId = universeId }), creatorHub)
		end
	end, { universeId, navigation, target, openWebView, creatorHub })

	return React.useMemo(function()
		return { onActivate = onActivate, isEligible = true }
	end, { onActivate })
end

local function useShareWithFriendsAction(universeId: number, placeId: number?)
	local experienceShareFlow = useExperienceShareFlow(universeId, placeId)
	local onShare = experienceShareFlow.onShare

	local overlay = React.createElement(ExperienceShareOverlays, {
		activeDialog = experienceShareFlow.activeDialog,
		hasShareError = experienceShareFlow.hasShareError,
		onCancel = experienceShareFlow.onCancelDialog,
		onConfirmFriends = experienceShareFlow.onConfirmFriends,
		onConfirmPlaytesters = experienceShareFlow.onConfirmPlaytesters,
	})

	return React.useMemo(function()
		return { onActivate = onShare, isEligible = true, overlay = overlay }
	end, { onShare, overlay })
end

local function useGoalLockedActions(universeId: number)
	local navigation = Navigation.useNavigation()
	local target = if navigation ~= nil then BuildNavigationParams.getTarget(navigation) else nil

	local createAdAction = useCreateAdAction(universeId)
	local sellItemsAction = useSellItemsAction(universeId, navigation, target)
	local shareWithFriendsAction = useShareWithFriendsAction(universeId, if target ~= nil then target.placeId else nil)

	local actions = React.useMemo(function()
		return {
			[GoalLockedActionId.CreateAd] = createAdAction,
			[GoalLockedActionId.SellItems] = sellItemsAction,
			[GoalLockedActionId.ShareWithFriends] = shareWithFriendsAction,
		}
	end, { createAdAction, sellItemsAction, shareWithFriendsAction })

	return { actions = actions }
end

return useGoalLockedActions