local HttpService = game:GetService("HttpService")
local parent = script:FindFirstAncestor("GraphQLServer").Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Object = LuauPolyfill.Object

local Promise = require(parent.Promise)
local OmniFeedConnector = {}
local Fetch = require(parent.Fetch)
local fetch = Fetch.fetch
local Response = Fetch.Response

local GraphQLError = require(parent.GraphQL).GraphQLError
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local buildOmniRecommendationsRequest = require(script.Parent.buildOmniRecommendationsRequest)

local generatedTypes = require(script.Parent.Parent.Parent.generatedTypes)

local urlBuilder = UrlBuilder.fromString("apis:discovery-api/omni-recommendation-metadata")

function OmniFeedConnector.findOmniFeedBySessionId(data, p)
	local v = p or fetch
	local omniRecommendationsRequest = buildOmniRecommendationsRequest(v)

	return Promise.new(function(resolve, reject)
		local result = omniRecommendationsRequest(
			data.pageType,
			data.sessionId,
			data.nextPageToken,
			data.supportedTreatmentTypes
		):catch(function()
			return Response.error()
		end):expect()

		if not result.ok then
			reject(
				GraphQLError.new(
					string.format("Failed to fetch omni recommendations. Error code: %d", result.status)
				)
			)
			return nil
		end

		local result2 = result:json()
			:catch(function()
				return nil
			end)
			:expect()

		if not result2 then
			reject(GraphQLError.new("Failed to decode HTTP response as JSON for omni-recommendation fetch"))
		end
		resolve(
			Object.assign({ omniSessionId = data.sessionId, pageType = data.pageType }, result2)
		)
		return nil
	end)
end

function OmniFeedConnector.fetchMoreOmniRecommendationMetadata(data, p)
	local fn = p or fetch
	return Promise.new(function(resolve, reject)
		local result = urlBuilder()

		local result2 = fn(result, {
			body = HttpService:JSONEncode({
				sessionId = data.sessionId,
				contents = data.recommendations,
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

		if not result2.ok then
			reject(GraphQLError.new(string.format("Failed to fetch additional metadata for topicId: %s", data.topicId)))
			return
		end

		local result3 = result2:json()
			:catch(function()
				return nil
			end)
			:expect()

		if not result3 then
			reject(
				GraphQLError.new(string.format("Failed to decode HTTP response as JSON for topicId: %s", data.topicId))
			)
			return
		end

		resolve(Object.assign(result3, {
			topicId = data.topicId,
			recommendations = data.recommendations,
		}))
	end)
end

return OmniFeedConnector