local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local HttpService = game:GetService("HttpService")
local LocalizationService = game:GetService("LocalizationService")

local Localization = require(parent.Localization)
local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)
local Promise = require(parent.Promise)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local UserProfile = require(parent.DataHydration.UserProfile)

local makeEngagementToastEventFields = require(Moments.Analytics.makeEngagementToastEventFields)
local GetNextToastCoordinator = require(Moments.Engagement.GetNextToastCoordinator)
local GetToastStore = require(Moments.Stores.GetToastStore)
local fetchMomentsByIds = require(Moments.Stores.GetMomentsStore.fetchMomentsByIds)
local openEngagementToastTarget = require(Moments.Engagement.openEngagementToastTarget)
local selectEngagementToastCopy = require(Moments.Engagement.selectEngagementToastCopy)
local shouldShowMomentInFeed = require(Moments.Stores.GetMomentsStore.shouldShowMomentInFeed)

local ShareLinkTargetIdType = MomentsTypes.Enums.ShareLinkTargetIdType

local EventNames = MomentsCommon.Analytics.EventNames
local abbreviateCount = Localization.abbreviateCount
local useSignalState = SignalsReact.useSignalState

local FFlagMomentsEngagementDigestToast = require(Moments.Flags.FFlagMomentsEngagementDigestToast)
local FFlagMomentsEngagementToastAnalytics = require(Moments.Flags.FFlagMomentsEngagementToastAnalytics)
local FIntMomentsEngagementToastDisplaySeconds = require(Moments.Flags.FIntMomentsEngagementToastDisplaySeconds)

local list = { "comments", "reactionMilestone", "likes" }
if FFlagMomentsEngagementDigestToast then
	table.insert(list, "rollup")
end

local signal = Signals.createSignal(nil)

local thumbnailsByFeedItemId = {}

local currentValue

local function formatCount(p: number)
	return abbreviateCount(p, LocalizationService.RobloxLocaleId)
end

local function formatOrEmpty(localizationRoact, key: string?, p) -- 4 equivalent calls inferred from this helper
	if localizationRoact == nil or key == nil then
		return ""
	end
	local success, result = pcall(localizationRoact.Format, localizationRoact, key, p)
	return if success and type(result) == "string" then result else ""
end

local function defaultSchedule(duration: number, callback)
	local thread = task.delay(duration, callback)
	return function()
		pcall(task.cancel, thread)
	end
end

local function useWaitTimedOut(toast, schedule): boolean
	local state, setState = React.useState(nil)
	React.useEffect(function()
		if toast == nil then
			return nil
		end
		return schedule(2, function()
			setState(toast)
		end)
	end, { toast, schedule })
	return toast ~= nil and state == toast
end

local function useActorName(toast)
	local actorUserId = if toast ~= nil and toast.kind == "comments" then toast.actorUserIds[1] else nil
	local result = React.useMemo(function()
		if actorUserId == nil then
			return signal
		end
		return UserProfile.getAndFetchUserNamesByUserIds({ tostring(actorUserId) })
	end, { actorUserId })
	local signalState = useSignalState(result)

	if actorUserId == nil then
		return nil, true
	end
	local name = if signalState ~= nil then signalState.namesByUserId[tostring(actorUserId)] else nil
	local combinedName = if name ~= nil then name.combinedName else nil
	return combinedName, combinedName ~= nil or signalState ~= nil and signalState.status ~= "NotReady"
end

local function useMomentThumbnail(toast)
	local feedItemId = if toast ~= nil then toast.feedItemId else nil
	local state, setState = React.useState(nil)
	React.useEffect(function()
		if feedItemId == nil then
			return nil
		end
		local thumbnail = thumbnailsByFeedItemId[feedItemId]
		if thumbnail ~= nil then
			setState({ feedItemId = feedItemId, thumbnail = thumbnail })
			return nil
		end
		local flag = true
		Promise.try(fetchMomentsByIds, { feedItemId }, ShareLinkTargetIdType.FeedItemId)
			:andThen(function(p): string?
				for _, moment in p.moments do
					if moment.momentId == feedItemId or moment.recommendationMetadata.feedItemId == feedItemId then
						if not shouldShowMomentInFeed(moment) then
							return nil
						end
						if moment.metadata.captureType == Enum.CaptureType.Screenshot and moment.assetId > 0 then
							local text = `rbxthumb://type=Asset&id={moment.assetId}&w=150&h=150`

							local assetAccessContext = moment.metadata.assetAccessContext
							if assetAccessContext ~= nil and assetAccessContext ~= "" then
								return `{text}&accessContext={HttpService:UrlEncode(assetAccessContext)}`
							end
							return text
						end

						local universeId = moment.metadata.universeId
						if universeId ~= nil and universeId > 0 then
							return `rbxthumb://type=GameIcon&id={universeId}&w=150&h=150`
						end
						return nil
					end
				end
				return nil
			end)
			:catch(function()
				return nil
			end)
			:andThen(function(thumbnail: string?)
				if thumbnail ~= nil then
					thumbnailsByFeedItemId[feedItemId] = thumbnail
				end
				if flag then
					setState({ feedItemId = feedItemId, thumbnail = thumbnail })
				end
			end)
		return function()
			flag = false
		end
	end, { feedItemId })

	if feedItemId == nil then
		return nil, true
	end
	if state ~= nil and state.feedItemId == feedItemId then
		return state.thumbnail, true
	end
	return nil, false
