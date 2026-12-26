local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent
local Http = require(parent.Http)
local Url = Http.Url

return function(callback)
	local text = string.format("%s/users/authenticated/app-launch-info", Url.USERS_URL)
	return callback(text, "GET", { maxRetryCount = 0 })
end