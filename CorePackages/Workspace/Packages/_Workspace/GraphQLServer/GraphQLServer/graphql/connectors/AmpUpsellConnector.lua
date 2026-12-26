local GraphQLServer = script:FindFirstAncestor("GraphQLServer")

local UrlBuilder = require(GraphQLServer.Parent.UrlBuilder).UrlBuilder
local UrlBase = require(GraphQLServer.Parent.UrlBuilder).UrlBase
local LuauPolyfill = require(GraphQLServer.Parent.LuauPolyfill)
local Promise = require(GraphQLServer.Parent.Promise)
local GraphQLError = require(GraphQLServer.Parent.GraphQL).GraphQLError
local generatedTypes = require(GraphQLServer.graphql.generatedTypes)
local Fetch = require(GraphQLServer.Parent.Fetch)
local fetch = Fetch.fetch
local Response = Fetch.Response

local AmpUpsellConnector = {}

local urlBuilder = UrlBuilder.new({
	base = UrlBase.APIS,
	path = "access-management/v1/feature-access",
	query = { featureNames = "{featureNames}" },
})

function AmpUpsellConnector.getFeatureAccessFromFeatureNamesList(list, p)
	local fn = p or fetch
	return Promise.new(function(resolve, reject)
		local featureNames = table.concat(list, ",")
		local result = urlBuilder({ featureNames = featureNames })
		local result2 = fn(result, { method = "GET" }):catch(function()
			return Response.error()
		end)
			:expect()

		if result2.status == 304 then
			reject(GraphQLError.new("Got Response: 304, using cached data instead"))
			return
		end

		if not result2.ok then
			reject(GraphQLError.new("Failed to find feature access values"))
			return
		end

		local result3 = result2:json()
			:catch(function()
				return nil
			end)
			:expect()

		if not result3 then
			reject(GraphQLError.new("Failed to decode HTTP response as JSON for AMP Feature Access API"))
			return
		end

		local features = {}

		for _, feature in result3.features do
			table.insert(features, {
				featureName = feature.featureName,
				access = feature.access,
			})
		end
		resolve({ features = features })
	end)
end

local urlBuilder2 = UrlBuilder.new({
	base = UrlBase.APIS,
	path = "access-management/v1/upsell-feature-access",
	query = {
		{ name = "featureName", value = "{featureName}", optional = false },
		{ name = "successfulActions", value = "{successfulActions}", optional = false },
		{ name = "nameSpace", value = "{nameSpace}", optional = true },
		{ name = "extraParameters", value = "{extraParameters}", optional = true },
	},
})

function AmpUpsellConnector.getUpsellFeatureAccessFromFeatureName(
	featureName: string,
	list,
	p,
	nameSpace: string?,
	extraParameters: string?
)
	local fn = p or fetch
	return Promise.new(function(resolve, reject)
		local successfulActions = table.concat(list, ",")
		local result = urlBuilder2({
			featureName = featureName,
			successfulActions = successfulActions,
			nameSpace = nameSpace,
			extraParameters = extraParameters,
		})
		local result2 = fn(result, { method = "GET" }):catch(function()
			return Response.error()
		end)
			:expect()

		if result2.status == 304 then
			reject(GraphQLError.new("Got Response: 304, using cached data instead"))
			return
		end

		if not result2.ok then
			reject(GraphQLError.new("Failed to find upsell feature access values"))
			return
		end

		local result3 = result2:json()
			:catch(function()
				return nil
			end)
			:expect()

		if not result3 then
			reject(GraphQLError.new("Failed to decode HTTP response as JSON for AMP Upsell Feature Access API"))
			return
		end

		resolve({
			featureName = result3.featureName,
			access = result3.access,
			recourse = result3.recourse,
			recourses = result3.recourses,
			shouldPrompt = result3.shouldPrompt,
		})
	end)
end

return AmpUpsellConnector