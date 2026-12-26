local Players = game:GetService("Players")

local parent = script.Parent
local parent2 = parent.Parent
local actions = parent2.State.Actions
local parent3 = parent2.Parent

local FriendsMenu = require(parent3.FriendsMenu)
local React = require(parent3.React)
local RoactUtils = require(parent3.RoactUtils)

local InviteFriendContext = FriendsMenu.InviteFriendContext
local InviteStatus = FriendsMenu.InviteStatus

local GameInviteDependencies = require(parent2.GameInviteDependencies)
local GameInviteAnalyticsManager = require(parent2.analytics.GameInviteAnalyticsManager)
local spacedSender = require(parent2.utils.spacedSender)

local Throttle = require(parent3.NotificationsCommon).Throttle
local getOwnedVipServerId = require(parent2.utils.getOwnedVipServerId)
local getVipServerFriendsAllowedStore = require(parent2.Stores.getVipServerFriendsAllowedStore)

local AddPrivateServerMemberConfirmationContainer = require(parent2.Components.AddPrivateServerMemberConfirmation.AddPrivateServerMemberConfirmationContainer)

local InGamePrivateServersInvitesExperimentation = require(parent3.SocialExperiments).InGamePrivateServersInvitesExperimentation

local ReceivedUserInviteStatus = require(actions.ReceivedUserInviteStatus)

local networkImpl = GameInviteDependencies.networkImpl
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local PostSendExperienceInvite = require(parent2.Requests.PostSendExperienceInvite)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useSignalState = require(parent3.SignalsReact).useSignalState
local SharedFlags = require(parent3.SharedFlags)
local GetFFlagFriendsMenuDummyLoadingFriendsFix = SharedFlags.GetFFlagFriendsMenuDummyLoadingFriendsFix
local FFlagUseSignalsForGameInvitesStatus = SharedFlags.FFlagUseSignalsForGameInvitesStatus

local getGameInvitesStatusStore =
	if FFlagUseSignalsForGameInvitesStatus then require(parent3.NotificationsCommon).GetGameInvitesStatusStore else nil

