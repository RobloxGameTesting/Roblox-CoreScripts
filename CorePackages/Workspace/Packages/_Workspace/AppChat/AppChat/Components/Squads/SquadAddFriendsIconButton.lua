local AppChat = script:FindFirstAncestor("AppChat")

local EnumScreens = require(AppChat.EnumScreens)
local parent = AppChat.Parent

local Constants = require(AppChat.Constants)
local React = require(parent.React)
local SquadExternalContractProvider = require(parent.SquadsCore.SquadExternalContractProvider)
local UIBlox = require(parent.UIBlox)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useGetConversationFromId = require(AppChat.Hooks.useGetConversationFromId)

local useCurrentSquadParentChannelId = require(parent.SquadsCore.Hooks).useCurrentSquadParentChannelId

local IconButton = UIBlox.App.Button.IconButton
local IconSize = UIBlox.App.ImageSet.Enum.IconSize
local Images = UIBlox.App.ImageSet.Images

local EventNames = require(parent.SquadsCore.EventNames)
local SquadExternalContractContext = SquadExternalContractProvider.SquadExternalContractContext

local SquadInvitePageNavSourceEnum = require(parent.Squads.Enums).SquadInvitePageNavSourceEnum

local function SquadAddFriendsIconButton(props)
	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local currentSquadParentChannelId = useCurrentSquadParentChannelId() or ""

	local getConversationFromId = useGetConversationFromId(currentSquadParentChannelId)
	local participants = getConversationFromId and getConversationFromId.participants or {}

	local localization = useLocalization({
		tooManyPeopleText = {
			"Feature.Chat.Message.AddFriendsPartyLimit",
			friendNum = Constants.MAX_PARTICIPANT_COUNT,
			connectionsNum = Constants.MAX_PARTICIPANT_COUNT,
		},
	})

	local onActivated = React.useCallback(function()
		if #participants > Constants.MAX_PARTICIPANT_COUNT then
			props.navigation.navigate(EnumScreens.RoactChatToast, {
				toastProps = {
					toastContent = { toastTitle = localization.tooManyPeopleText },
				},
			})
		else
			squadExternalContract.fireSquadAnalytics(EventNames.SquadInvitePageNavSource, {
				inviteNavSource = SquadInvitePageNavSourceEnum.SquadLobbyAddFriendsIconButtonClicked,
				parentChannelId = currentSquadParentChannelId,
			})

			props.navigation.navigate(EnumScreens.SquadInviteFriends, {
				conversationId = currentSquadParentChannelId,
			})
		end
	end, { currentSquadParentChannelId, props.navigation, participants })

	return React.createElement(IconButton, {
		size = UDim2.fromOffset(0, 0),
		icon = Images["icons/actions/friends/friendAdd"],
		iconSize = IconSize.Medium,
		layoutOrder = 0,
		onActivated = onActivated,
	})
end

return SquadAddFriendsIconButton