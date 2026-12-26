local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")

local HttpClient = require(parent.HttpClient)
local Promise = require(parent.Promise)
local UrlBase = require(parent.UrlBuilder).UrlBase

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

local function searchFriendsAsync(key: string, value: string?, value2: number?, p: number?)
	local v = p
	if v == nil then
		local localPlayer = Players.LocalPlayer
		if localPlayer == nil then
			return Promise.reject("searchFriendsAsync: no local player")
		end
		v = localPlayer.UserId
	end

	local url = string.format(
		"%s/users/%d/friends/search?query=%s&limit=%d",
		UrlBase.FRIENDS,
		v,
		HttpService:UrlEncode(key),
		value2 or 20
	)
	if value ~= nil and value ~= "" then
		url = string.format("%s&cursor=%s", url, HttpService:UrlEncode(value))
	end

	local fetched = fetch({
		method = "GET",
		url = url,
		analyticsKey = "build-experience.friends-search",
		decode = function(text)
			return text
		end,
	})

	return asPromise(fetched):andThen(function(p)
		local ids = {}
		for _, v in p and p.PageItems or {} do
			local id = if v.id ~= nil then tonumber(v.id) else nil
			if id ~= nil then
				table.insert(ids, id)
			end
		end
		local nextCursor = p and p.NextCursor
		if nextCursor == "" then
			nextCursor = nil
		end
		return { ids = ids, nextCursor = nextCursor }
	end)
end

return searchFriendsAsync