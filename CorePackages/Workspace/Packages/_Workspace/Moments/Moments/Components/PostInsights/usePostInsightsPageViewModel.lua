local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local LocalizationService = game:GetService("LocalizationService")

local AnalyticsMetricChart = require(parent.AnalyticsMetricChart)
local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local FFlagMomentsCommentsListCountRefresh = require(parent.SharedFlags).FFlagMomentsCommentsListCountRefresh

local abbreviateCount = Localization.abbreviateCount
local NumberLocalization = Localization.NumberLocalization
local useLocalization = Localization.Hooks.useLocalization
local useSignalState = SignalsReact.useSignalState
local useTokens = Foundation.Hooks.useTokens
local ReactionType = MomentsTypes.Enums.ReactionType

local CreatorAnalytics = require(parent.DataHydration.CreatorAnalytics)

local createPostInsightsPageStore = require(script.Parent.createPostInsightsPageStore)
local makeFeedActionFields = require(Moments.Analytics.makeFeedActionFields)
local postInsightsStrings = require(script.Parent.postInsightsStrings)
local usePostInsightsAnalytics = require(script.Parent.usePostInsightsAnalytics)
local toMediaItem = require(Moments.Components.Feed.Media.toMediaItem)

local DataStatus = CreatorAnalytics.DataStatus
local EventNames = MomentsCommon.Analytics.EventNames

local function isAwaitingQueries(items) -- 3 equivalent calls inferred from this helper
	local flag = false
	for _, item in items do
		if item == DataStatus.Failed then
			return false
		end
		if item == DataStatus.NotReady then
			flag = true
		end
	end
	return flag
end

local function getPlayableSeconds(metadata) -- 1 equivalent call inferred from this helper
	local trim = if metadata.edits ~= nil then metadata.edits.trim else nil
	if trim ~= nil and trim.endTime > trim.startTime then
		return trim.endTime - trim.startTime
	end
	local assetTotalDuration = metadata.assetTotalDuration
	return if assetTotalDuration ~= nil and assetTotalDuration > 0 then assetTotalDuration else nil
end

local function percentKey(value: number, robloxLocaleId: string) -- 2 equivalent calls inferred from this helper
	return {
		postInsightsStrings.PERCENT_KEY,
		number = NumberLocalization.localize(math.round(value * 1000) / 10, robloxLocaleId),
	}
end

local reactionTypes = {
	ReactionType.ThumbsUp,
	ReactionType.Heart,
	ReactionType.LaughJoy,
	ReactionType.Wow,
	ReactionType.Cry,
	ReactionType.Fire,
	ReactionType.Skull,
}

