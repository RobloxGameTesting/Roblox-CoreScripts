local UserRelationshipModals = script:FindFirstAncestor("UserRelationshipModals")
local parent = UserRelationshipModals.Parent

local AppCommonLib = require(parent.AppCommonLib)
local Signal = AppCommonLib.Signal

local MockLocalization = {}

function MockLocalization.Format(_, kind: string): string
	if
		kind == "InGame.FriendPlayerPrompt.Title.SendFriendRequest"
		or kind == "InGame.FriendPlayerPrompt.Title.SendFriendRequest.FriendsRename"
	then
		return "Send Friend Request"
	elseif kind == "InGame.FriendPlayerPrompt.Action.Send" then
		return "Send"
	elseif kind == "Feature.Friends.Action.FriendRequestSent" then
		return "Friend Request Sent"
	elseif kind == "CommonUI.Messages.Response.SomethingWentWrong" then
		return "Something Went Wrong"
	end
	return kind
end
function MockLocalization.GetLocale(): string
	return "en-us"
end
MockLocalization.changed = Signal.new()
return MockLocalization