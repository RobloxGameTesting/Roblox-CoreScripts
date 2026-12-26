local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent
local Cryo = require(parent.Cryo)
local FriendsMenu = require(parent.FriendsMenu)
local SquadExternalContractProvider = require(parent.SquadsCore.SquadExternalContractProvider)
local UIBlox = require(parent.UIBlox)
local userModel = require(parent.UserLib).Models.UserModel
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local dependencies = require(Squads.dependencies)
local useIsInviteButtonDisabled = require(Squads.Hooks.useIsInviteButtonDisabled)

local React = dependencies.React
local useLocalization = dependencies.Hooks.useLocalization

local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local FriendsListContext = FriendsMenu.FriendsListContext
local InviteCallbackContext = FriendsMenu.InviteCallbackContext
local SelectedUsersContext = FriendsMenu.SelectedUsersContext

local FFlagEnablePartyQuickStartButton = require(parent.SharedFlags).FFlagEnablePartyQuickStartButton

local encodeUserIds = require(parent.SquadsCore.encodeUserIds)
local SquadExternalContractContext = SquadExternalContractProvider.SquadExternalContractContext
local EventNames = require(parent.SquadsCore.EventNames)

local SquadRootViewType = require(parent.SquadsCore.Enums).SquadRootViewType

local byPresence = {
	[userModel.PresenceType.OFFLINE] = 0,
	[userModel.PresenceType.ONLINE] = 1,
	[userModel.PresenceType.IN_GAME] = 2,
	[userModel.PresenceType.IN_STUDIO] = 3,
}

local function getFFlagRenameFriendsToConnectionsPartyLobby() -- 1 equivalent call inferred from this helper
	return UniversalAppPolicy.getAppFeaturePolicies().getRenameFriendsToConnections()
end

local function SquadInviteFriendsButton(props)
	local selectedUsers = React.useContext(SelectedUsersContext)
	local inviteCallback = React.useContext(InviteCallbackContext)
	local friendsList = React.useContext(FriendsListContext)
	local squadExternalContract = React.useContext(SquadExternalContractContext)

	local selectedFriendsSize = selectedUsers.selectedFriendsSize

	local isDisabled = useIsInviteButtonDisabled(
		selectedFriendsSize,
		selectedUsers.selectedFriends or {},
		selectedUsers.preselectedUsers or {}
	)

	local localization = useLocalization({
		addFriendsText = "Feature.Chat.Label.AddFriends",
		addConnectionsText = "CommonUI.Features.Label.AddConnections",
	})

	local onActivated

	if FFlagEnablePartyQuickStartButton then
		local squadRootView = squadExternalContract.useSquadRootView()

		local ref = React.useRef({})

		local callback = React.useCallback(function()
			if friendsList.isFetchingFriends then
				return {}, {}
			end

			local result = {}
			local result2 = {}
			for _, friend in pairs(friendsList.friends) do
				if friend.presence ~= userModel.PresenceType.OFFLINE then
					table.insert(result, tonumber(friend.id))
					table.insert(result2, byPresence[friend.presence])
				end
			end

			return result, result2
		end, { friendsList.isFetchingFriends, friendsList.friends })

		local callback2 = React.useCallback(function()
			local result = {}
			local result2 = {}

			local set = {}
			for k, _ in pairs(selectedUsers.selectedFriends) do
				set[k] = true
			end

			for _, friend in ipairs(friendsList.friends) do
				if set[friend.id] then
					table.insert(result, tonumber(friend.id))
					table.insert(result2, byPresence[friend.presence])
				end
			end
			return result, result2
		end, { selectedUsers.selectedFriends, friendsList.friends })

		React.useEffect(function()
			local onlineFriendsIds, onlineFriendsPresence = callback()
			local selectedFriendsIds, selectedFriendsPresence = callback2()
			ref.current = {
				onlineFriendsIds = onlineFriendsIds,
				onlineFriendsPresence = onlineFriendsPresence,
				selectedFriendsIds = selectedFriendsIds,
				selectedFriendsPresence = selectedFriendsPresence,
				numActiveFriends = #onlineFriendsIds,
				numSelectedFriends = #selectedFriendsIds,
			}
		end, { callback, callback2 })

		local callback3 = React.useCallback(function(actionType)
			local current = ref.current

			local joined = Cryo.Dictionary.join(props.analyticsInfo, {
				actionLocation = squadExternalContract.squadLocation,
				actionType = actionType,
				activeFriendsUserIds = encodeUserIds(current.onlineFriendsIds),
				activeFriendsPresences = encodeUserIds(current.onlineFriendsPresence),
				selectedFriendsUserIds = encodeUserIds(current.selectedFriendsIds),
				selectedFriendsPresences = encodeUserIds(current.selectedFriendsPresence),
				numActiveFriends = current.numActiveFriends,
				numSelectedFriends = current.numSelectedFriends,
				clientTimeStamp = os.time(),
			})

			squadExternalContract.fireSquadAnalytics(EventNames.MultiInviteMenuActionStatus, joined)
		end, { squadExternalContract.squadLocation, squadExternalContract.fireSquadAnalytics, props.analyticsInfo })

		React.useEffect(function()
			return function()
				if props.partyStartedRef.current then
					callback3("multi_invite_attempted")
				else
					callback3("leave_page")
				end
			end
		end, {})

		React.useEffect(function()
			if squadRootView == SquadRootViewType.None then
				callback3("leave_page")
			end
		end, { squadRootView, callback3 })

		onActivated = React.useCallback(function()
			callback3("multi_invite_button_clicked")
			inviteCallback.inviteMultiFriends(selectedUsers.selectedFriends)
		end, {
			callback3,
			inviteCallback.inviteMultiFriends,
			selectedUsers.selectedFriends,
		})
	else
		onActivated = React.useCallback(function()
			inviteCallback.inviteMultiFriends(selectedUsers.selectedFriends)
		end, { inviteCallback.inviteMultiFriends, selectedUsers.selectedFriends })
	end

	return React.createElement(Button, {
		onActivated = onActivated,
		buttonTextOverride = { TextWrapped = false },
		buttonType = ButtonType.PrimarySystem,
		size = UDim2.new(1, 0, 0, 36),
		text = if FFlagEnablePartyQuickStartButton then props.buttonText
			elseif getFFlagRenameFriendsToConnectionsPartyLobby() then localization.addConnectionsText -- inferred equivalent call
			else localization.addFriendsText,
		isDisabled = isDisabled,
	})
end

return SquadInviteFriendsButton