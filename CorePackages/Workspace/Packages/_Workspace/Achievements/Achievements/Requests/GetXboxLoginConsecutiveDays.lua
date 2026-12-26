local Achievements = script:FindFirstAncestor("Achievements")
local parent = Achievements.Parent

local Url = require(parent.Http).Url

return function(callback)
	local text = string.format("%sv1/xbox/get-login-consecutive-days", Url.AUTH_URL)
	return callback(text, "GET")
end