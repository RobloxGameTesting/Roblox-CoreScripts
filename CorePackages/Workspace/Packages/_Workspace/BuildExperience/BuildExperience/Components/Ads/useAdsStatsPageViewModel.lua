local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local useGetAdCampaigns = require(script.Parent.useGetAdCampaigns)
local useGetCampaignStats = require(script.Parent.useGetCampaignStats)
local useGetAdCampaignEligibility = require(script.Parent.useGetAdCampaignEligibility)
local useCreateAdCampaign = require(script.Parent.useCreateAdCampaign)
local adCampaignEligibilityUtils = require(script.Parent.adCampaignEligibilityUtils)
local adCampaignScheduleUtils = require(script.Parent.adCampaignScheduleUtils)
local getAdsManagerUrl = require(script.Parent.getAdsManagerUrl)
local useOpenWebViewWithResumeRefresh = require(BuildExperience.utils.useOpenWebViewWithResumeRefresh)
local CampaignStats = require(parent.DataHydration.CampaignStats)
local AdsStatsView = require(script.Parent.AdsStatsView)
local PastCampaignRow = require(script.Parent.PastCampaignRow)
local StatsCard = require(BuildExperience.Components.Analytics.StatsCard.StatsCard)
local AnalyticsUnit = require(BuildExperience.Analytics.AnalyticsUnit)
local StatsCardValueFormat = require(BuildExperience.Components.Analytics.StatsCard.StatsCardValueFormat)
local Foundation = require(parent.Foundation)
local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local FFlagEnablePaidAds = require(BuildExperience.Flags.FFlagEnablePaidAds)
local FFlagBuildAdsFundedNotCreatedError = require(parent.SharedFlags).FFlagBuildAdsFundedNotCreatedError
local FFlagBuildAdsManagerUniverseUrl = require(BuildExperience.Flags.FFlagBuildAdsManagerUniverseUrl)
local FFlagBuildExperienceAdsAndRobuxTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceAdsAndRobuxTelemetry)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)

local IconName = Foundation.Enums.IconName
local IconPosition = Foundation.Enums.IconPosition

local MS_PER_DAY = adCampaignScheduleUtils.MS_PER_DAY
local toStartMs = adCampaignScheduleUtils.toStartMs
local campaignEndMs = adCampaignScheduleUtils.campaignEndMs
local campaignEndExclusiveMs = adCampaignScheduleUtils.campaignEndExclusiveMs

local WINDOW_DAYS = CampaignStats.WINDOW_DAYS
local v = { plays = 0, adClicks = 0, adViews = 0, playtimeSeconds = 0 }

local function toPlaytimeMinutes(playtimeSeconds: number): number -- 1 equivalent call inferred from this helper
	return playtimeSeconds / 60
end

local function formatDateRange(dateRange: string, startMs: number?, endMs: number?)
	if startMs == nil or endMs == nil or startMs <= 0 then
		return nil
	end
	local formattedCampaignDates = {
		startDate = LocalizationStrings.formatCampaignDate(startMs),
		endDate = LocalizationStrings.formatCampaignDate(endMs),
	}
	local text = string.gsub(dateRange, "{(%w+)}", function(key: string)
		return formattedCampaignDates[key] or "{" .. key .. "}"
	end)
	return text
end

local function scalarCard(title: string, statValue: number, statIcon, hasData: boolean) -- 3 equivalent calls inferred from this helper
	return {
		title = title,
		statValue = statValue,
		statUnit = AnalyticsUnit.Scalar,
		statValueFormat = StatsCardValueFormat.Regular,
		statIcon = statIcon,
		statIconPosition = IconPosition.Left,
		deltaValue = 0,
		deltaUnit = AnalyticsUnit.Percent,
		hasData = hasData,
	}
end

