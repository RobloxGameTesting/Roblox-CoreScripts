local Groups = script:FindFirstAncestor("Groups")

local HttpService = game:GetService("HttpService")

local parent = Groups.Parent
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local Url = require(parent.Http).Url

return function(callback, id: number)
	local urlBuilder = UrlBuilder.fromString(Url.GROUPS_URL .. "v1/groups/{id}/users")

	local postBody = HttpService:JSONEncode({})

	return callback(urlBuilder({ id = tostring(id) }), "POST", { postBody = postBody }):andThen(function(p)
		return p.responseBody
	end)
end