local function usePostInsightsPageViewModel(p, callback)
	local tokens = useTokens()
	local localization = useLocalization(postInsightsStrings.PAGE_KEYS)
	local moment = p.moment
	local momentStore = p.momentStore

	local signalState = useSignalState(momentStore.getReactionCount)
	local signalState2 = useSignalState(momentStore.getIndividualReactionCounts)
	local signalState3 = useSignalState(momentStore.getCommentCount)
	local signalState4 = useSignalState(momentStore.getShareCount)
	local signalState5
	local getCommentCountIsCapped = momentStore.getCommentCountIsCapped
	if FFlagMomentsCommentsListCountRefresh and getCommentCountIsCapped ~= nil then
		signalState5 = useSignalState(getCommentCountIsCapped)
	end

	local mediaItem = React.useMemo(function()
		local mediaItem = toMediaItem({ kind = "moment", moment = moment })
		if mediaItem ~= nil then
			mediaItem.cornerRadius = tokens.Radius.Small
		end
		return mediaItem
	end, { moment.momentId })

	local reactionCounts = React.useMemo(function()
		local dict = {}
		for _, state in signalState2 do
			dict[state.reaction] = state.count
		end
		local result = {}
		for _, reactionType in reactionTypes do
			table.insert(result, {
				reactionType = reactionType,
				countText = abbreviateCount(dict[reactionType] or 0, LocalizationService.RobloxLocaleId),
			})
		end
		return result
	end, { signalState2 })

	local postInsightsAnalytics = usePostInsightsAnalytics(moment)
	local robloxLocaleId = LocalizationService.RobloxLocaleId

	local function logPageEvent(p, p2: string, durationMs: number?) -- 2 equivalent calls inferred from this helper
		local recommendationMetadata = moment.recommendationMetadata
		local feedActionFields = makeFeedActionFields(
			moment.momentId,
			if recommendationMetadata ~= nil then recommendationMetadata.feedItemId else nil,
			if recommendationMetadata ~= nil then recommendationMetadata.tracingId else nil,
			p2
		)
		if feedActionFields ~= nil then
			if durationMs ~= nil then
				feedActionFields.durationMs = tostring(durationMs)
			end

			MomentsCommon.Analytics.fireAnalyticsEvent(p, feedActionFields)
		end
	end

	local flag = postInsightsAnalytics.viewsStatus ~= DataStatus.NotReady
		and postInsightsAnalytics.lifetimeStatus ~= DataStatus.NotReady
	local ref = React.useRef(false)
	React.useEffect(function()
		if not flag or ref.current then
			return
		end
		ref.current = true
		logPageEvent(EventNames.PostInsightsPageImpression, "post_insights_impression") -- inferred equivalent call
	end, { flag })

	local ref2 = React.useRef(os.clock())

	local onBack = React.useCallback(function()
		local durationMs = math.round((os.clock() - ref2.current) * 1000)
		logPageEvent(EventNames.PostInsightsBackButtonPressed, "post_insights_back", durationMs) -- inferred equivalent call
		callback()
	end, { callback, moment })

	local lifetimeViews = postInsightsAnalytics.lifetimeViews
	local seconds
	local clamped
	local ratio
	if lifetimeViews ~= nil and lifetimeViews > 0 then
		if postInsightsAnalytics.lifetimeWatchTimeSeconds ~= nil then
			seconds = math.round(postInsightsAnalytics.lifetimeWatchTimeSeconds / lifetimeViews)
		end
		local playableSeconds = getPlayableSeconds(moment.metadata) -- inferred equivalent call
		if postInsightsAnalytics.lifetimeWatchTimeNoReplaySeconds ~= nil and playableSeconds ~= nil then
			local ratio2 = postInsightsAnalytics.lifetimeWatchTimeNoReplaySeconds / lifetimeViews
			clamped = math.min(ratio2 / playableSeconds, 1)
		end
		if postInsightsAnalytics.lifetimeJoins ~= nil then
			ratio = postInsightsAnalytics.lifetimeJoins / lifetimeViews
		end
	end

	local result = React.useMemo(function()
		return {
			averageWatchTime = { postInsightsStrings.DURATION_SECONDS_KEY, seconds = seconds or 0 },
			averageCompletion = percentKey(clamped or 0, robloxLocaleId), -- inferred equivalent call
			gameJoinConversion = percentKey(ratio or 0, robloxLocaleId), -- inferred equivalent call
		}
	end, { seconds or false, clamped or false, ratio or false, robloxLocaleId })
	local localization2 = useLocalization(result)

	local dateTime = if moment.createdAt ~= nil then DateTime.fromIsoDate(moment.createdAt) else nil

	local date = if dateTime ~= nil then dateTime:FormatLocalTime("L", robloxLocaleId) else nil
	local result2 = React.useMemo(function()
		return { postedOn = { postInsightsStrings.POSTED_ON_DATE_KEY, date = date or "" } }
	end, { date or false })
	local localization3 = useLocalization(result2)

	local awaitingQueries = isAwaitingQueries({ -- inferred equivalent call
		postInsightsAnalytics.lifetimeViewsStatus,
		postInsightsAnalytics.lifetimeWatchTimeStatus,
	})
	local awaitingQueries2 = isAwaitingQueries({ -- inferred equivalent call
		postInsightsAnalytics.lifetimeViewsStatus,
		postInsightsAnalytics.lifetimeWatchTimeNoReplayStatus,
	})
	local awaitingQueries3 = isAwaitingQueries({ -- inferred equivalent call
		postInsightsAnalytics.lifetimeViewsStatus,
		postInsightsAnalytics.lifetimeJoinsStatus,
	})
	local overviewMetrics = {
		{
			key = "averageWatchTime",
			label = localization.averageWatchTime,
			valueText = if seconds ~= nil then localization2.averageWatchTime else "—",
			isLoading = awaitingQueries,
		},
		{
			key = "averageCompletion",
			label = localization.averageCompletion,
			valueText = if clamped ~= nil then localization2.averageCompletion else "—",
			isLoading = awaitingQueries2,
		},
		{
			key = "gameJoinConversion",
			label = localization.gameJoinConversion,
			valueText = if ratio ~= nil then localization2.gameJoinConversion else "—",
			isLoading = awaitingQueries3,
		},
	}

	local viewsSeries = postInsightsAnalytics.viewsSeries

	local isOneHour = postInsightsAnalytics.window ~= nil
		and postInsightsAnalytics.window.granularity == CreatorAnalytics.MetricGranularity.OneHour
	local function formatTime(value: string) -- 1 equivalent call inferred from this helper
		local dateTime = DateTime.fromIsoDate(value)
		if dateTime == nil then
			return value
		end
		if isOneHour then
			return (dateTime:FormatLocalTime("LT", robloxLocaleId))
		end
		return (dateTime:FormatUniversalTime("MMM D", robloxLocaleId))
	end
	local isNotReady = postInsightsAnalytics.viewsStatus == DataStatus.NotReady

	local hasData = viewsSeries ~= nil and viewsSeries.hasData

	local isNotReady2 = postInsightsAnalytics.lifetimeViewsStatus == DataStatus.NotReady
	local lifetimeViews2 = lifetimeViews
	if not hasData and lifetimeViews2 == 0 then
		lifetimeViews2 = nil
	end
	local abbreviateCount2 = if lifetimeViews2 ~= nil then abbreviateCount(lifetimeViews2, robloxLocaleId) else "—"
	if not hasData and not isNotReady then
		table.insert(overviewMetrics, 1, {
			key = "totalViews",
			label = localization.totalViews,
			valueText = abbreviateCount2,
			isLoading = isNotReady2,
		})
	end
	local viewsChart = {
		plotId = `views:{moment.momentId}`,
		series = if viewsSeries ~= nil
			then { { id = "views", name = localization.totalViews, points = viewsSeries.points } }
			else nil,

		hasData = hasData,
		hideHeader = true,
		title = localization.totalViews,
		valueText = abbreviateCount2,
		isDeltaPositive = false,
		yAxisFormatter = function(p)
			return abbreviateCount(p.value, robloxLocaleId)
		end,
		xAxisFormatter = function(p)
			return formatTime(p.value) -- inferred equivalent call
		end,
		tooltipFormatters = {
			formatXForPoint = formatTime,
			formatSeriesValueForPoint = function(p)
				return NumberLocalization.localize(p.y, robloxLocaleId)
			end,
		},
		testId = "post-insights-views-chart",
	}

	local description = moment.metadata.description

	local v
	if FFlagMomentsCommentsListCountRefresh and signalState5 ~= nil then
		v = signalState5
	else
		v = moment.comments ~= nil and moment.comments.countIsCapped == true
	end
	return {
		title = localization.title,
		overviewHeading = localization.overview,
		engagementHeading = localization.engagement,
		totalReactionsLabel = localization.totalReactions,
		onBack = onBack,
		mediaItem = mediaItem,
		caption = if description ~= nil and description ~= "" then description else nil,
		postedOnText = if date ~= nil then localization3.postedOn else nil,
		interactionCounts = {
			{
				key = "likes",
				icon = BuilderIcons.Icon.ThumbUp,
				countText = abbreviateCount(signalState or 0, LocalizationService.RobloxLocaleId),
			},
			{
				key = "comments",
				icon = BuilderIcons.Icon.SpeechBubbleAlignLeft,
				countText = abbreviateCount(signalState3 or 0, LocalizationService.RobloxLocaleId) .. (v and "+" or ""),
			},
			{
				key = "shares",
				icon = BuilderIcons.Icon.ArrowThickToRight,
				countText = abbreviateCount(signalState4 or 0, LocalizationService.RobloxLocaleId),
			},
		},
		totalViewsLabel = localization.totalViews,
		totalViewsText = abbreviateCount2,
		isTotalViewsLoading = isNotReady2,
		viewsChart = viewsChart,
		isViewsChartLoading = isNotReady,
		isViewsChartVisible = hasData,
		overviewMetrics = overviewMetrics,
		totalReactionsText = abbreviateCount(signalState or 0, LocalizationService.RobloxLocaleId),
		reactionCounts = reactionCounts,
	}
end

return usePostInsightsPageViewModel