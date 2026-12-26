local AmpUpsell = script:FindFirstAncestor("AmpUpsell")
local parent = AmpUpsell.Parent

local HttpService = game:GetService("HttpService")

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local UrlBase = require(parent.UrlBuilder).UrlBase
local Fetch = require(parent.Fetch)
local Promise = require(parent.Promise)
local SharedFlags = require(parent.SharedFlags)

local fetch = Fetch.fetch
local Response = Fetch.Response
local Enums = require(AmpUpsell.Common.Enums)
local AccessResponseEnum = Enums.AccessResponseEnum
local Types = require(AmpUpsell.Common.Types)
local ApolloClient = require(parent.ApolloClient)
local gql = ApolloClient.gql
local base64 = require(parent.AuthCommon).Utils.Base64
local GetFFlagAmpGqlPassSuccessfulActions = require(AmpUpsell.Flags.GetFFlagAmpGqlPassSuccessfulActions)
local FFlagAllowAmpV2FeatureAccessCall = SharedFlags.FFlagAllowAmpV2FeatureAccessCall

local urlBuilder = UrlBuilder.new({
	base = UrlBase.APIS,
	path = "access-management/v1/upsell-feature-access",
	query = {
		{ name = "featureName", value = "{featureName}", optional = false },
		{ name = "successfulActions", value = "{successfulActions}", optional = false },
		{ name = "nameSpace", value = "{nameSpace}", optional = true },
		{ name = "extraParameters", value = "{extraParameters}", optional = true },
	},
})

local urlBuilder2 = UrlBuilder.new({
	base = UrlBase.APIS,
	path = "access-management/v1/feature-access",
	query = if FFlagAllowAmpV2FeatureAccessCall
		then {
			featureNames = "{featureNames}",
			nameSpace = "{nameSpace}",
		}
		else { featureNames = "{featureNames}" },
})

local function getUpsellFeatureAccessFromFeatureName(
	featureName: string,
	list,
	nameSpace: string?,
	extraParameters: string?
) -- 1 equivalent call inferred from this helper
	local fetch2 = fetch
	return Promise.new(function(resolve, reject)
		local successfulActions = table.concat(list, ",")
		local result = urlBuilder({
			featureName = featureName,
			successfulActions = successfulActions,
			nameSpace = nameSpace,
			extraParameters = extraParameters,
		})
		local result2 = fetch2(result, { method = "GET" }):catch(function()
			return Response.error()
		end)
			:expect()

		if result2.status == 304 then
			reject("Got Response: 304")
			return
		end

		if not result2.ok then
			reject("Failed to find upsell feature access values")
			return
		end

		local result3 = result2:json()
			:catch(function()
				return nil
			end)
			:expect()

		if not result3 then
			reject("Failed to decode HTTP response as JSON for AMP Upsell Feature Access API")
			return
		end

		resolve({
			access = result3.access,
			recourse = result3.recourse,
			recourses = result3.recourses,
			shouldPrompt = result3.shouldPrompt,
		})
	end)
end

local function upsellFeatureAccess(featureName: string, list, nameSpace: string?, value)
	local encoded = if value then base64.Encode(HttpService:JSONEncode(value)) else nil

	local result = getUpsellFeatureAccessFromFeatureName(featureName, list, nameSpace, encoded):catch(function(_) -- inferred equivalent call
		return { access = AccessResponseEnum.Error }
	end)
		:expect()
	return result
end

local function getFeatureAccess(list, nameSpace: string?)
	local fetch2 = fetch
	local featureAccess = Promise.new(function(resolve, reject)
		local featureNames = table.concat(list, ",")

		local v
		if FFlagAllowAmpV2FeatureAccessCall then
			v = urlBuilder2({
				featureNames = featureNames,
				nameSpace = nameSpace or "",
			})
		else
			v = urlBuilder2({ featureNames = featureNames })
		end

		local result = fetch2(v, { method = "GET" }):catch(function()
			return Response.error()
		end)
			:expect()

		if result.status == 304 then
			reject("Got Response: 304")
			return
		end

		if not result.ok then
			reject("Failed to find get feature access values")
			return
		end

		local result2 = result:json()
			:catch(function()
				return nil
			end)
			:expect()

		if not result2 then
			reject("Failed to decode HTTP response as JSON for AMP Upsell Feature Access API")
			return
		end

		local featureAccessList = {}

		for _, feature in result2.features do
			table.insert(featureAccessList, {
				feature = feature.featureName,
				access = feature.access,
			})
		end

		resolve({ featureAccessList = featureAccessList })
	end)
		:catch(function(_)
			return { access = AccessResponseEnum.Error }
		end)
		:expect()

	return featureAccess
end

local function upsellFeatureAccessGql(world, featureName: string, p, nameSpace: string?, value)
	local query = gql(require(script.Parent.GetUpsellFeatureAccess))

	local encoded = if value then base64.Encode(HttpService:JSONEncode(value)) else nil

	local result = world:query({
		query = query,
		variables = {
			featureName = featureName,
			successfulActions = if GetFFlagAmpGqlPassSuccessfulActions() then p else {},
			nameSpace = nameSpace,
			extraParameters = encoded,
		},
		fetchPolicy = "network-only",
	}):catch(function(_)
		return { access = AccessResponseEnum.Error }
	end)
		:expect()

	if result.data and result.data.getUpsellFeatureAccess.featureAccess then
		return result.data.getUpsellFeatureAccess.featureAccess
	end
	return { access = AccessResponseEnum.Error }
end

return {
	upsellFeatureAccess = upsellFeatureAccess,
	upsellFeatureAccessGql = upsellFeatureAccessGql,
	getFeatureAccess = getFeatureAccess,
}