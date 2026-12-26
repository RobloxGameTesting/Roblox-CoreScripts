local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local HttpService = game:GetService("HttpService")

local Url = require(parent.Http).Url
local Http = require(parent.Http)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local urlBuilder = UrlBuilder.new({
	base = Url.USERS_URL,
	path = "usernames/users",
})
return function(callback, p: string, excludeBannedUsers: boolean?)
	local result = urlBuilder()
	local v = {
		postBody = HttpService:JSONEncode({
			usernames = { p },
			excludeBannedUsers = excludeBannedUsers or false,
		}),
	}
	return callback(result, "POST", v)
end