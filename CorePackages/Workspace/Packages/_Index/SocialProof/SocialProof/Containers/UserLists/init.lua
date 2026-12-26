local FriendsOwnedUserList = require(script.FriendsOwnedUserList)
local SocialProofVerticalUserListSheet = require(script.SocialProofVerticalUserListSheet)
local SocialProof = script:FindFirstAncestor("SocialProof")
local parent = SocialProof.Parent

local FFlagEnableSocialProofVerticalUserListSheet = require(parent.SharedFlags).FFlagEnableSocialProofVerticalUserListSheet

return {
	FriendsOwnedUserList = FriendsOwnedUserList,
	SocialProofVerticalUserListSheet =
		if FFlagEnableSocialProofVerticalUserListSheet then SocialProofVerticalUserListSheet else nil,
}