local function InviteFriendProvider(props)
	local dispatch = useDispatch()

	local ref = React.useRef(0)

	local v = if FFlagUseSignalsForGameInvitesStatus
		then useSignalState(getGameInvitesStatusStore(false).getGameInvitesStatus)
		else useSelector(function(p)
			return p.GameInvitesStatus
		end)

	local function getMaxRecipientRowNum() -- 1 equivalent call inferred from this helper
		return ref.current
	end

	local function fn(recipient_user_id: string, p: number)
		ref.current = math.max(p, getMaxRecipientRowNum()) -- inferred equivalent call
		if
			GetFFlagFriendsMenuDummyLoadingFriendsFix()
			and (
				not recipient_user_id
				or recipient_user_id == ""
				or not tonumber(recipient_user_id)
				or tonumber(recipient_user_id) == 0
			)
		then
			return
		end

		if
			v[recipient_user_id]
			and (v[recipient_user_id] ~= InviteStatus.Failed or v[recipient_user_id] == InviteStatus.Pending)
		then
			return
		end

		local placeId =
			if props.isCoreScript then tostring(game.PlaceId) else props.rootPlaceId or tostring(game.PlaceId)

		if placeId == "0" then
			warn("Game Invite failed to send. Cannot send invite to unpublished Place.")
			if FFlagUseSignalsForGameInvitesStatus then
				getGameInvitesStatusStore(false).receivedUserInviteStatus(recipient_user_id, InviteStatus.Failed)
			else
				dispatch(ReceivedUserInviteStatus(recipient_user_id, InviteStatus.Failed))
			end
			return
		end

		local is_launch_data_provided = props.launchData ~= nil and props.launchData ~= ""
		local is_prompt_customized = props.promptMessage ~= nil and props.promptMessage ~= ""
		local is_invite_message_id_provided = props.inviteMessageId ~= nil and props.inviteMessageId ~= ""

		GameInviteAnalyticsManager:sendGameInviteModalEvent(props.trigger, {
			action_type = GameInviteAnalyticsManager.ActionType.InviteTriggered,
			is_launch_data_provided = is_launch_data_provided,
			is_prompt_customized = is_prompt_customized,
			is_invite_message_id_provided = is_invite_message_id_provided,
			recipient_user_id = recipient_user_id,
			recipient_row_number = p,
		})

		if FFlagUseSignalsForGameInvitesStatus then
			getGameInvitesStatusStore(false).receivedUserInviteStatus(recipient_user_id, InviteStatus.Pending)
		else
			dispatch(ReceivedUserInviteStatus(recipient_user_id, InviteStatus.Pending))
		end

		local function fn2()
			return PostSendExperienceInvite(
				networkImpl,
				recipient_user_id,
				placeId,
				props.trigger,
				props.inviteMessageId,
				props.launchData
			)
		end

		local result = spacedSender.send(fn2)
		result:andThen(function(p)
			local localPlayer = Players.LocalPlayer
			local list = { recipient_user_id }
			GameInviteAnalyticsManager:onActivatedInviteSent(
				localPlayer.UserId,
				p.conversationId,
				list,
				props.rootPlaceId,
				props.universeId
			)
			if FFlagUseSignalsForGameInvitesStatus then
				getGameInvitesStatusStore(false).receivedUserInviteStatus(recipient_user_id, InviteStatus.Success)
			else
				dispatch(ReceivedUserInviteStatus(recipient_user_id, InviteStatus.Success))
			end
		end, function()
			GameInviteAnalyticsManager:sendGameInviteModalEvent(props.trigger, {
				action_type = GameInviteAnalyticsManager.ActionType.InviteFailure,
				is_launch_data_provided = is_launch_data_provided,
				is_prompt_customized = is_prompt_customized,
				is_invite_message_id_provided = is_invite_message_id_provided,
				recipient_user_id = recipient_user_id,
				recipient_row_number = p,
			})
			if FFlagUseSignalsForGameInvitesStatus then
				getGameInvitesStatusStore(false).receivedUserInviteStatus(recipient_user_id, InviteStatus.Failed)
			else
				dispatch(ReceivedUserInviteStatus(recipient_user_id, InviteStatus.Failed))
			end
		end)
	end

	local throttle = Throttle(fn)

	local vipServerId, setVipServerId = React.useState(nil)

	local state, setState = React.useState(nil)

	React.useEffect(function()
		if not InGamePrivateServersInvitesExperimentation.isInTreatment() then
			return
		end
		local flag = true

		getOwnedVipServerId():andThen(function(p: number?)
			if flag then
				setVipServerId(p)
			end
		end)
		return function()
			flag = false
		end
	end, {})

	local function inviteOrConfirmMemberAdd(userId: string, rowNum: number)
		local number = tonumber(userId)

		if
			vipServerId ~= nil
			and number ~= nil
			and getVipServerFriendsAllowedStore(false).needsMemberAdd(vipServerId, number)
		then
			if state == nil then
				setState({ vipServerId = vipServerId, userId = userId, rowNum = rowNum })
			end
			return
		end
		throttle(userId, rowNum)
	end

	local element = if state ~= nil
		then React.createElement(AddPrivateServerMemberConfirmationContainer, {
			vipServerId = state.vipServerId,
			userId = state.userId,
			onAdded = function()
				setState(nil)
				throttle(state.userId, state.rowNum)
			end,
			onClose = function()
				setState(nil)
			end,
		})
		else nil

	local value = {
		inviteSingleFriend = inviteOrConfirmMemberAdd,
		getMaxRecipientRowNum = getMaxRecipientRowNum,
	}

	if InGamePrivateServersInvitesExperimentation.isInTreatment() then
		return React.createElement(
			InviteFriendContext.Provider,
			{ value = value },
			props.children,
			element
		)
	end
	return React.createElement(InviteFriendContext.Provider, { value = value }, props.children)
end

return InviteFriendProvider