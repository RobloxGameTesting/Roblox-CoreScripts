local HttpService = game:GetService("HttpService")
local UserLib = script:FindFirstAncestor("UserLib")
local parent = UserLib.Parent

local Url = require(parent.Http).Url

return function(callback, items)
	local userIds = {}
	for _, item in pairs(items) do
		local userId = tonumber(item)
		if userId then
			table.insert(userIds, userId)
		end
	end

	local postBody = HttpService:JSONEncode({ userIds = userIds })

	local text = string.format("%s/presence/users", Url.PRESENCE_URL)

	return callback(text, "POST", { postBody = postBody })
end