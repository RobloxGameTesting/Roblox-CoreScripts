local Achievements = script:FindFirstAncestor("Achievements")
local parent = Achievements.Parent

local Url = require(parent.Http).Url

return function(callback)
	local text = string.format("%svoting-api/user/get-vote-count?targetType=Place", Url.APIS_URL)
	return callback(text, "GET")
end