local HttpService = game:GetService("HttpService")

local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local GameLaunch = require(parent.GameLaunch)
local Localization = require(parent.Localization)
local MomentsCommon = require(parent.MomentsCommon)

local LaunchGame = GameLaunch.LaunchGame
local useLocalization = Localization.Hooks.useLocalization

local Analytics = MomentsCommon.Analytics
local EventNames = Analytics.EventNames
local fireAnalyticsEvent = Analytics.fireAnalyticsEvent

local Constants = require(Moments.Constants)
local Constants2 = require(Moments.ExperienceDetailsSheet.Constants)
local Types = require(Moments.ExperienceDetailsSheet.Types)
local emitRecommendationAction = require(Moments.Analytics.emitRecommendationAction)
local MomentsFeedType = require(Moments.Enums.MomentsFeedType)
local useMomentsSession = require(Moments.Stores.GetMomentsStore.MomentsSessionContext).useMomentsSession
local GetMomentsPreferencesStore = require(Moments.Stores.GetMomentsPreferencesStore)
local sessionUtil = require(Moments.Analytics.sessionUtil)
local GetToastStore = require(Moments.Stores.GetToastStore)
local listenForTeleportFailure = require(script.Parent.listenForTeleportFailure)
local FFlagMomentsPlayEvent = require(Moments.Flags.FFlagMomentsPlayEvent)
local FFlagMomentsRecommendationFeedType = require(Moments.Flags.FFlagMomentsRecommendationFeedType)
local FFlagMomentsShowIarcRating = require(Moments.Flags.FFlagMomentsShowIarcRating)
local FFlagGameJoinRatingContextParams = require(parent.SharedFlags).FFlagGameJoinRatingContextParams

local v = { joining = Constants2.LocalizationKeys.joining }

local function getFeedType(recommendationSource: string?) -- 1 equivalent call inferred from this helper
	if recommendationSource == Analytics.RecommendationSource.Following then
		return MomentsFeedType.Following
	elseif recommendationSource == Analytics.RecommendationSource.Trending then
		return MomentsFeedType.Trending
	end
	return nil
end

local function useJoinExperience()
	local localization = useLocalization(v)
	local momentsSession = useMomentsSession()

	local ref = React.useRef(nil)

	React.useEffect(function()
		return function()
			if ref.current ~= nil then
				ref.current()
				ref.current = nil
			end
		end
	end, {})

	return React.useCallback(function(data, p: number?, viewId: string?)
		local momentsPreferencesStore = GetMomentsPreferencesStore(false)

		if ref.current ~= nil then
			ref.current()
			ref.current = nil
		end

		momentsPreferencesStore.setTeleporting(true)

		local destinationPlaceId = p or data.placeId
		local momentsSessionId = momentsSession.getMomentsSessionId(false)
		local feedItemId = data.feedItemId or ""
		local tracingId = data.tracingId or ""

		if data.feedItemId ~= nil and data.feedItemId ~= "" then
			fireAnalyticsEvent(EventNames.FeedExperienceJoinAttempted, {
				feedItemId = data.feedItemId,
				feedSessionId = tracingId,
				placeId = tostring(data.placeId),
				universeId = tostring(data.universeId),
				destinationPlaceId = tostring(destinationPlaceId),
			})
		else
			local text = data.feedItemId == nil and "nil" or "empty"
			Analytics.reportMomentSkip("feed_action", text, { action = "join" })
		end

		local v
		if
			not FFlagMomentsRecommendationFeedType
			and data.recommendationSource == Analytics.RecommendationSource.Following
		then
			v = HttpService:GenerateGUID(false)
		else
			v = emitRecommendationAction({
				itemId = feedItemId,
				tracingId = tracingId,
				momentsSessionId = momentsSessionId,
				actionType = Constants.RecommendationActionType.Play,
				destinationPlaceId = destinationPlaceId,
				contentType = data.contentType,
				feedType = if FFlagMomentsRecommendationFeedType then getFeedType(data.recommendationSource) else nil, -- inferred equivalent call
			})
		end

		GetToastStore(false).triggerToast({
			title = localization.joining,
			text = "",
		})

		if v then
			sessionUtil.setPlayIntent(v)
		end

		if FFlagMomentsPlayEvent and v ~= nil and data.feedItemId ~= nil and data.feedItemId ~= "" then
			local makeMomentsPlayFields = require(Moments.Analytics.makeMomentsPlayFields)
			fireAnalyticsEvent(
				EventNames.MomentsPlayEvent,
				makeMomentsPlayFields({
					feedItemId = data.feedItemId,
					momentsPlayIntentId = v,
					viewId = viewId,
					clientEventTimestampMs = DateTime.now().UnixTimestampMillis,
				})
			)
		end

		ref.current = listenForTeleportFailure(function()
			ref.current = nil
			momentsPreferencesStore.setTeleporting(false)
		end)

		LaunchGame(
			tostring(destinationPlaceId),
			Constants2.JoinReferralPage,
			{
				moments_play_intent_id = v,
				universeId = if FFlagMomentsShowIarcRating and FFlagGameJoinRatingContextParams and data.universeId > 0
					then data.universeId
					else nil,
			},
			nil,
			Constants2.JoinLaunchSource
		)
	end, { localization.joining, momentsSession })
end

return useJoinExperience