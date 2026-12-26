local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatToastEventReceiver = require(AppChat.Components.EventReceivers.AppChatToastEventReceiver)

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local SharedFlags = require(parent.SharedFlags)
local GetFFlagAppChatInExpToastSnoozeMenuDismissFix = SharedFlags.GetFFlagAppChatInExpToastSnoozeMenuDismissFix
local FriendsSurfaceVisibility = require(parent.ExpChatShared).FriendsSurfaceVisibility

local v = {
	hideAllChatToasts = false,
	isAppChatVisible = false,
}

function AppChatToastManagerInExp(p)
	local joined = Cryo.Dictionary.join(v, p)

	local visibleFriendsConversationId = SignalsReact.useSignalState(FriendsSurfaceVisibility.getVisibleConversationId)

	local navigateToChat = React.useCallback(function(p: string)
		joined.navigateToChat(p)
	end, { joined.navigateToChat })

	return React.createElement(AppChatToastEventReceiver, {
		navigateToChat = navigateToChat,
		hideAllChatToasts = if GetFFlagAppChatInExpToastSnoozeMenuDismissFix() then nil else joined.hideAllChatToasts,
		isAppChatVisible = if GetFFlagAppChatInExpToastSnoozeMenuDismissFix() then joined.isAppChatVisible else nil,
		isInExperience = true,
		visibleFriendsConversationId = visibleFriendsConversationId,
	})
end

return AppChatToastManagerInExp