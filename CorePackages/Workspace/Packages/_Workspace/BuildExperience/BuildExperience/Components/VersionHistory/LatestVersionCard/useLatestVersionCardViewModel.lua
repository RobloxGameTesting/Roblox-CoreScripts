local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local DataHydration = require(parent.DataHydration)
local Localization = require(parent.Localization)
local Navigation = require(parent.Navigation)
local PlaceVersionHistory = require(parent.DataHydration.PlaceVersionHistory)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local launchPlaytestWithLoadingState = require(parent.BuildExperiencePlaytestLaunch.launchPlaytestWithLoadingState)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local GetPlaytestLoadingStore = require(parent.BuildExperiencePlaytestLaunch.GetPlaytestLoadingStore)
local VersionHistoryUtils = require(script.Parent.Parent.VersionHistoryUtils)
local LatestVersionCardView = require(script.Parent.LatestVersionCardView)
local useGamePermissions = require(BuildExperience.useGamePermissions)
local FFlagBuildCheckGamePermissions = require(BuildExperience.Flags.FFlagBuildCheckGamePermissions)
local FFlagBuildExperienceClickEventIds = require(BuildExperience.Flags.FFlagBuildExperienceClickEventIds)
local FFlagBuildPublishSheetReturnOnBack = require(BuildExperience.Flags.FFlagBuildPublishSheetReturnOnBack)

local DataStatus = DataHydration.DataStatus
local useLocalization = Localization.Hooks.useLocalization
local useNavigation = Navigation.useNavigation

local function useLatestVersionCardViewModel(data)
	local placeVersionHistoryStore = PlaceVersionHistory.getPlaceVersionHistoryStore()
	local liveVersion = React.useMemo(function()
		return placeVersionHistoryStore.getLiveVersion(data.placeId)
	end, { data.placeId, placeVersionHistoryStore })
	local signalState = SignalsReact.useSignalState(liveVersion.data)
	local signalState2 = SignalsReact.useSignalState(liveVersion.status)

	React.useEffect(function()
		placeVersionHistoryStore.fetchLiveVersion(data.placeId)
	end, { data.placeId, placeVersionHistoryStore })

	local callback = React.useCallback(function(p)
		return GetPlaytestLoadingStore(p).getIsPlaytestLoadingForPlaceId(data.placeId)(p)
	end, { data.placeId })
	local isPlaytestDisabled = SignalsReact.useSignalState(callback)

	local localization = useLocalization({
		playtest = LocalizationStrings.BUILD_MENU_PLAYTEST,
		publish = LocalizationStrings.BUILD_MENU_PUBLISH,
	})
	local navigation = useNavigation()

	local onPlaytestActivated = React.useCallback(function()
		sendBuildExperienceEvent("PLAYTEST_CLICK", {
			universeId = data.universeId,
			placeId = data.placeId,
			conversationId = if FFlagBuildExperienceClickEventIds then data.sessionId else nil,
		}, { context = "LatestVersionCard" })
		launchPlaytestWithLoadingState(data.placeId, "LatestVersionCard", true)
	end, { data.placeId, data.universeId, data.sessionId })

	local onPublishActivated = React.useCallback(
		function()
			if FFlagBuildPublishSheetReturnOnBack and data.onOpenPublish ~= nil then
				sendBuildExperienceEvent("PUBLISH_CLICK", {
					universeId = data.universeId,
					placeId = data.placeId,
					conversationId = if FFlagBuildExperienceClickEventIds then data.sessionId else nil,
				}, { context = "LatestVersionCard" })
				data.onOpenPublish()
			else
				if navigation == nil then
					return
				end
				sendBuildExperienceEvent("PUBLISH_CLICK", {
					universeId = data.universeId,
					placeId = data.placeId,
					conversationId = if FFlagBuildExperienceClickEventIds then data.sessionId else nil,
				}, { context = "LatestVersionCard" })
				if data.onClose then
					data.onClose()
				end
				navigation.navigate("BuildPublish", {
					target = navigation.getParam("target") or {
						universeId = data.universeId,
						placeId = data.placeId,
					},
				})
			end
		end,
		{
			data.placeId,
			data.universeId,
			data.sessionId,
			data.onClose,
			navigation,
			if FFlagBuildPublishSheetReturnOnBack then data.onOpenPublish else nil,
		}
	)

	local entry = data.entry
	if entry == nil then
		return nil
	end

	local placeVersion = if signalState then signalState.placeVersion else nil
	local versionNumber = if placeVersion then VersionHistoryUtils.getVersionNumber(placeVersion) else nil

	local isNotReady = signalState2 == DataStatus.NotReady
	local v = not FFlagBuildCheckGamePermissions or data.permissions.canEdit
	local v2 = not FFlagBuildCheckGamePermissions or data.permissions.canPublish

	return {
		versionLabel = entry.versionLabel,
		title = entry.title,
		description = entry.description,
		playtestText = localization.playtest,
		publishText = localization.publish,
		isPlaytestDisabled = isPlaytestDisabled or not v,
		isPublishDisabled = isNotReady or versionNumber == entry.versionNumber or not v2,
		onPlaytestActivated = onPlaytestActivated,
		onPublishActivated = onPublishActivated,
		layoutOrder = data.layoutOrder,
		testId = data.testId,
	}
end

return useLatestVersionCardViewModel