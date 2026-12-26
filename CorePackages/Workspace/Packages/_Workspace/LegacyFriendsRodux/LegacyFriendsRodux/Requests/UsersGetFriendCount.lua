local LegacyFriendsRodux = script:FindFirstAncestor("LegacyFriendsRodux")
local parent = LegacyFriendsRodux.Parent
local Players = game:GetService("Players")

local Url = require(parent.Http).Url

local isNewFriendsEndpointsEnabled = require(parent.SharedFlags).isNewFriendsEndpointsEnabled

return function(callback)
	local text = string.format("%s/user/get-friendship-count?%s", Url.API_URL, tostring(Players.LocalPlayer.UserId))

	if isNewFriendsEndpointsEnabled() then
		text = string.format("%s/my/friends/count", Url.FRIEND_URL)
	end

	return callback(text, "GET")
end