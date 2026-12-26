local HttpService = game:GetService("HttpService")
local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Url = require(parent.Http).Url

local Friends = DataHydration.Friends
local myHttpRequest = require(Friends.Networking.myHttpRequest)

local function isNumericUserId(text: string): boolean -- 1 equivalent call inferred from this helper
	return string.match(text, "^%d+$") ~= nil
end

return function(p, items)
	local list = {}
	for _, item in items do
		if isNumericUserId(item) then -- inferred equivalent call
			table.insert(list, item)
		end
	end

	local urlEncode = HttpService:UrlEncode(table.concat(list, ","))

	local text = string.format("%s/users/%s/friends/statuses?userIds=%s", Url.FRIEND_URL, tostring(p), urlEncode)

	return myHttpRequest(text, "GET"):andThen(function(p)
		return if p then p.responseBody else nil
	end)
end