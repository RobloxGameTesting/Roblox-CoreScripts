local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local GameGetGameInfoStore = require(parent.DataHydration.GameGetGameInfoStore)
local GameGetVotesStore = require(parent.DataHydration.GameGetVotesStore)
local Localization = require(parent.Localization)
local PlaceVersionHistory = require(parent.DataHydration.PlaceVersionHistory)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local Time = require(parent.Time)

local FFlagBuildExperienceClickEventIds = require(BuildExperience.Flags.FFlagBuildExperienceClickEventIds)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local launchExperience = require(parent.BuildExperiencePlaytestLaunch.launchExperience)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local VersionHistoryUtils = require(script.Parent.Parent.VersionHistoryUtils)
local LiveVersionCardView = require(script.Parent.LiveVersionCardView)

local DateHelper = Time.DateHelper
local useAbbreviatedNumberLocalization = Localization.Hooks.useAbbreviatedNumberLocalization
local useLocalization = Localization.Hooks.useLocalization

local function useLiveVersionCardViewModel(data)
	local placeVersionHistoryStore = PlaceVersionHistory.getPlaceVersionHistoryStore()
	local liveVersion = React.useMemo(function()
		return placeVersionHistoryStore.getLiveVersion(data.placeId)
	end, { data.placeId, placeVersionHistoryStore })
	local signalState = SignalsReact.useSignalState(liveVersion.data)

	React.useEffect(function()
		placeVersionHistoryStore.fetchLiveVersion(data.placeId)
	end, { data.placeId, placeVersionHistoryStore })

	local universeId = if data.universeId == nil or data.universeId == 0 then nil else tostring(data.universeId)
	local function getGameInfo(p)
		local gameGetGameInfoStore = GameGetGameInfoStore(p)
		return if universeId ~= nil then gameGetGameInfoStore.getAndFetchGameInfo(universeId).data(p) else nil
	end
	local signalState2 = SignalsReact.useSignalState(getGameInfo)
	local function getIsGameInfoLoading(p): boolean
		local gameGetGameInfoStore = GameGetGameInfoStore(p)
		return universeId ~= nil and gameGetGameInfoStore.getAndFetchGameInfo(universeId).status(p) == "NotReady"
	end
	local isTotalVisitsLoading = SignalsReact.useSignalState(getIsGameInfoLoading)

	local function getVotes(p)
		local gameGetVotesStore = GameGetVotesStore(p)
		return if universeId ~= nil then gameGetVotesStore.getAndFetchVote(universeId).data(p) else nil
	end
	local signalState3 = SignalsReact.useSignalState(getVotes)
	local function getAreVotesLoading(p): boolean
		local gameGetVotesStore = GameGetVotesStore(p)
		return universeId ~= nil and gameGetVotesStore.getAndFetchVote(universeId).status(p) == "NotReady"
	end
	local isTotalUpVotesLoading = SignalsReact.useSignalState(getAreVotesLoading)

	local placeVersion = if signalState then signalState.placeVersion else nil
	local versionNumber = if placeVersion then VersionHistoryUtils.getVersionNumber(placeVersion) else 0
	local createdDateParts, day, year = 1, 0, ""
	if placeVersion then
		createdDateParts, day, year = VersionHistoryUtils.getCreatedDateParts(placeVersion.createdTime)
	end

	local localization = useLocalization(DateHelper.MonthsLocalizationKeys)
	local localization2 = useLocalization({
		createdDate = {
			LocalizationStrings.LIVE_VERSION_CARD_CREATED_DATE,
			MONTH = localization[createdDateParts],
			DAY = day,
			YEAR = year,
		},
		fallbackDescription = LocalizationStrings.LIVE_VERSION_CARD_FALLBACK_DESCRIPTION,
		play = LocalizationStrings.LIVE_VERSION_CARD_PLAY,
		versionNumber = {
			if versionNumber < 10
				then LocalizationStrings.LIVE_VERSION_CARD_VERSION_PADDED
				else LocalizationStrings.LIVE_VERSION_CARD_VERSION_COMPACT,
			VERSION_NUMBER = versionNumber,
		},
		versionTitle = {
			LocalizationStrings.LIVE_VERSION_CARD_VERSION_TITLE,
			VERSION = versionNumber,
		},
	})
	local localization3 = useLocalization({
		versionLabel = {
			LocalizationStrings.VERSION_HISTORY_VERSION_LABEL,
			VERSION = localization2.versionNumber,
			CREATED_DATE = localization2.createdDate,
		},
	})

	local totalUpVotes = useAbbreviatedNumberLocalization(if signalState3 then signalState3.upVotes else nil)
	local totalVisits = useAbbreviatedNumberLocalization(if signalState2 then signalState2.totalVisits else nil)

	local onPlayActivated = React.useCallback(function()
		sendBuildExperienceEvent("PLAYTEST_CLICK", {
			universeId = data.universeId,
			placeId = data.placeId,
			conversationId = if FFlagBuildExperienceClickEventIds then data.sessionId else nil,
		}, { context = "LiveVersionCard" })
		launchExperience(data.placeId, "LiveVersionCard")
		if data.onPlayActivated then
			data.onPlayActivated()
		end
	end, { data.placeId, data.universeId, data.sessionId, data.onPlayActivated })

	if placeVersion == nil then
		return nil
	end

	return {
		versionLabel = localization3.versionLabel,
		title = if placeVersion.title ~= nil and placeVersion.title ~= ""
			then placeVersion.title
			else localization2.versionTitle,
		description = if placeVersion.description ~= nil and placeVersion.description ~= ""
			then placeVersion.description
			else localization2.fallbackDescription,
		totalUpVotes = totalUpVotes,
		totalVisits = totalVisits,
		isTotalUpVotesLoading = isTotalUpVotesLoading,
		isTotalVisitsLoading = isTotalVisitsLoading,
		playText = localization2.play,
		isPlayDisabled = data.isPlayDisabled,
		onPlayActivated = onPlayActivated,
		layoutOrder = data.layoutOrder,
		testId = data.testId,
	}
end

return useLiveVersionCardViewModel