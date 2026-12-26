local SocialContextToasts = script:FindFirstAncestor("SocialContextToasts")
local parent = SocialContextToasts.Parent
local FFlagUserProfilePlatformProfile = require(parent.SharedFlags).FFlagUserProfilePlatformProfile
local React = require(parent.React)
local Cryo = require(parent.Cryo)
local Promise = require(parent.Promise)
local UserLib = require(parent.UserLib)
local UsersGetPresence = UserLib.Requests.UsersGetPresence
local UserProfiles = require(parent.UserProfiles)
local getCombinedNameFromId = UserProfiles.Selectors.getCombinedNameFromId
local PostSendExperienceInvite = require(parent.GameInvite).PostSendExperienceInvite
local NotificationsCommon = require(parent.NotificationsCommon)
local JoinExperience = NotificationsCommon.JoinExperience
local SocialContextToastDiagKeys = require(SocialContextToasts.Enums.SocialContextToastDiagKeys)
local SetToastContent = require(SocialContextToasts.Actions.SetToastContent)
local SetConfirmationModal = require(SocialContextToasts.Actions.SetConfirmationModal)
local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local ToastTypes = require(SocialContextToasts.Enums.ToastTypes)
local SocialContextToastAnalyticsActionTypes = require(SocialContextToasts.Enums.SocialContextToastAnalyticsActionTypes)
local SocialContextToastEvents = require(SocialContextToasts.SocialContextToastEvents)

local useOneToOnePartyNudgeStartPartyRejected = require(parent.SquadsCore.Hooks).useOneToOnePartyNudgeStartPartyRejected

local DEPRECATED_FriendsGetFriendStatuses = require(parent.Http).Requests.DEPRECATED_FriendsGetFriendStatuses

local GetFFlagEnableReferredPlayerJoinRemoteEvent = require(parent.SharedFlags).GetFFlagEnableReferredPlayerJoinRemoteEvent

local GetFFlagEnableReferredPlayerJoinRemoteEventForAll = require(parent.SharedFlags).GetFFlagEnableReferredPlayerJoinRemoteEventForAll
local GetFIntMaxReferredPlayerJoinToasts = require(parent.SharedFlags).GetFIntMaxReferredPlayerJoinToasts
local FFlagEnablePartyNudgeAfterJoin = require(parent.SharedFlags).FFlagEnablePartyNudgeAfterJoin

local FFlagShowFriendJoinedYouToastForNonReferredJoins = require(parent.SharedFlags).FFlagShowFriendJoinedYouToastForNonReferredJoins

local duration = game:DefineFastInt("SocialContextToastDelay", 10)

local fn
if GetFFlagEnableReferredPlayerJoinRemoteEvent() then
	fn = function(): boolean
		if GetFFlagEnableReferredPlayerJoinRemoteEventForAll() then
			return true
		end

		return false
	end
end

local function getNames(apolloClient, userIds)
	local userIds2 = {}
	for i = 1, #userIds do
		userIds2[i] = tostring(userIds[i])
	end
	return Promise.new(function(resolve, _)
		apolloClient:query({
			query = if FFlagUserProfilePlatformProfile
				then UserProfiles.Queries.userProfilesBasicNamesByUserIds
				else UserProfiles.Queries.userProfilesAllNamesByUserIds,
			variables = { userIds = userIds2 },
		}):andThen(function(p)
			local list = {}
			for i = 1, #userIds do
				table.insert(list, {
					userId = userIds[i],
					name = getCombinedNameFromId(p.data, userIds[i]),
				})
			end
			resolve(list)
		end)
	end)
end

local function sortFriendsList(list, followUserId, flag) -- 1 equivalent call inferred from this helper
	if not flag then
		return list
	end

	list = Cryo.List.removeValue(list, followUserId)
	table.insert(list, 1, followUserId)
	return list
end

local function showYouJoinedFriendsToast(services, dispatch, followUserId, list, flag, universeId, placeId)
	if #list == 0 then
		return dispatch(SetToastContent(nil))
	end

	services.analytics.Diag:reportCounter(SocialContextToastDiagKeys.YouJoinedFriends, 1)
	SocialContextToastEvents(services.eventIngest, {
		toastType = ToastTypes.YouJoinedFriends,
		friendId = table.concat(list, ","),
		universeId = universeId,
		placeId = placeId,
		actionType = SocialContextToastAnalyticsActionTypes.Shown,
	})

	if followUserId > 0 then
		list = sortFriendsList(list, followUserId, flag) -- inferred equivalent call
	end
	return getNames(services.apolloClient, list):andThen(function(userList)
		dispatch(SetToastContent({
			toastType = ToastTypes.YouJoinedFriends,
			userList = userList,
		}))
	end)
end

