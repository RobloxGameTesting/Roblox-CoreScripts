local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local FriendsMenu = require(parent3.FriendsMenu)
local React = require(parent3.React)
local GetFFlagEnableCommonFriendsMenu = require(parent3.SharedFlags).GetFFlagEnableCommonFriendsMenu

local FriendsListContextProvider = FriendsMenu.FriendsListContextProvider
local InviteFriendProvider = require(parent.InviteFriendProvider)
local GameDetailsContextProvider = require(parent.GameDetailsContextProvider)
local gameInviteModalType = require(parent2.gameInviteModalType)

local function GameInviteContextProvider(props)
	local trigger, inviteMessageId, launchData, promptMessage, isCoreScript, rootPlaceId
	local universeId
	if props.options then
		trigger = props.options.trigger
		inviteMessageId = props.options.inviteMessageId
		launchData = props.options.launchData
		promptMessage = props.options.promptMessage
		isCoreScript = props.isCoreScript or false
		rootPlaceId = props.options.rootPlaceId
		universeId = props.options.universeId
	end

	return React.createElement(GameDetailsContextProvider, {
		gameDetails = props.gameDetails,
		serverType = props.serverType,
		promptMessage = promptMessage,
		trigger = trigger,
		isCoreScript = isCoreScript,
	}, {
		if GetFFlagEnableCommonFriendsMenu() then React.createElement(InviteFriendProvider, {
			trigger = trigger,
			inviteMessageId = inviteMessageId,
			launchData = launchData,
			promptMessage = promptMessage,
			isCoreScript = isCoreScript,
			rootPlaceId = rootPlaceId,
			universeId = universeId,
		}, props.children) else React.createElement(
			FriendsListContextProvider,
			{ isLoadingCustomParams = props.isLoadingCustomParams },
			React.createElement(InviteFriendProvider, {
				trigger = trigger,
				inviteMessageId = inviteMessageId,
				launchData = launchData,
				promptMessage = promptMessage,
				isCoreScript = isCoreScript,
				rootPlaceId = rootPlaceId,
				universeId = universeId,
			}, props.children)
		),
	})
end

return GameInviteContextProvider