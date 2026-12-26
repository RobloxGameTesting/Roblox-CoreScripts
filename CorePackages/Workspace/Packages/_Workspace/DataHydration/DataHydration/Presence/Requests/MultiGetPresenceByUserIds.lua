local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Url = require(parent.Http).Url

local Presence = DataHydration.Presence
local myHttpRequest = require(Presence.Networking.myHttpRequest)

return function(userIds)
	local text = string.format("%s/presence/users", Url.PRESENCE_URL)
	return myHttpRequest(text, "POST", { postBody = { userIds = userIds } })
end