end

local function watchEntry(id: number, callback) -- 1 equivalent call inferred from this helper
	local toastStore = GetToastStore(false)
	local flag = false
	return Signals.createEffect(function(p)
		for _, toast in toastStore.getToasts(p) do
			if toast.id == id then
				return
			end
		end
		if not flag then
			flag = true
			callback()
		end
	end)
end

local function EngagementToastPresenter(p)
	local nextToastCoordinator = GetNextToastCoordinator(false)

	React.useEffect(function()
		return nextToastCoordinator.registerKinds(list)
	end, { nextToastCoordinator })

	local toast = useSignalState(nextToastCoordinator.getCurrentToast)
	local actorName, v = useActorName(toast)
	local thumbnail, v2 = useMomentThumbnail(toast)
	local waitTimedOut = useWaitTimedOut(toast, p.schedule or defaultSchedule)
	local v3 = waitTimedOut or v and v2
	local displaySeconds = p.displaySeconds or FIntMomentsEngagementToastDisplaySeconds

	local localizationRoact = React.useContext(Localization.LocalizationRoactContext)

	React.useEffect(function()
		if toast == nil or not v3 or currentValue ~= nil and currentValue.toast == toast then
			return
		end
		local engagementToastCopy = selectEngagementToastCopy(toast, actorName, formatCount)
		local title
		if engagementToastCopy ~= nil then
			title = formatOrEmpty(localizationRoact, engagementToastCopy.titleKey, engagementToastCopy.args) -- inferred equivalent call
		else
			title = ""
		end
		local text
		if engagementToastCopy ~= nil then
			text = formatOrEmpty(localizationRoact, engagementToastCopy.textKey, engagementToastCopy.args) -- inferred equivalent call
		else
			text = ""
		end
		if title == "" or text == "" then
			nextToastCoordinator.toastClosed()
			return
		end

		local toastStore = GetToastStore(false)

		local engagementToastEventFields = if FFlagMomentsEngagementToastAnalytics
			then makeEngagementToastEventFields(toast, nextToastCoordinator.getCurrentToastTrigger())
			else nil

		local kind
		local id
		id = toastStore.triggerToast({
			title = title,
			text = text,
			thumbnail = thumbnail,
			placement = "belowHeader",
			duration = if displaySeconds > 0 then displaySeconds else 7,

			actions = {
				{
					text = formatOrEmpty(localizationRoact, "CommonUI.Messages.Action.Dismiss"), -- inferred equivalent call
					onActivated = function()
						if FFlagMomentsEngagementToastAnalytics then
							kind = "button"
						end
						toastStore.dismissToast(id)
					end,
				},
				{
					text = formatOrEmpty(localizationRoact, "Feature.Moments.Action.View"), -- inferred equivalent call
					onActivated = function()
						if FFlagMomentsEngagementToastAnalytics then
							kind = "tap"
						end
						if FFlagMomentsEngagementToastAnalytics and engagementToastEventFields ~= nil then
							MomentsCommon.Analytics.fireAnalyticsEvent(
								EventNames.MomentEngagementToastTapped,
								engagementToastEventFields
							)
						end
						openEngagementToastTarget(toast)
						toastStore.dismissToast(id)
					end,
				},
			},
		})
		local v = { toast = toast, stopWatching = function() end }
		currentValue = v
		v.stopWatching = watchEntry(id, function() -- inferred equivalent call
			if currentValue == v then
				currentValue = nil
			end
			if FFlagMomentsEngagementToastAnalytics and engagementToastEventFields ~= nil and kind ~= "tap" then
				local clone = table.clone(engagementToastEventFields)
				clone.dismissMethod = kind == "button" and "button" or "noAction"
				MomentsCommon.Analytics.fireAnalyticsEvent(EventNames.MomentEngagementToastDismissed, clone)
			end
			nextToastCoordinator.toastClosed()
		end)

		if FFlagMomentsEngagementToastAnalytics and engagementToastEventFields ~= nil then
			MomentsCommon.Analytics.fireAnalyticsEvent(
				EventNames.MomentEngagementToastShown,
				engagementToastEventFields
			)
			MomentsCommon.Analytics.reportMomentsEngagementToastShown(toast.kind)
		end
	end, { nextToastCoordinator, localizationRoact, toast, v3, actorName, thumbnail, displaySeconds })

	return nil
end

return EngagementToastPresenter