local function useAdsStatsPageViewModel(universeId: number?, p, p2, p3: number?, p4, p5)
	local getAdCampaigns, kind = useGetAdCampaigns(p)

	local found = false
	if getAdCampaigns ~= nil and universeId ~= nil then
		local targetUniverseId = tostring(universeId)
		for _, getAdCampaign in getAdCampaigns do
			if getAdCampaign.targetUniverseId == targetUniverseId then
				found = true
				break
			end
		end
	end

	local universeId2 = if found then universeId else nil
	local getCampaignStats, kind2, v2 = useGetCampaignStats(universeId2, p2)
	local current, kind3 = useGetAdCampaignEligibility(universeId, p4)
	local createAdCampaign = useCreateAdCampaign(universeId, nil, p5)
	local isPromotionSheetOpen, setIsPromotionSheetOpen = React.useState(false)

	local adCampaignRunStartTimeMs, setAdCampaignRunStartTimeMs = React.useState(nil)
	local state
	local setState
	if FFlagEnablePaidAds then
		state, setState = React.useState(nil)
	end
	local state2, setState2 = React.useState(false)
	local ref = React.useRef(nil)

	local onClosePromotionSheet = React.useCallback(function()
		setIsPromotionSheetOpen(false)
		if FFlagEnablePaidAds then
			if FFlagBuildAdsFundedNotCreatedError then
				createAdCampaign.dismissCreateError()
			else
				createAdCampaign.clearCreateError()
			end
		end
	end, { createAdCampaign.clearCreateError, createAdCampaign.dismissCreateError })

	local state3, setState3 = React.useState(false)
	local onDismissCreateSuccessToast = React.useCallback(function()
		setState3(false)
	end, {})

	local ref2 = React.useRef(false)

	local ref3 = if FFlagBuildExperienceAdsAndRobuxTelemetry then React.useRef(false) else nil
	React.useEffect(function()
		local current = ref2.current
		ref2.current = createAdCampaign.isCreatePending

		if
			FFlagBuildExperienceAdsAndRobuxTelemetry
			and ref3 ~= nil
			and current
			and not createAdCampaign.isCreatePending
		then
			ref3.current = createAdCampaign.hasCreateError
		end
		if current and not createAdCampaign.isCreatePending and not createAdCampaign.hasCreateError then
			setIsPromotionSheetOpen(false)
			setState3(true)
			setState2(ref.current ~= nil)
		end
	end, { createAdCampaign.isCreatePending, createAdCampaign.hasCreateError })

	React.useEffect(
		function()
			local flag = kind3 == "Ready" and current ~= nil and current ~= ref.current

			if state2 and (flag or kind3 == "Failed") then
				ref.current = nil
				setState2(false)
			end
		end,
		{
			state2,
			kind3,
			current,
		}
	)

	React.useEffect(function()
		ref.current = nil
		setState2(false)
		if FFlagBuildExperienceAdsAndRobuxTelemetry and ref3 ~= nil then
			ref3.current = false
		end
		if FFlagEnablePaidAds then
			setState(nil)
		end
	end, { universeId })

	local result = React.useMemo(function()
		return if p3 ~= nil then p3 else DateTime.now().UnixTimestampMillis
	end, { p3 })

	local localization = useLocalization({
		gamePlays = LocalizationStrings.ADS_STATS_GAME_PLAYS,
		adClicks = LocalizationStrings.ADS_STATS_AD_CLICKS,
		adViews = LocalizationStrings.ADS_STATS_AD_VIEWS,
		playTime = LocalizationStrings.ADS_STATS_PLAY_TIME,
		pastCampaigns = LocalizationStrings.ADS_STATS_PAST_CAMPAIGNS,
		error = LocalizationStrings.ADS_STATS_ERROR,
		dateRange = LocalizationStrings.ADS_STATS_DATE_RANGE,
		create = LocalizationStrings.PROMOTION_CREATE_BUTTON,
		emptyTitle = LocalizationStrings.ADS_STATS_EMPTY_TITLE,
		emptySubtitle = LocalizationStrings.ADS_STATS_EMPTY_SUBTITLE,
		emptyTitleFree = LocalizationStrings.ADS_STATS_EMPTY_TITLE_FREE,
		emptySubtitleFree = LocalizationStrings.ADS_STATS_EMPTY_SUBTITLE_FREE,
		adsManager = LocalizationStrings.ADS_STATS_ADS_MANAGER,
		createSuccess = LocalizationStrings.ADS_STATS_CREATE_SUCCESS,
	})
	local gamePlays = localization.gamePlays
	local adClicks = localization.adClicks
	local adViews = localization.adViews
	local playTime = localization.playTime
	local pastCampaigns = localization.pastCampaigns
	local err = localization.error

	local dateRange = localization.dateRange

	local entry = localization[Localization.RobloxLocaleIdKey]

	local result2 = React.useMemo(
		function()
			local getAdCampaigns2 = getAdCampaigns or {}
			local getCampaignStats2 = getCampaignStats or {}
			local difference = result - WINDOW_DAYS * MS_PER_DAY

			local targetUniverseId = if universeId ~= nil then tostring(universeId) else nil

			local list = {}
			local list2 = {}

			for _, getAdCampaign in getAdCampaigns2 do
				if targetUniverseId == nil or getAdCampaign.targetUniverseId ~= targetUniverseId then
					continue
				end

				local stats = getCampaignStats2[getAdCampaign.id] or v
				local startMs = toStartMs(getAdCampaign.schedule.startTime)
				local endMs = campaignEndMs(startMs, getAdCampaign.schedule.durationInDays)

				local isCANCELLED = getAdCampaign.status == "CANCELLED"
				local campaignEndExclusiveMs2 = campaignEndExclusiveMs(startMs, getAdCampaign.schedule.durationInDays)
				if not isCANCELLED and campaignEndExclusiveMs2 > result then
					table.insert(list, { id = getAdCampaign.id, stats = stats, startMs = startMs, endMs = endMs })
				elseif startMs >= difference then
					table.insert(list2, { stats = stats, startMs = startMs, endMs = endMs })
				end
			end

			table.sort(list, function(a, b): boolean
				if a.startMs == b.startMs then
					return a.id < b.id
				end
				return a.startMs > b.startMs
			end)
			table.sort(list2, function(a, b)
				return a.endMs > b.endMs
			end)

			local function buildSummaryCards(stats)
				return {
					scalarCard(gamePlays, stats.plays, IconName.CirclePlay, not v2.plays), -- inferred equivalent call

					scalarCard(adClicks, stats.adClicks, IconName.Crosshairs, not v2.adClicks), -- inferred equivalent call

					scalarCard(adViews, stats.adViews, IconName.Eye, not v2.adViews), -- inferred equivalent call
					{
						title = playTime,
						statValue = toPlaytimeMinutes(stats.playtimeSeconds), -- inferred equivalent call
						statUnit = AnalyticsUnit.Temporal,
						statIcon = IconName.Clock,
						statIconPosition = IconPosition.Left,
						deltaValue = 0,
						deltaUnit = AnalyticsUnit.Percent,
						hasData = not v2.playtimeSeconds,
					},
				}
			end

			local activeCampaigns = {}
			for _, item in list do
				table.insert(activeCampaigns, {
					id = item.id,
					dateText = formatDateRange(dateRange, item.startMs, item.endMs) or "",
					summaryCards = buildSummaryCards(item.stats),
				})
			end

			local pastCampaigns = {}
			for _, item in list2 do
				table.insert(pastCampaigns, {
					dateText = formatDateRange(dateRange, item.startMs, item.endMs) or "",
					adViews = if v2.adViews then nil else item.stats.adViews,
					adClicks = if v2.adClicks then nil else item.stats.adClicks,
					gamePlays = if v2.plays then nil else item.stats.plays,
					labels = {
						adViews = adViews,
						adClicks = adClicks,
						gamePlays = gamePlays,
					},
				})
			end

			return {
				activeCampaigns = activeCampaigns,
				pastCampaigns = pastCampaigns,
			}
		end,
		{
			universeId,
			getAdCampaigns,
			getCampaignStats,
			v2,
			result,
			gamePlays,
			adClicks,
			adViews,
			playTime,
			dateRange,
			entry,
		}
	)
	local hasCampaigns = #result2.activeCampaigns > 0 or #result2.pastCampaigns > 0

	local isFailed = kind == "Failed" or found and kind2 == "Failed"
	local isNotReady = not hasCampaigns and universeId ~= nil and kind3 == "NotReady"
	local isNotReady2 = not isFailed and (kind == "NotReady" or found and kind2 == "NotReady" or isNotReady)

	local showCreateSuccessToast = state3 and not isNotReady2 and not isFailed

	local offer = if current ~= nil then current.offer else nil

	local selectableOffers = if FFlagEnablePaidAds then adCampaignEligibilityUtils.getSelectableOffers(current) else nil

	local durationDays = if offer ~= nil then offer.durationDays else nil
	local adCampaignRunEndTimeMs
	if adCampaignRunStartTimeMs ~= nil and durationDays ~= nil then
		adCampaignRunEndTimeMs = adCampaignRunStartTimeMs + math.max(0, durationDays - 1) * MS_PER_DAY
	end

	local freeCredit = adCampaignEligibilityUtils.hasFreeCredit(current)

	local v3 = adCampaignEligibilityUtils.isEligibleForFreePromotion(current) and freeCredit

	local canCreateCampaign = adCampaignEligibilityUtils.canCreateCampaign(current)

	local emptyTitle = if v3 then localization.emptyTitleFree else localization.emptyTitle
	local emptySubtitle = if v3 then localization.emptySubtitleFree else localization.emptySubtitle

	local adsManager = localization.adsManager

	local openWebViewWithResumeRefresh = if FFlagBuildAdsManagerUniverseUrl
		then useOpenWebViewWithResumeRefresh(
			getAdsManagerUrl.getAdsManagerUrl(universeId),
			adsManager,
			createAdCampaign.refresh
		)
		else useOpenWebViewWithResumeRefresh(
			getAdsManagerUrl.getDefaultAdsManagerUrl(),
			adsManager,
			createAdCampaign.refresh
		)

	local onCreatePrimary = React.useCallback(
		function()
			if state2 then
				return
			end
			if FFlagBuildExperienceAdsAndRobuxTelemetry then
				sendBuildExperienceEvent("AD_CAMPAIGN_CREATE_ENTRY_CLICK", { universeId = universeId }, {
					context = "get_users",
					isInExperience = game.GameId == 0 and "false" or "true",
					destination = canCreateCampaign and "sheet" or "ads_manager",
				})
			end
			if canCreateCampaign then
				setState3(false)
				if not FFlagEnablePaidAds then
					createAdCampaign.clearCreateError()
				end
				setAdCampaignRunStartTimeMs(DateTime.now().UnixTimestampMillis)
				if FFlagEnablePaidAds then
					setState(function(p)
						if createAdCampaign.hasCreateError and p ~= nil then
							return p
						end
						return selectableOffers
					end)
				end
				setIsPromotionSheetOpen(true)
			else
				openWebViewWithResumeRefresh()
			end
		end,
		{
			state2,
			canCreateCampaign,
			openWebViewWithResumeRefresh,
			createAdCampaign.clearCreateError,
			createAdCampaign.hasCreateError,
			selectableOffers,
			if FFlagBuildExperienceAdsAndRobuxTelemetry then universeId else nil,
		}
	)
	local onCreateCampaign = React.useCallback(
		function(p)
			if FFlagBuildExperienceAdsAndRobuxTelemetry then
				local state = {
					context = "get_users",
					isInExperience = game.GameId == 0 and "false" or "true",
					isRetry = ref3 ~= nil and ref3.current and "true" or "false",
				}
				if FFlagEnablePaidAds and p ~= nil then
					state.campaignOption = p.campaignOption
					state.fundingType = p.paymentType
				end
				sendBuildExperienceEvent("AD_CAMPAIGN_CREATE_CLICK", { universeId = universeId }, state)
			end
			ref.current = current
			createAdCampaign.createCampaign(if FFlagEnablePaidAds then p else nil)
		end,
		{
			current,
			createAdCampaign.createCampaign,
			if FFlagBuildExperienceAdsAndRobuxTelemetry then universeId else nil,
		}
	)

	return {
		activeCampaigns = result2.activeCampaigns,
		universeId = if FFlagBuildAdsManagerUniverseUrl then universeId else nil,
		pastCampaignsTitle = pastCampaigns,
		pastCampaigns = result2.pastCampaigns,
		errorText = err,
		isLoading = isNotReady2,
		isFailed = isFailed,
		hasCampaigns = hasCampaigns,
		emptyTitle = emptyTitle,
		emptySubtitle = emptySubtitle,
		createButtonText = localization.create,

		createButtonIsExternal = not canCreateCampaign,
		isPromotionCreatePending = createAdCampaign.isCreatePending or state2,
		hasPromotionCreateError = createAdCampaign.hasCreateError,
		promotionCreateErrorKind = createAdCampaign.createErrorKind,
		showCreateSuccessToast = showCreateSuccessToast,
		createSuccessToastText = localization.createSuccess,
		onDismissCreateSuccessToast = onDismissCreateSuccessToast,
		isPromotionSheetOpen = isPromotionSheetOpen,
		adCampaignDurationDays = durationDays,
		adCampaignEstimatedPriceRobux = if offer ~= nil then offer.displayAmountRobux else nil,
		adCampaignOffers = state,
		adCampaignRunStartTimeMs = adCampaignRunStartTimeMs,
		adCampaignRunEndTimeMs = adCampaignRunEndTimeMs,
		onCreatePrimary = onCreatePrimary,
		onClosePromotionSheet = onClosePromotionSheet,
		onCreateCampaign = onCreateCampaign,
	}
end

return useAdsStatsPageViewModel