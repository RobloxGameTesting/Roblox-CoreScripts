local SharedFlags = script:FindFirstAncestor("SharedFlags")
local parent = SharedFlags.Parent

local Players = game:GetService("Players")
local ThrottleUserId = require(parent.AppCommonLib).ThrottleUserId

return function()
	return ThrottleUserId(
		game:DefineFastInt("LuaChatUseNewFriendsEndpointsV2", 0),
		Players.LocalPlayer.UserId
	)
end