local function handleFollowedPlayerDisconnected(services, dispatch, followUserId: number, _, universeId, placeId)
	local analytics = services.analytics
	local networking = services.networking
	UsersGetPresence(networking, { followUserId }):andThen(function(p)
		if not p.responseBody or not p.responseBody.userPresences or #p.responseBody.userPresences == 0 then
			return
		end

		local userPresence = p.responseBody.userPresences[1]
		local userPresenceUniverseId = userPresence.universeId
		if tostring(userPresenceUniverseId) == tostring(universeId) then
			analytics.Diag:reportCounter(SocialContextToastDiagKeys.FollowedFriendInOtherPlace, 1)
			SocialContextToastEvents(services.eventIngest, {
				toastType = ToastTypes.FriendInNonRootPlace,
				friendId = tostring(followUserId),
				universeId = universeId,
				placeId = placeId,
				actionType = SocialContextToastAnalyticsActionTypes.Shown,
			})

			return getNames(services.apolloClient, { followUserId }):andThen(function(list)
				if #list == 0 then
					return
				end
				dispatch(SetToastContent({
					toastType = ToastTypes.FriendInNonRootPlace,
					joinerUserId = followUserId,
					joinerName = list[1].name,
				}))
			end)
		elseif userPresenceUniverseId ~= nil then
			analytics.Diag:reportCounter(SocialContextToastDiagKeys.FollowedFriendInOtherUniverse, 1)
			SocialContextToastEvents(services.eventIngest, {
				toastType = ToastTypes.FollowYourFriend,
				friendId = tostring(followUserId),
				universeId = universeId,
				placeId = placeId,
				actionType = SocialContextToastAnalyticsActionTypes.Shown,
			})
			local function closeCallback(flag)
				if not flag then
					dispatch(SetConfirmationModal(false))
					return
				end
				analytics.Diag:reportCounter(SocialContextToastDiagKeys.ConfirmLeaveGameButtonClicked, 1)
				SocialContextToastEvents(services.eventIngest, {
					toastType = "LeaveGameConfirmationModal",
					friendId = tostring(followUserId),
					universeId = universeId,
					placeId = placeId,
					actionType = SocialContextToastAnalyticsActionTypes.ButtonClicked,
				})

				local text = string.format(
					"roblox://userid=%s&placeid=%s",
					tostring(followUserId),
					userPresence.placeId
				)
				JoinExperience(text, true)
			end

			local function onJoinFriendButtonClick()
				analytics.Diag:reportCounter(SocialContextToastDiagKeys.JoinFriendButtonClicked, 1)
				SocialContextToastEvents(services.eventIngest, {
					toastType = ToastTypes.FollowYourFriend,
					friendId = tostring(followUserId),
					universeId = universeId,
					placeId = placeId,
					actionType = SocialContextToastAnalyticsActionTypes.ButtonClicked,
				})
				dispatch(SetConfirmationModal(true, closeCallback))
			end

			return getNames(services.apolloClient, { followUserId }):andThen(function(list)
				if #list == 0 then
					return
				end
				dispatch(SetToastContent({
					toastType = ToastTypes.FollowYourFriend,
					joinerUserId = followUserId,
					joinerName = list[1].name,
					experienceName = userPresence.lastLocation,
					onActivated = onJoinFriendButtonClick,
				}))
			end)
		end
		analytics.Diag:reportCounter(SocialContextToastDiagKeys.FollowedFriendNotInGame, 1)
		SocialContextToastEvents(services.eventIngest, {
			toastType = ToastTypes.InviteBack,
			friendId = tostring(followUserId),
			universeId = universeId,
			placeId = placeId,
			actionType = SocialContextToastAnalyticsActionTypes.Shown,
		})
		local function onInviteBackButtonClick()
			analytics.Diag:reportCounter(SocialContextToastDiagKeys.InviteBackButtonClicked, 1)
			SocialContextToastEvents(services.eventIngest, {
				toastType = ToastTypes.InviteBack,
				friendId = tostring(followUserId),
				universeId = universeId,
				placeId = placeId,
				actionType = SocialContextToastAnalyticsActionTypes.ButtonClicked,
			})
			PostSendExperienceInvite(
				services.networking,
				tostring(followUserId),
				tostring(placeId),
				"SocialContextToast"
			):andThen(function(_)
				dispatch(SetToastContent({ toastType = ToastTypes.InviteSuccess }))
			end, function(_)
				dispatch(SetToastContent({ toastType = ToastTypes.InviteFailure }))
			end)
		end

		return getNames(services.apolloClient, { followUserId }):andThen(
			function(list)
				if #list == 0 then
					return
				end
				dispatch(SetToastContent({
					toastType = ToastTypes.InviteBack,
					joinerUserId = followUserId,
					joinerName = list[1].name,
					onActivated = onInviteBackButtonClick,
				}))
			end
		)
	end, function(_)
		analytics.Diag:reportCounter(SocialContextToastDiagKeys.ErrorFetchingPresence, 1)
	end)
end

