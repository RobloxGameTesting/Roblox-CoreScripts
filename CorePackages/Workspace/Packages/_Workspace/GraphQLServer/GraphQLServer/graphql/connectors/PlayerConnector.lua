local parent = script:FindFirstAncestor("GraphQLServer").Parent
local LuauPolyfill = require(parent.LuauPolyfill)

local Promise = require(parent.Promise)
local GraphQLError = require(parent.GraphQL).GraphQLError
local Fetch = require(parent.Fetch)

local fetch = Fetch.fetch
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local UrlBase = require(parent.UrlBuilder).UrlBase

local PlayerConnector = {}
local urlBuilder = UrlBuilder.new({
	base = UrlBase.new("thumbnails", 1),
	path = "users/avatar-headshot",
	query = {
		userIds = "{userIds}",
		size = "48x48",
		format = "Png",
		isCircular = "true",
	},
})

function PlayerConnector.findAvatarHeadshotById(userIds: string, p)
	local fn = p or fetch
	return Promise.new(function(resolve, reject)
		local result = urlBuilder({ userIds = userIds })

		local result2 = fn(result, { method = "GET" }):expect()

		if not result2.ok then
			reject(
				GraphQLError.new(
					string.format("Http error occurred while trying to fetch avatarHeadshot for user %s.", userIds)
				)
			)
			return
		end

		local result3 = result2:json()
			:catch(function()
				return nil
			end)
			:expect()

		if not result3 then
			reject(GraphQLError.new(string.format("Failed to parse avatarHeadshot HttpResponse for user %s.", userIds)))
			return
		end

		resolve(result3.data[1].imageUrl)
	end)
end

return PlayerConnector