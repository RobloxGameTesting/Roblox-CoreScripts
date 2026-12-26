local TrustedFriendCandidates = script:FindFirstAncestor("TrustedFriendCandidates")
local parent = TrustedFriendCandidates.Parent
local AppCommonLib = require(parent.AppCommonLib)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local DataHydration = require(parent.DataHydration)
local UserList = require(parent.UserList)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local EventNames = require(TrustedFriendCandidates.Analytics.EventNames)
local TrustedFriendCandidateRow = require(TrustedFriendCandidates.Components.TrustedFriendCandidateRow)
local readCandidateProfileInsight = require(TrustedFriendCandidates.Components.TrustedFriendCandidateRow.readCandidateProfileInsight)
local fireAnalyticsEvent = require(TrustedFriendCandidates.Analytics.fireAnalyticsEvent)
local useFireRowSeenEvent = require(TrustedFriendCandidates.Analytics.useFireRowSeenEvent)
local TrustedFriendCandidatesSectionView = require(script.Parent.TrustedFriendCandidatesSectionView)

local TrustedConnectionsStore = DataHydration.TrustedConnections.TrustedConnectionsStore

local FFlagFriendsLandingRefreshKeepsFilter = require(parent.SharedFlags).FFlagFriendsLandingRefreshKeepsFilter

local User = UserList.Enums.EntityType.User

local function useTrustedFriendCandidatesSectionViewModel(data)
	local trustedFriendCandidates = React.useMemo(function()
		return TrustedConnectionsStore.get().getTrustedFriendCandidates({ forceFetch = true })
	end, {})
	local signalState = SignalsReact.useSignalState(trustedFriendCandidates.data)

	local localization = useLocalization({ title = "Feature.Friends.Title.AddMoreTrustedFriends" })

	local entities = React.useMemo(function()
		local result = {}
		if signalState then
			for _, candidate in signalState.candidates do
				table.insert(result, { id = candidate.id, type = User })
			end
		end
		return result
	end, { signalState })

	local hasMore = if signalState then signalState.hasMore else false

	local ref = React.useRef(nil)

	local ref2 = React.useRef(AppCommonLib.Signal.new())
	local onLayoutChanged = React.useCallback(function()
		ref2.current:fire()
	end, {})

	local now = React.useMemo(function()
		return os.clock()
	end, { entities })

	local fireRowSeenEvent = useFireRowSeenEvent()
	local onRowAnalyticsInfo = fireRowSeenEvent.onRowAnalyticsInfo
	local sendImpressions = fireRowSeenEvent.sendImpressions

	local ref3 = React.useRef(false)
	local sendImpressions2 = React.useCallback(function(p)
		if not ref3.current then
			ref3.current = true
			fireAnalyticsEvent(EventNames.SectionSeen)
		end
		sendImpressions(p)
	end, { sendImpressions })

	local refreshSignal = data.refreshSignal
	React.useEffect(function()
		if not refreshSignal then
			return
		end
		local connection = refreshSignal:connect(if FFlagFriendsLandingRefreshKeepsFilter then function()
			TrustedConnectionsStore.get().refetchTrustedFriendCandidates()

			for _, entity in entities do
				readCandidateProfileInsight(entity.id)
			end
		end else TrustedConnectionsStore.get().refetchTrustedFriendCandidates)
		return function()
			connection:disconnect()
		end
	end, { refreshSignal, if FFlagFriendsLandingRefreshKeepsFilter then entities else nil })

	local onAddPress = data.onAddPress
	local onAcceptPress = data.onAcceptPress
	local renderRow = React.useCallback(function(createRow, entity, absolutePosition: number)
		return React.createElement(TrustedFriendCandidateRow, {
			createRow = createRow,
			entity = entity,
			absolutePosition = absolutePosition,
			impressionsTag = "TRUSTED_FRIEND_CANDIDATES_ROW_IMPRESSIONS",
			onAnalyticsInfo = onRowAnalyticsInfo,
			onAddPress = onAddPress,
			onAcceptPress = onAcceptPress,
		})
	end, { onAddPress, onAcceptPress, onRowAnalyticsInfo })

	return {
		isVisible = #entities > 0,
		title = localization.title,
		entities = entities,
		hasMore = hasMore,
		onLoadMore = TrustedConnectionsStore.get().loadMoreTrustedFriendCandidates,
		renderRow = renderRow,
		onRowSelected = data.onRowSelected,
		layoutOrder = data.layoutOrder,
		containerRef = ref,
		onLayoutChanged = onLayoutChanged,
		impressions = {
			pageContext = data.pageContext,
			dataUpdatedTimestamp = now,
			impressionsTag = "TRUSTED_FRIEND_CANDIDATES_ROW_IMPRESSIONS",
			sendImpressions = sendImpressions2,
			scrollViewPositionChangedSignal = ref2.current,
		},
	}
end

return useTrustedFriendCandidatesSectionViewModel