function SocialContextToastDispatcher(data)
	local services = data.services
	local analytics = services.analytics
	local playersService = services.playersService
	local ref = React.createRef()
	local networking = services.networking

	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)

	local ref4 = if GetFFlagEnableReferredPlayerJoinRemoteEvent() then React.useRef(nil) else nil

	local ref5 = if GetFFlagEnableReferredPlayerJoinRemoteEvent() then React.useRef(0) else nil

	local dispatch = useDispatch()

	local function showToastOnJoin()
		local localPlayer = playersService.LocalPlayer
		local followUserId = localPlayer.FollowUserId
		local flag = false
		local list = {}

		local userIds = {}
		for _, player in pairs(playersService:GetPlayers()) do
			table.insert(userIds, player.UserId)
		end

		DEPRECATED_FriendsGetFriendStatuses(networking, userIds):andThen(function(p)
			if p and p.responseBody and p.responseBody.data then
				local data2 = p.responseBody.data
				for _, v in pairs(data2) do
					local id = v.id
					if id == followUserId then
						flag = true
					end
					if v.status == "Friends" then
						table.insert(list, id)
					end
				end

				if followUserId > 0 and not flag then
					return handleFollowedPlayerDisconnected(
						services,
						dispatch,
						followUserId,
						list,
						data.gameId,
						data.placeId
					)
				end
				return showYouJoinedFriendsToast(
					services,
					dispatch,
					followUserId,
					list,
					flag,
					data.gameId,
					data.placeId
				)
			end
		end)
	end

	local function onPlayerAdded(player)
		local localPlayer = playersService.LocalPlayer
		if player.FollowUserId == localPlayer.UserId then
			local success, result = pcall(function()
				return localPlayer:IsFriendsWithAsync(player.UserId)
			end)

			if success and result then
				analytics.Diag:reportCounter(SocialContextToastDiagKeys.YouWereFollowed, 1)
				SocialContextToastEvents(services.eventIngest, {
					toastType = ToastTypes.FriendJoinedYou,
					friendId = tostring(player.UserId),
					universeId = data.gameId,
					placeId = data.placeId,
					actionType = SocialContextToastAnalyticsActionTypes.Shown,
				})

				local userIds = { player.UserId }
				getNames(services.apolloClient, userIds):andThen(function(list)
					local name = list[1].name
					if name == nil then
						name = player.DisplayName
					end
					dispatch(SetToastContent({
						toastType = ToastTypes.FriendJoinedYou,
						joinerUserId = player.UserId,
						joinerName = name,
					}))
				end)
			end
		end
	end

	if FFlagEnablePartyNudgeAfterJoin then
		useOneToOnePartyNudgeStartPartyRejected(function(p)
			if p and p.inviterId then
				local player = playersService:GetPlayerByUserId(p.inviterId)
				if player then
					onPlayerAdded(player)
				end
			end
		end)
	end

	local callback
	if GetFFlagEnableReferredPlayerJoinRemoteEvent() then
		callback = React.useCallback(function(player)
			if ref5.current >= GetFIntMaxReferredPlayerJoinToasts() then
				return
			end
			ref5.current += 1

			dispatch(SetToastContent({
				toastType = ToastTypes.InviteeJoinedYou,
				joinerUserId = player.UserId,
				joinerName = player.DisplayName,
			}))
		end, { if FFlagShowFriendJoinedYouToastForNonReferredJoins then dispatch else nil })
	end

	React.useEffect(function()
		local flag = true
		if FFlagEnablePartyNudgeAfterJoin and services.showPlayerJoinedFriendsToastRemoteEvent then
			flag = false
			ref3.current = services.showPlayerJoinedFriendsToastRemoteEvent.OnClientEvent:Connect(
				function()
					flag = true
				end
			)
		end

		task.delay(duration, function()
			if not ref.current then
				if #playersService:GetPlayers() > 0 and flag then
					showToastOnJoin()
				end
				if FFlagEnablePartyNudgeAfterJoin or FFlagShowFriendJoinedYouToastForNonReferredJoins then
					if services.showFriendJoinedPlayerToastRemoteEvent then
						ref2.current = services.showFriendJoinedPlayerToastRemoteEvent.OnClientEvent:Connect(onPlayerAdded)
					end
				else
					ref2.current = playersService.PlayerAdded:Connect(onPlayerAdded)
				end

				if
					GetFFlagEnableReferredPlayerJoinRemoteEvent()
					and services.referredPlayerJoinRemoteEvent
					and fn()
				then
					ref4.current = services.referredPlayerJoinRemoteEvent.OnClientEvent:Connect(callback)
				end
			end
		end)

		return function()
			ref.current = true
			if ref2.current then
				ref2.current:disconnect()
			end
			if FFlagEnablePartyNudgeAfterJoin and ref3.current then
				ref3.current:disconnect()
			end

			if GetFFlagEnableReferredPlayerJoinRemoteEvent() and ref4.current then
				ref4.current:disconnect()
			end
		end
	end, {
		playersService,
		callback,
		services.referredPlayerJoinRemoteEvent,
		if FFlagEnablePartyNudgeAfterJoin then services.showFriendJoinedPlayerToastRemoteEvent else nil,
		if FFlagEnablePartyNudgeAfterJoin then services.showPlayerJoinedFriendsToastRemoteEvent else nil,
	})
end

return SocialContextToastDispatcher