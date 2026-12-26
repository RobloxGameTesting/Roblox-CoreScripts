local FriendsCalling = script:FindFirstAncestor("FriendsCalling")
local parent = FriendsCalling.Parent

local FFlagFriendsCallingBugBashReport = require(FriendsCalling.Flags.FFlagFriendsCallingBugBashReport)
local FFlagFriendsCallingCallPip = require(FriendsCalling.Flags.FFlagFriendsCallingCallPip)
local FFlagFriendsCallingClientGate_DEV = require(parent.SharedFlags).FFlagFriendsCallingClientGate_DEV

return game:DefineFastFlag("FriendsCallingBugBashReportInChat", false)
	and FFlagFriendsCallingBugBashReport
	and FFlagFriendsCallingCallPip
	and FFlagFriendsCallingClientGate_DEV