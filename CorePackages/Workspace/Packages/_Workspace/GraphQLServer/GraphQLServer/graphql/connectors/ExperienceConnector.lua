local GraphQLServer = script:FindFirstAncestor("GraphQLServer")

local LuauPolyfill = require(GraphQLServer.Parent.LuauPolyfill)

local generatedTypes = require(GraphQLServer.graphql.generatedTypes)

local Promise = require(GraphQLServer.Parent.Promise)
local GraphQLError = require(GraphQLServer.Parent.GraphQL).GraphQLError
local Fetch = require(GraphQLServer.Parent.Fetch)
local fetch = Fetch.fetch

local Response = Fetch.Response
local UrlBuilder = require(GraphQLServer.Parent.UrlBuilder).UrlBuilder
local UrlBase = require(GraphQLServer.Parent.UrlBuilder).UrlBase

local ExperienceConnector = {}

local urlBuilder = UrlBuilder.fromString("games:games?universeIds={universeIds}")
local urlBuilder2 = UrlBuilder.new({
	base = UrlBase.new("games", 2),
	path = "games/{universeId}/media",
})

function ExperienceConnector.findExperienceDetailsByUniverseId(universeIds: string, p)
	local fn = p or fetch
	return Promise.new(function(resolve, reject)
		local result = urlBuilder({ universeIds = universeIds })
		local result2 = fn(result, { method = "GET" }):catch(function()
			return Response.error()
		end)
			:expect()

		if not result2.ok then
			reject(GraphQLError.new(string.format("Failed to find experience for universeId: %s.", universeIds)))
			return
		end

		local result3 = result2:json()
			:catch(function()
				return nil
			end)
			:expect()

		if not result3 then
			reject(
				GraphQLError.new(
					string.format(
						"Failed to decode HTTP response as JSON for experience with universeId: %s.",
						universeIds
					)
				)
			)
			return
		end

		resolve(result3.data[1])
	end)
end

function ExperienceConnector.findExperienceMediaByUniverseId(universeId: string, p)
	local fn = p or fetch
	return Promise.new(function(resolve, reject)
		local result = urlBuilder2({ universeId = universeId })
		local result2 = fn(result, { method = "GET" }):catch(function()
			return Response.error()
		end)
			:expect()

		if not result2.ok then
			reject(GraphQLError.new(string.format("Failed to find experience media for universeId: %s.", universeId)))
			return
		end

		local result3 = result2:json()
			:catch(function()
				return nil
			end)
			:expect()

		if not result3 then
			reject(
				GraphQLError.new(
					string.format(
						"Failed to decode HTTP response as JSON for experience media for universeId: %s.",
						universeId
					)
				)
			)
			return
		end

		resolve(result3.data)
	end)
end

return ExperienceConnector