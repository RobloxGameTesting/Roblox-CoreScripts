local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent

local dependencies = require(Squads.dependencies)

local SquadInviteSourceEnum = require(Squads.Enums.SquadInviteSourceEnum)
local inviteToSquad = require(Squads.Thunks.inviteToSquad)
local InviteToParentChannel = require(Squads.Thunks.InviteToParentChannel)

local NotificationModalsManager = require(parent.NotificationModalsManager)
local Promise = require(parent.Promise)
local UIBlox = require(parent.UIBlox)
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId

local Cryo = dependencies.Cryo
local React = dependencies.React
local useCurrentSquadSelector = dependencies.Hooks.useCurrentSquadSelector
local useDispatch = dependencies.Hooks.useDispatch
local useLocalization = dependencies.Hooks.useLocalization
local Constants = require(parent.SquadsCore.Constants)

local SquadExternalContractContext = require(parent.SquadsCore.SquadExternalContractProvider).SquadExternalContractContext
local EventNames = require(parent.SquadsCore.EventNames)
local SquadPromptType = require(parent.SquadsCore.Enums).SquadPromptType
local useNavigation = dependencies.useNavigation
local useStore = dependencies.Hooks.useStore

local Images = UIBlox.App.ImageSet.Images

local SquadInviteFriends = require(script.Parent.SquadInviteFriends)

local function SquadInviteFriendsContainer(props)
	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local navigation = useNavigation()
	local dispatch = useDispatch()
	local store = useStore()

	local localization = useLocalization({
		addText = "Feature.Squads.Action.Add",
		user = "Feature.Squads.Description.User",
		youAddedMoreThanTwoToChat = "Feature.Squads.Description.YouAddedMoreThanTwoToChat",
		youAddedToChat = "Feature.Squads.Description.YouAddedToChat",
		youAddedTwoToChat = "Feature.Squads.Description.YouAddedTwoToChat",
	})

	local ref = React.useRef(false)

	local currentSquadSelector = useCurrentSquadSelector()
	local parentChannelId = if currentSquadSelector and currentSquadSelector.parentChannelId
		then currentSquadSelector.parentChannelId
		else ""

	local parentChannel = squadExternalContract.useGetConversationFromId(parentChannelId)

	local localUserId = useLocalUserId()

	local callback = React.useCallback(function(p)
		return p.getCanUsePlatformChat()
	end, {})
	local appPolicy = useAppPolicy(callback)

	local callback2 = React.useCallback(function(dict)
		local keys = Cryo.Dictionary.keys(dict)

		local displayName = dict[keys[1]].displayName

		local toastTitle

		if #keys > 2 then
			toastTitle = localization.youAddedMoreThanTwoToChat:gsub("{(.-)}", {
				username = displayName,
				userCountMinusOne = tostring(#keys - 1),
			})
		elseif #keys == 2 then
			local displayName2 = dict[keys[2]].displayName
			toastTitle = localization.youAddedTwoToChat:gsub("{(.-)}", {
				username1 = displayName,
				username2 = displayName2,
			})
		else
			toastTitle = localization.youAddedToChat:gsub("{(.-)}", { username = displayName })
		end

		NotificationModalsManager.SetUIBloxToast({
			iconImage = Images["icons/actions/friends/friendAdd"],
			toastTitle = toastTitle,
		})
	end, { localization.youAddedMoreThanTwoToChat, localization.youAddedToChat, localization.youAddedTwoToChat })

	local callback3 = React.useCallback(function(p)
		local union = Cryo.Dictionary.union({
			parentChannelId = parentChannelId,
			source = SquadInviteSourceEnum.SourceSquadInvitePage,
		}, p)

		squadExternalContract.fireSquadAnalytics(EventNames.SquadInvite, union)
	end, { parentChannelId, squadExternalContract.fireSquadAnalytics })

	local onMultiInvite = React.useCallback(function(p)
		if not currentSquadSelector or not parentChannel then
			return
		end

		local keys = Cryo.Dictionary.keys(p)

		local set = Cryo.List.toSet(parentChannel.participants)

		local filtered = Cryo.List.filter(keys, function(key)
			return set[key] == nil
		end)

		local function fn()
			local filtered2 = Cryo.List.filter(parentChannel.participants, function(participant)
				return Cryo.List.find(keys, tostring(participant)) == nil and participant ~= localUserId
			end)

			local list = {}
			if #filtered2 > 0 then
				for _, v in ipairs(filtered2) do
					table.insert(
						list,
						squadExternalContract.removeUserFromParentChannel(dispatch, parentChannel.id, v)
					)
				end
			end

			Promise.all(list):andThen(function()
				if #filtered > 0 then
					dispatch(InviteToParentChannel({
						dispatch = dispatch,
						onErrorCallback = function()
							if #filtered2 > 0 then
								navigation.pop()
							end
						end,
						onSuccessCallback = function(id: string)
							local flag = id ~= parentChannel.id
							dispatch(
								inviteToSquad(
									currentSquadSelector.squadId,
									id,
									localUserId,
									filtered,
									callback3,
									flag
								)
							)
							callback2(p)
							navigation.pop()
						end,
						parentChannel = parentChannel,
						userIds = filtered,
						squadExternalContext = squadExternalContract,
					}))
				else
					navigation.pop()
				end
			end)
		end

		if
			parentChannel.type == Constants.CONVERSATION_CHANNEL_ONE_TO_ONE_TYPE
			and parentChannel.moderationType == Constants.TRUSTED_COMM_MODERATION_TYPE
		then
			squadExternalContract.setSquadPrompt(store, {
				hideCancelButton = true,
				promptType = SquadPromptType.CannotExpandToGroupChatActiveParty,
				onConfirm = function()
					navigation.pop()
				end,
			})
		elseif parentChannel.type == Constants.CONVERSATION_CHANNEL_GROUP_TYPE and appPolicy and #filtered > 0 then
			squadExternalContract.setSquadPrompt(store, {
				hideCancelButton = false,
				promptType = SquadPromptType.ConfirmInviteToSquad,
				onConfirm = function()
					fn()
				end,
			})
		else
			fn()
		end
	end, {
		currentSquadSelector,
		dispatch,
		navigation,
		parentChannel,
		callback3,
		callback2,
		squadExternalContract.setSquadPrompt,
		squadExternalContract.inviteToParentChannel,
		store,
		appPolicy,
		localUserId,
		squadExternalContract,
	})

	return React.createElement(SquadInviteFriends, {
		participants = props.participants,
		onMultiInvite = onMultiInvite,
		buttonText = localization.addText,
		analyticsInfo = { selectionPageType = "SquadInvite" },
		partyStartedRef = ref,
		onRemoveCallback = if parentChannel
			then function(p, displayName)
				if Cryo.List.find(parentChannel.participants, p) then
					squadExternalContract.setSquadPrompt(store, {
						bodyTextLocalizationProps = {
							displayName = displayName or localization.user,
						},
						hideCancelButton = true,
						promptType = SquadPromptType.RemoveFromParty,
					})
				end
			end
			else nil,

		preselectedUsers = parentChannel
			and parentChannel.participants
			and Cryo.List.filter(parentChannel.participants, function(participant)
				return participant ~= localUserId
			end),
		preselectedUsersUnremovable = if parentChannel
			then parentChannel.type == Constants.CONVERSATION_CHANNEL_ONE_TO_ONE_TYPE or parentChannel.initiator ~= tostring(localUserId)
			else nil,

		onSelectedFriendsChanged = props.onSelectedFriendsChanged,
		shouldHideFooterButton = props.shouldHideFooterButton,
	})
end

return SquadInviteFriendsContainer