local HttpService = game:GetService("HttpService")
local GraphQLServer = script:FindFirstAncestor("GraphQLServer")
local parent = GraphQLServer.Parent

local FFlagUserProfileBetterErrors = require(GraphQLServer.Flags.FFlagUserProfileBetterErrors)
local FFlagUserProfilePlatformProfile = require(parent.SharedFlags).FFlagUserProfilePlatformProfile
local FFlagUserProfileMergeCachedNames = require(parent.SharedFlags).FFlagUserProfileMergeCachedNames
local FIntUserProfileStoreBatchSize = require(parent.SharedFlags).FIntUserProfileStoreBatchSize
local PlatformProfileRequest = require(GraphQLServer.PlatformProfileRequest)
local fillRequestedNames = require(GraphQLServer.fillRequestedNames)
local LuauPolyfill = require(parent.LuauPolyfill)
local UrlBuilder = require(parent.UrlBuilder)
local Promise = require(parent.Promise)
local Fetch = require(parent.Fetch)
local Url = require(parent.Http).Url

local urlBuilder = UrlBuilder.UrlBuilder

local GraphQLError = require(parent.GraphQL).GraphQLError
local fetch = Fetch.fetch

local Response = Fetch.Response
local generatedTypes = require(script.Parent.Parent.generatedTypes)

local urlBuilder2 = urlBuilder.new({
	base = Url.APIS_URL,
	path = "user-profile-api/v1/user/profiles/get-profiles",
})

local result = urlBuilder2()

local function fetchProfilesByIds(userIds, fields, fn)
	local fn2 = fn or fetch
	return Promise.new(function(resolve, reject)
		if FFlagUserProfilePlatformProfile and #userIds > FIntUserProfileStoreBatchSize then
			local list = {}
			for i = 1, #userIds, FIntUserProfileStoreBatchSize do
				local userIds2 = {}
				for j = i, math.min(i + FIntUserProfileStoreBatchSize - 1, #userIds) do
					table.insert(userIds2, userIds[j])
				end
				local result2 = fetchProfilesByIds(userIds2, fields, fn2):expect()
				for _, v in result2 do
					table.insert(list, v)
				end
			end
			resolve(list)
			return
		end
		local includePlatformProfile
		if FFlagUserProfilePlatformProfile and PlatformProfileRequest.hasPlatformFields(fields) then
			includePlatformProfile = true
		end
		local result2 = fn2(result, {
			body = HttpService:JSONEncode({
				UserIds = userIds,
				Fields = fields,
				includePlatformProfile = includePlatformProfile,
			}),
			method = "POST",
			headers = {
				["Content-Type"] = "application/json",
				Accept = "application/json",
			},
		}):catch(function(err)
			if FFlagUserProfileBetterErrors then
				local result = Response.error()
				result.statusText = err.message
				return result
			end
			return Response.error()
		end)
			:expect()

		if not result2.ok then
			if FFlagUserProfileBetterErrors then
				reject(
					GraphQLError.new(
						result2.statusText,
						nil,
						nil,
						nil,
						nil,
						{ extensions = { status = result2.status, statusText = result2.statusText } }
					)
				)
			else
				reject(GraphQLError.new(`Failed to fetch user profiles. Error code: {result2.status}`))
			end
			return
		end

		local result3 = result2:json()
			:catch(function()
				return nil
			end)
			:expect()

		if not result2 then
			reject(GraphQLError.new(`Failed to decode HTTP response as JSON for user matching id: {userIds[1]}`))
			return
		end
		local profileDetails = result3.profileDetails
		if FFlagUserProfilePlatformProfile then
			profileDetails = PlatformProfileRequest.normalizeProfiles(profileDetails, fields)
		end
		if FFlagUserProfileMergeCachedNames then
			profileDetails = fillRequestedNames(profileDetails, fields)
		end
		resolve(profileDetails)
	end)
end

return { fetchProfilesByIds = fetchProfilesByIds }