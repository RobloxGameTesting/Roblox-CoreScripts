local Players = game:GetService("Players")
local Http = script:FindFirstAncestor("Http")
local Url = require(Http.Url)

return function(callback, list)
	local text = table.concat(list, ",")
	local userId = tostring(Players.LocalPlayer.UserId)

	local text2 = string.format("%s/users/%s/friends/statuses?userIds=%s", Url.FRIEND_URL, userId, text)

	return callback(text2, "GET")
end