local FriendRequests = script:FindFirstAncestor("FriendRequests")
local parent = FriendRequests.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local Foundation = require(parent.Foundation)
local UserList = require(parent.UserList)
local FFlagUserRowCtaAnalytics = require(parent.SharedFlags).FFlagUserRowCtaAnalytics
local DataHydration = require(parent.DataHydration)
local FriendsRequests = require(parent.DataHydration.FriendsRequests)

local removeAcceptedFriendRequest = require(script.Parent.removeAcceptedFriendRequest)
local useFriendRequestContextInfoSource = require(script.Parent.useFriendRequestContextInfoSource)

local ButtonVariant = Foundation.Enums.ButtonVariant
local ButtonTypes = UserList.Enums.ButtonTypes
local ClientCtaActions = UserList.Enums.ClientCtaActions
local RowLayoutMode = UserList.Enums.RowLayoutMode
local RowSize = UserList.Enums.RowSize

local v = { skipFetch = true }

local computed = Signals.createComputed(function()
	return nil
end)

local function NOOP() end

local function useFriendshipStatus(id: string)
	local friendshipStatus = React.useMemo(function()
		return DataHydration.Friends.FriendsStore.get().GetFriendshipStatus(id, v)
	end, { id })
	return SignalsReact.useSignalState(if friendshipStatus then friendshipStatus.data else computed)
end

local function usePresence(id: string, hidePresence: boolean)
	local presence = React.useMemo(function()
		return if hidePresence then nil else DataHydration.Presence.PresenceStore.get().GetPresenceByUserId(id)
	end, { id, hidePresence })

	local signalState = SignalsReact.useSignalState(if presence then presence.data else computed)
	return if signalState then signalState.userPresenceType else nil
end

local function useAcceptedCtaAction(acceptedCta) -- 1 equivalent call inferred from this helper
	return React.useMemo(function()
		if acceptedCta == nil then
			return nil
		end
		return {
			type = acceptedCta.type,
			variant = ButtonVariant.Standard,
			onActivated = acceptedCta.onActivated or NOOP,
			isDisabled = if acceptedCta.onActivated == nil then true else nil,
			minWidth = UserList.DefaultPrimaryCtaMinWidth,
			maxWidth = UserList.DefaultPrimaryCtaMaxWidth,
		}
	end, { acceptedCta })
end

local function FriendRequestRow(props)
	local request = props.request
	local id = request.id

	local friendshipStatus = useFriendshipStatus(id)
	local presence = usePresence(id, props.hidePresence == true)
	local acceptedCtaAction = useAcceptedCtaAction(props.acceptedCta) -- inferred equivalent call
	local contextualInfoSource = useFriendRequestContextInfoSource(request, friendshipStatus)

	local onClientActionSuccess = React.useCallback(function(p)
		if p == ClientCtaActions.AcceptFriendRequest then
			removeAcceptedFriendRequest(id)
		elseif p == ClientCtaActions.DeclineFriendRequest then
			FriendsRequests.FriendsRequestsStore.get().removeFriendRequestByUserId(id)
		end
	end, { id })

	local flag = friendshipStatus == nil or friendshipStatus == Enum.FriendStatus.FriendRequestReceived
	local isFriend = friendshipStatus == Enum.FriendStatus.Friend
	if not (flag or isFriend and acceptedCtaAction) then
		return nil
	end

	return React.createElement(UserList.UserRow, {
		entityId = id,
		analytics = if FFlagUserRowCtaAnalytics then props.analytics else nil,
		layoutMode = RowLayoutMode.Wide,
		rowSize = props.rowSize,
		layoutOrder = props.layoutOrder,
		onActivated = props.onActivated,
		primaryClientAction = if flag then ClientCtaActions.AcceptFriendRequest else nil,
		secondaryClientAction = if flag and not props.hideDeclineCta then ClientCtaActions.DeclineFriendRequest else nil,

		primaryCta = if flag then nil else acceptedCtaAction,
		onClientActionSuccess = onClientActionSuccess,
		contextualInfoSource = contextualInfoSource,
		showToast = props.showToast,
		presence = presence,
		shouldShowNewIndicator = props.shouldShowNewIndicator == true and request.isUnseen == true,
	})
end

return React.memo(FriendRequestRow)