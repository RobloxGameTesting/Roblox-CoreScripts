local GraphQLServer = script:FindFirstAncestor("GraphQLServer")
local parent = GraphQLServer.Parent
local HttpService = game:GetService("HttpService")

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local UrlBase = require(parent.UrlBuilder).UrlBase
local Promise = require(parent.Promise)
local GraphQLError = require(parent.GraphQL).GraphQLError
local Response = require(parent.Fetch).Response
local Fetch = require(parent.Fetch)
local fetch = Fetch.fetch

local LuauPolyfill = require(parent.LuauPolyfill)

local generatedTypes = require(script.Parent.Parent.generatedTypes)

local SharedFlags = require(parent.SharedFlags)
local FFlagPlayerSearchEnableOnlineFrequents = SharedFlags.FFlagPlayerSearchEnableOnlineFrequents

local urlBuilder = UrlBuilder.new({
	base = UrlBase.APIS,
	path = "profile-insights-api/v1/multiProfileInsights",
})

local function findProfileInsightsByUserIds(userIds, value: number?, rankingStrategy: string?, p) -- 1 equivalent call inferred from this helper
	local fn = p or fetch
	return Promise.new(function(resolve, reject)
		local result = fn(urlBuilder(), {
			body = HttpService:JSONEncode({
				userIds = userIds,
				count = if rankingStrategy then nil else value or 2,
				rankingStrategy = rankingStrategy,
			}),
			method = "POST",
			headers = {
				["Content-Type"] = "application/json",
				Accept = "application/json",
			},
		}):catch(function()
			return Response.error()
		end)
			:expect()

		if not result.ok then
			reject(
				GraphQLError.new(
					string.format("Failed to fetch profile insights. Error code: %d", result.status)
				)
			)
			return
		end

		local result2 = result:json()
			:catch(function()
				return nil
			end)
			:expect()

		if not result2 then
			reject(
				GraphQLError.new(
					string.format(
						"Failed to decode HTTP response as JSON for profile insights: %s.",
						HttpService:JSONEncode(userIds)
					)
				)
			)
			return
		end

		resolve(result2.userInsights)
	end)
end

local function findProfileInsightsByUserIdsFeed(userIds, value: number?, pageId: string?, p: string?, p2)
	local promise = findProfileInsightsByUserIds( -- inferred equivalent call
		userIds,
		value,
		if FFlagPlayerSearchEnableOnlineFrequents then p else nil,
		p2
	):andThen(function(profileInsights)
		return {
			pageId = pageId,
			profileInsights = profileInsights,
		}
	end)

	return promise
end

return {
	findProfileInsightsByUserIds = findProfileInsightsByUserIds,
	findProfileInsightsByUserIdsFeed = findProfileInsightsByUserIdsFeed,
}