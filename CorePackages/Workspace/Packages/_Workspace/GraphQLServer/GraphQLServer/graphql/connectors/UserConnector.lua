local Players = game:GetService("Players")
local parent = script:FindFirstAncestor("GraphQLServer").Parent
local LuauPolyfill = require(parent.LuauPolyfill)

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local UrlBase = require(parent.UrlBuilder).UrlBase
local generatedTypes = require(script.Parent.Parent.generatedTypes)

local Promise = require(parent.Promise)
local GraphQLError = require(parent.GraphQL).GraphQLError
local Fetch = require(parent.Fetch)
local fetch = Fetch.fetch

local Response = require(parent.Fetch).Response
local UserConnector = {}

local urlBuilder = UrlBuilder.new({
	base = UrlBase.new("users", 1),
	path = "users/{id}",
})

local function findUserById(id: string, userId)
	local fn = userId or fetch
	return Promise.new(function(resolve, reject)
		local result = urlBuilder({ id = id })

		local result2 = fn(result, { method = "GET" }):catch(function()
			return Response.error()
		end)
			:expect()

		if not result2.ok then
			reject(GraphQLError.new(string.format("Failed to find user matching id: %s.", id)))
			return
		end

		local result3 = result2:json()
			:catch(function()
				return nil
			end)
			:expect()

		if not result3 then
			reject(
				GraphQLError.new(string.format("Failed to decode HTTP response as JSON for user matching id: %s.", id))
			)
			return
		end

		resolve({
			id = tostring(result3.id),
			displayName = result3.displayName,
		})
	end)
end

UserConnector.findUserById = findUserById

function UserConnector.findMe(p, p2)
	local v = p2 or Players.LocalPlayer
	if not v then
		return Promise.reject(GraphQLError.new("LocalPlayer not found"))
	end
	local userId = v.UserId
	return findUserById(tostring(userId), p)
end

return UserConnector