local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local dependencies = require(SocialLibraries.dependencies)

local recommendationContextType = dependencies.RoduxFriends.Enums.RecommendationContextType

local _ = {
	SingularMutualFriend = "Feature.Friends.Label.SingularMutualFriend",
	MutualFriends = "Feature.Friends.Label.MutualFriends",
	PlayedTogether = "Feature.Friends.Label.Frequent",
}

local function fn(p) -- 1 equivalent call inferred from this helper
	if p.mutualFriendsCount then
		return p.mutualFriendsCount
	end
	return p.mutualFriendsList and #p.mutualFriendsList or 0
end

return function(p)
	local icon
	local textKey

	local formatter

	local rawValue = p.contextType and p.contextType.rawValue() or nil
	local result = fn(p) -- inferred equivalent call
	if rawValue == recommendationContextType.MutualFriends.rawValue() and result > 0 then
		formatter = function(text): string?
			if text then
				return tostring(result) .. " " .. string.lower(text)
			end
			return nil
		end

		textKey = result == 1 and "Feature.Friends.Label.SingularMutualFriend" or "Feature.Friends.Label.MutualFriends"

		icon = { path = "icons/status/player/friend" }
	elseif rawValue == recommendationContextType.Frequents.rawValue() then
		textKey = "Feature.Friends.Label.Frequent"
	end

	return {
		icon = icon,
		label = {
			formatter = formatter,
			text = nil,
			textKey = textKey,
		},
	}
end