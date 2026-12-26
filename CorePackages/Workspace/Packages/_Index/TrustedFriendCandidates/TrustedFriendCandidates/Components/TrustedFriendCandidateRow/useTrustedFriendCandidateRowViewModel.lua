local TrustedFriendCandidates = script:FindFirstAncestor("TrustedFriendCandidates")
local parent = TrustedFriendCandidates.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local DataHydration = require(parent.DataHydration)
local ProfileInsightsStore = require(parent.DataHydration.ProfileInsights).ProfileInsightsStore
local UserList = require(parent.UserList)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useGetPresenceByUserId = require(parent.FriendsCommon).Hooks.useGetPresenceByUserId
local contextualInfoTypes = require(parent.SocialCommon).Enums.ContextualInfoTypes

local EventNames = require(TrustedFriendCandidates.Analytics.EventNames)
local fireAnalyticsEvent = require(TrustedFriendCandidates.Analytics.fireAnalyticsEvent)
local useFireRowSeenEvent = require(TrustedFriendCandidates.Analytics.useFireRowSeenEvent)
local getCandidateContextText = require(script.Parent.getCandidateContextText)
local readCandidateProfileInsight = require(script.Parent.readCandidateProfileInsight)

local FFlagFriendsLandingRefreshKeepsFilter = require(parent.SharedFlags).FFlagFriendsLandingRefreshKeepsFilter

local DataStatus = DataHydration.DataStatus
local TrustedConnectionStatus = DataHydration.TrustedConnections.TrustedConnectionsEnums.TrustedConnectionStatus
local TrustedConnectionsStore = DataHydration.TrustedConnections.TrustedConnectionsStore
local ButtonTypes = UserList.Enums.ButtonTypes

local v = { contextualInfo = true }

local function noop() end

local function useTrustedFriendCandidateRowViewModel(data)
	local id = data.entity.id
	local onAddPress = data.onAddPress
	local onAcceptPress = data.onAcceptPress

	local result = React.useMemo(function()
		if FFlagFriendsLandingRefreshKeepsFilter then
			return readCandidateProfileInsight(id)
		end
		return ProfileInsightsStore.get().GetProfileInsight(id, {
			rankingStrategy = "tf_candidates",
		})
	end, { id })
	local signalState = SignalsReact.useSignalState(result.data)
	local signalState2 = SignalsReact.useSignalState(result.status)

	local status = TrustedConnectionsStore.get().getStatus(id)
	local candidateState = SignalsReact.useSignalState(status.data)
	local signalState3 = SignalsReact.useSignalState(status.status)

	local getPresenceByUserId = useGetPresenceByUserId(id)

	local numConnections = if signalState and signalState.mutualFriends then #signalState.mutualFriends else 0
	local localization = useLocalization({
		singularMutualConnection = "Feature.Friends.Label.MutualFriendTitle",
		mutualConnections = { "Feature.Friends.Label.MutualFriendsTitle", numConnections = numConnections },
		fromQrCode = "Feature.Friends.Description.FromQrCode",
		fromContacts = "Feature.Friends.Description.FromContacts",
		fromSearch = "Feature.PlayerSearchResults.Label.FromSearch",
	})

	local singularMutualConnection = localization.singularMutualConnection
	local mutualConnections = localization.mutualConnections
	local fromQrCode = localization.fromQrCode
	local fromContacts = localization.fromContacts
	local fromSearch = localization.fromSearch
	local text, contextType = React.useMemo(function()
		return getCandidateContextText(signalState, {
			singularMutualConnection = singularMutualConnection,
			mutualConnections = mutualConnections,
			fromQrCode = fromQrCode,
			fromContacts = fromContacts,
			fromSearch = fromSearch,
		})
	end, { signalState, singularMutualConnection, mutualConnections, fromQrCode, fromContacts, fromSearch })
	local contextualInfo = React.useMemo(function()
		return if text then { text = text } else nil
	end, { text })

	local absolutePosition = data.absolutePosition
	local result2 = React.useMemo(function()
		return {
			targetUserId = id,
			absolutePosition = absolutePosition,
			contextType = contextType,
			friendRequestOriginSource = if contextType == contextualInfoTypes.FriendRequestOrigin and signalState
				then signalState.friendRequestOriginSource
				else nil,

			candidateState = candidateState,
		}
	end, { id, absolutePosition, signalState, contextType, candidateState })

	local flag = signalState2 ~= DataStatus.NotReady and signalState3 ~= DataStatus.NotReady
	local onAnalyticsInfo = data.onAnalyticsInfo
	React.useEffect(function()
		onAnalyticsInfo(result2, flag)
	end, { onAnalyticsInfo, result2, flag })

	local primaryCta = React.useMemo(function()
		if candidateState == TrustedConnectionStatus.RequestReceived then
			return {
				type = ButtonTypes.Accept,
				onActivated = function()
					fireAnalyticsEvent(EventNames.AcceptClicked, result2)
					onAcceptPress(id)
				end,
			}
		elseif candidateState == TrustedConnectionStatus.RequestSent then
			return {
				type = ButtonTypes.Pending,
				isDisabled = true,
				onActivated = noop,
			}
		elseif candidateState == nil then
			return {
				type = ButtonTypes.Add,
				isDisabled = true,
				isLoading = true,
				onActivated = noop,
			}
		end
		return {
			type = ButtonTypes.Add,
			onActivated = function()
				fireAnalyticsEvent(EventNames.AddClicked, result2)
				onAddPress(id, function()
					TrustedConnectionsStore.get().refetchStatus(id)
				end)
			end,
		}
	end, { id, candidateState, onAddPress, onAcceptPress, result2 })

	return {
		primaryCta = primaryCta,
		contextualInfo = contextualInfo,
		loadingState = if signalState2 == DataStatus.NotReady then v else nil,
		presence = if getPresenceByUserId then getPresenceByUserId.userPresenceType else nil,
	}
end

return useTrustedFriendCandidateRowViewModel