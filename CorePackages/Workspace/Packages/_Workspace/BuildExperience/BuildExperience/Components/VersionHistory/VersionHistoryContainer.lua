local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local DataHydration = require(parent.DataHydration)
local Localization = require(parent.Localization)
local PlaceVersionHistory = require(parent.DataHydration.PlaceVersionHistory)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local Time = require(parent.Time)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local GetAgentRollbackRequestStore = require(BuildExperience.Stores.GetAgentRollbackRequestStore)
local GetPlaytestLoadingStore = require(parent.BuildExperiencePlaytestLaunch.GetPlaytestLoadingStore)
local AgentRollbackSnackbar = require(script.Parent.AgentRollbackSnackbar)
local useLatestVersionCardViewModel = require(script.Parent.LatestVersionCard.useLatestVersionCardViewModel)
local useLiveVersionCardViewModel = require(script.Parent.LiveVersionCard.useLiveVersionCardViewModel)
local useNextHistoryPage = require(script.Parent.useNextHistoryPage)
local VersionHistoryBottomSheet = require(script.Parent.VersionHistoryBottomSheet)
local VersionHistoryUtils = require(script.Parent.VersionHistoryUtils)
local useScrollToTopAfterRestore = require(script.Parent.useScrollToTopAfterRestore)
local useGamePermissions = require(BuildExperience.useGamePermissions)
local FFlagBuildCheckGamePermissions = require(BuildExperience.Flags.FFlagBuildCheckGamePermissions)
local FFlagBuildPublishSheetReturnOnBack = require(BuildExperience.Flags.FFlagBuildPublishSheetReturnOnBack)

local DataStatus = DataHydration.DataStatus
local DateHelper = Time.DateHelper
local useLocalization = Localization.Hooks.useLocalization

local function formatLocalizedCreatedDate(createdTime: string?, months, object)
	local createdDateParts, day, year = VersionHistoryUtils.getCreatedDateParts(createdTime)
	assert(months[createdDateParts] ~= nil, `No localized month found for month {createdDateParts}`)

	return object:Format(LocalizationStrings.VERSION_HISTORY_CREATED_DATE, {
		MONTH = months[createdDateParts],
		DAY = day,
		YEAR = year,
	})
end

local function formatLocalizedBadge(placeVersion, badgeKind: string?, object)
	if badgeKind == "published" then
		return object:Format(LocalizationStrings.VERSION_HISTORY_PUBLISHED)
	elseif badgeKind == "previouslyPublished" then
		return object:Format(LocalizationStrings.VERSION_HISTORY_PREVIOUSLY_PUBLISHED)
	elseif badgeKind == "restored" and placeVersion.parentAssetVersionId ~= nil then
		return object:Format(LocalizationStrings.VERSION_HISTORY_RESTORED_BADGE, {
			VERSION = VersionHistoryUtils.formatVersionNumber(placeVersion.parentAssetVersionId, object),
		})
	end
	if badgeKind == "autosaved" then
		return object:Format(LocalizationStrings.VERSION_HISTORY_AUTOSAVED)
	end
	return nil
end

local function mapLocalizedVersionToEntry(placeVersion, localization, fallbackDescription: string, localizationRoact)
	local versionNumber = VersionHistoryUtils.getVersionNumber(placeVersion)
	local title
	if placeVersion.title ~= nil and placeVersion.title ~= "" then
		title = placeVersion.title
	else
		title = localizationRoact:Format(LocalizationStrings.VERSION_HISTORY_VERSION_TITLE, {
			VERSION = versionNumber,
		})
	end
	local description
	if placeVersion.description ~= nil and placeVersion.description ~= "" then
		description = placeVersion.description
	else
		description = fallbackDescription
	end

	local formatted = formatLocalizedCreatedDate(placeVersion.createdTime, localization, localizationRoact)
	local badgeKind = VersionHistoryUtils.getBadgeKind(placeVersion)

	return {
		id = tostring(versionNumber),
		versionNumber = versionNumber,
		versionLabel = localizationRoact:Format(LocalizationStrings.VERSION_HISTORY_VERSION_LABEL, {
			VERSION = VersionHistoryUtils.formatVersionNumber(versionNumber, localizationRoact),
			CREATED_DATE = formatted,
		}),
		title = title,
		description = description,
		noteTitle = placeVersion.title,
		noteDescription = placeVersion.description,
		badgeText = formatLocalizedBadge(placeVersion, badgeKind, localizationRoact),
		isAutosaved = badgeKind == "autosaved",
		createdTime = placeVersion.createdTime,
	}
end

local function mapLocalizedHistoryToEntries(signalState, localization, fallbackDescription: string, localizationRoact)
	if signalState == nil or signalState.placeVersions == nil then
		return {}
	end

	local mappedLocalizedVersions = {}
	for _, placeVersion in signalState.placeVersions do
		table.insert(
			mappedLocalizedVersions,
			mapLocalizedVersionToEntry(placeVersion, localization, fallbackDescription, localizationRoact)
		)
	end

	return mappedLocalizedVersions
end

local function getStatusText(signalState: string, entries) -- 1 equivalent call inferred from this helper
	if signalState == DataStatus.NotReady then
		return LocalizationStrings.VERSION_HISTORY_LOADING
	elseif signalState == DataStatus.Failed then
		return LocalizationStrings.VERSION_HISTORY_LOAD_FAILED
	elseif #entries == 0 then
		return LocalizationStrings.VERSION_HISTORY_EMPTY
	end

	return nil
end

local function localizeStatusText(statusText: string?, loading: string, loadFailed: string, empty: string): string? -- 1 equivalent call inferred from this helper
	if statusText == LocalizationStrings.VERSION_HISTORY_LOADING then
		return loading
	elseif statusText == LocalizationStrings.VERSION_HISTORY_LOAD_FAILED then
		return loadFailed
	elseif statusText == LocalizationStrings.VERSION_HISTORY_EMPTY then
		return empty
	end
	return statusText
