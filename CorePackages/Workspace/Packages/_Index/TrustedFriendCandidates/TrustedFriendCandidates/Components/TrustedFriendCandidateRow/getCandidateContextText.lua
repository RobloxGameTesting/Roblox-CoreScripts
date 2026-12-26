local TrustedFriendCandidates = script:FindFirstAncestor("TrustedFriendCandidates")
local parent = TrustedFriendCandidates.Parent

local ProfileInsights = require(parent.ProfileInsights)
local SocialCommon = require(parent.SocialCommon)
local getMutualFriendsText = SocialCommon.Utils.getMutualFriendsText

local getFriendRequestOriginText = ProfileInsights.Formatters.getFriendRequestOriginText
local ContextualInfoTypes = SocialCommon.Enums.ContextualInfoTypes

local function getCandidateContextText(data, localized)
	local rankedInsightKeys = if data then data.rankedInsightKeys else nil
	local rankedInsightKey = if rankedInsightKeys then rankedInsightKeys[1] else nil
	if data == nil or rankedInsightKey == nil then
		return nil, nil
	end

	if rankedInsightKey == "mutualFriends" then
		local mutualFriendsCount = #data.mutualFriends
		if mutualFriendsCount > 0 then
			return getMutualFriendsText({
				mutualFriendsCount = mutualFriendsCount,
				localized = localized,
			}), ContextualInfoTypes.MutualFriends
		end
	elseif rankedInsightKey == "friendRequestOriginSource" then
		local friendRequestOriginText = getFriendRequestOriginText(data.friendRequestOriginSource, localized)
		if friendRequestOriginText then
			return friendRequestOriginText, ContextualInfoTypes.FriendRequestOrigin
		end
	end

	return nil, nil
end

return getCandidateContextText