end

local function useAgentRollbackRestore(props, restoreFailed: string, signalState: boolean)
	local errorText, setErrorText = React.useState(nil)
	local ref = React.useRef(false)
	local agentRollbackRequestStore = GetAgentRollbackRequestStore(false)
	local isPending = agentRollbackRequestStore.getIsPendingForPlaceId(props.placeId)
	local isPending2 = SignalsReact.useSignalState(isPending)

	React.useEffect(function()
		ref.current = true
		return function()
			ref.current = false
		end
	end, {})

	local clearError = React.useCallback(function()
		setErrorText(nil)
	end, {})
	local onRestore = React.useCallback(
		function(data)
			if isPending(false) or signalState then
				return
			end

			setErrorText(nil)
			local response = agentRollbackRequestStore.request({
				universeId = props.universeId,
				placeId = props.placeId,
			}, {
				versionNumber = data.versionNumber,
				noteTitle = data.noteTitle,
				noteDescription = data.noteDescription,
			})
			response:catch(function()
				if ref.current then
					setErrorText(restoreFailed)
				end
			end)
			return response
		end,
		{
			signalState,
			isPending,
			agentRollbackRequestStore,
			props.universeId,
			props.placeId,
			restoreFailed,
		}
	)

	return {
		clearError = clearError,
		errorText = errorText,
		isPending = isPending2,
		onRestore = onRestore,
	}
end

local function VersionHistoryContainer(props)
	local localization = useLocalization(DateHelper.MonthsLocalizationKeys)
	local localization2 = useLocalization({
		empty = LocalizationStrings.VERSION_HISTORY_EMPTY,
		fallbackDescription = LocalizationStrings.VERSION_HISTORY_FALLBACK_DESCRIPTION,
		loadFailed = LocalizationStrings.VERSION_HISTORY_LOAD_FAILED,
		loading = LocalizationStrings.VERSION_HISTORY_LOADING,
		restoreFailed = LocalizationStrings.VERSION_HISTORY_RESTORE_FAILED,
	})
	local localizationRoact = React.useContext(Localization.LocalizationRoactContext)
	local restoreFailed = localization2.restoreFailed
	local fallbackDescription = localization2.fallbackDescription
	local store = React.useMemo(function()
		return props.store or PlaceVersionHistory.getPlaceVersionHistoryStore()
	end, { props.store })
	local history = React.useMemo(function()
		return store.fetchHistory(props.placeId)
	end, { store, props.placeId })
	local signalState = SignalsReact.useSignalState(history.data)
	local signalState2 = SignalsReact.useSignalState(history.status)
	local onEndReached = useNextHistoryPage(store, props.placeId, signalState)
	local scrollToTopAfterRestore = useScrollToTopAfterRestore()
	local callback = React.useCallback(function(p)
		return GetPlaytestLoadingStore(p).getAgentStatusForPlaceId(props.placeId)(p) == "Loading"
	end, { props.placeId })
	local signalState3 = SignalsReact.useSignalState(callback)
	local liveVersion = useLiveVersionCardViewModel({
		placeId = props.placeId,
		universeId = props.universeId,
		sessionId = props.sessionId,
		testId = if props.testId then `{props.testId}-live-version-card` else nil,
	})
	local agentRollbackRestore = useAgentRollbackRestore(props, restoreFailed, signalState3)

	local entries = React.useMemo(
		function()
			return mapLocalizedHistoryToEntries(
				signalState,
				localization,
				fallbackDescription,
				localizationRoact
			)
		end,
		{
			signalState,
			localization,
			fallbackDescription,
			localizationRoact,
			localization2[Localization.RobloxLocaleIdKey],
		}
	)

	local permissions
	if FFlagBuildCheckGamePermissions then
		permissions = useGamePermissions({ universeId = props.universeId })
	end

	local v = not FFlagBuildCheckGamePermissions or permissions.canEditOnBuild
	local latestVersion = useLatestVersionCardViewModel({
		entry = entries[1],
		placeId = props.placeId,
		universeId = props.universeId,
		sessionId = props.sessionId,
		onClose = props.onClose,
		onOpenPublish = if FFlagBuildPublishSheetReturnOnBack then props.onOpenPublish else nil,
		permissions = permissions,
		layoutOrder = 0,
		testId = if props.testId then `{props.testId}-latest-version-card` else nil,
	})

	local statusText = localizeStatusText( -- inferred equivalent call
		getStatusText(signalState2, entries), -- inferred equivalent call
		localization2.loading,
		localization2.loadFailed,
		localization2.empty
	)

	return React.createElement(React.Fragment, nil, {
		BottomSheet = React.createElement(VersionHistoryBottomSheet, {
			isOpen = props.isOpen,
			entries = entries,
			statusText = statusText,
			isRestoreDisabled = agentRollbackRestore.isPending or signalState3 or not v,
			onClose = props.onClose,
			onRestore = agentRollbackRestore.onRestore,
			onRestoreStarted = props.onAgentRollbackStarted,
			scrollingFrameRef = scrollToTopAfterRestore.scrollingFrameRef,
			onEndReached = onEndReached,
			testId = props.testId,
			liveVersion = liveVersion,
			latestVersion = latestVersion,
		}),
		RestoreErrorSnackbar = if agentRollbackRestore.errorText ~= nil
			then React.createElement(AgentRollbackSnackbar, {
				title = agentRollbackRestore.errorText,
				onClose = agentRollbackRestore.clearError,
			})
			else nil,
	})
end

return VersionHistoryContainer