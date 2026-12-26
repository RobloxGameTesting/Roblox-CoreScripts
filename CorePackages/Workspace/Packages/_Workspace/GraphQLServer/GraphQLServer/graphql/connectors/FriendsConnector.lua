local GraphQLServer = script:FindFirstAncestor("GraphQLServer")
local parent = GraphQLServer.Parent

local UrlBuilder = require(GraphQLServer.Parent.UrlBuilder).UrlBuilder
local UrlBase = require(GraphQLServer.Parent.UrlBuilder).UrlBase
local LuauPolyfill = require(GraphQLServer.Parent.LuauPolyfill)
local Promise = require(GraphQLServer.Parent.Promise)
local GraphQLError = require(GraphQLServer.Parent.GraphQL).GraphQLError
local generatedTypes = require(GraphQLServer.graphql.generatedTypes)

local Fetch = require(GraphQLServer.Parent.Fetch)
local fetch = Fetch.fetch
local Response = Fetch.Response

local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local reportPromiseLoadingTimeWrapper = SocialLuaAnalytics.Analytics.Timing.reportPromiseLoadingTimeWrapper
local createDiagMetricString = SocialLuaAnalytics.Analytics.Formatters.createDiagMetricString
local Diag = SocialLuaAnalytics.Analytics.DefaultAnalyticsService.Diag
local getPlatformSuffix = SocialLuaAnalytics.Analytics.FireEvent.getPlatformSuffix
local PlatformSpecificity = SocialLuaAnalytics.Analytics.Enums.PlatformSpecificity

local HttpService = game:GetService("HttpService")

local LoggingProtocol = require(parent.LoggingProtocol)
local SupportedTelemetryBackends = SocialLuaAnalytics.Analytics.Enums.SupportedTelemetryBackends

local urlBuilder = UrlBuilder.new({
	base = UrlBase.FRIENDS,
	path = "users/{userId}/friends/find",
	query = {
		{ name = "limit", value = "{limit}", optional = false },
		{ name = "userSort", value = "{userSort}", optional = true },
		{ name = "cursor", value = "{cursor}", optional = true },
	},
})

local urlBuilder2 = UrlBuilder.new({
	base = UrlBase.FRIENDS,
	path = "users/{userId}/friends/online",
	query = {
		{
			name = "userSort",
			value = "{userSort}",
			optional = true,
		},
	},
})

local function fn(): string -- 2 equivalent calls inferred from this helper
	return string.format("friends-sort-%s", HttpService:GenerateGUID(false))
end

local emitter = SocialLuaAnalytics.Telemetry.createEmitter({
	telemetryImpl = LoggingProtocol.default,
	defaultTelemetryConfig = {
		throttlingThousandths = game:DefineFastInt("FriendsCommonAnalyticsThrottlingThousandths", 10000),
		links = "https://docs.google.com/document/d/1uRCdl8pEuiW9wDiOTL39JPMGLhgxtpvVgiXovE8Xof4",
	},
	getSharedInfo = function()
		return {}
	end,
})

local telemetry = SocialLuaAnalytics.Telemetry.new({
	name = "FriendsSortFeFindFriendsResponse",
	description = "User making a request to /FindFriends",
	lastUpdated = { 2026, 3, 18 },
	backendsList = {
		{
			type = SupportedTelemetryBackends.EventIngest,
			format = function(value, _)
				return value
			end,
		},
	},
})

local telemetry2 = SocialLuaAnalytics.Telemetry.new({
	name = "FriendsSortFeGetAllOnlineFriendsResponse",
	description = "User making a request to /GetAllOnlineFriends",
	lastUpdated = { 2026, 3, 18 },
	backendsList = {
		{
			type = SupportedTelemetryBackends.EventIngest,
			format = function(value, _)
				return value
			end,
		},
	},
})

local function fn2(requestId, list, telemetry, sortType) -- 2 equivalent calls inferred from this helper
	local v = {
		requestId = requestId,
		friendIds = table.concat(list, ","),
		sortType = sortType,
	}
	emitter.emit(telemetry, v)
end

local function getAllFriendsByUserId(data, userId)
	local fn3 = userId or fetch
	return Promise.new(function(resolve, reject)
		local result = urlBuilder({
			userId = data.userId,
			limit = data.pageLimit or 50,
			cursor = data.pageCursor,
			userSort = data.sort,
		})
		local friendssort = fn() -- inferred equivalent call

		local result2 = fn3(result, { method = "GET", headers = { ["friends-sort"] = friendssort } }):catch(function(err)
			local result = Response.error()
			result.statusText = err.message
			return result
		end)
			:expect()

		if not result2.ok then
			reject(GraphQLError.new(result2.statusText, nil, nil, nil, nil, {
				extensions = {
					status = result2.status,
					statusText = result2.statusText,
				},
			}))
			return
		end

		local result3 = result2:json()
			:catch(function()
				return nil
			end)
			:expect()

		if not result3 then
			reject(GraphQLError.new("Failed to decode HTTP response as JSON for friends API"))
			return
		end

		resolve(result3)

		if friendssort == nil then
			return
		end
		local list = {}
		for _, pageItem in pairs(result3.PageItems) do
			table.insert(list, pageItem.id)
		end
		fn2(friendssort, list, telemetry, "FriendScore") -- inferred equivalent call
	end)
end

local function getOnlineFriendsByUserId(p, userId)
	local fn3 = userId or fetch
	return Promise.new(function(resolve, reject)
		local result = urlBuilder2({
			userId = p.userId,
			userSort = p.sort,
		})
		local friendssort = fn() -- inferred equivalent call

		local result2 = fn3(result, { method = "GET", headers = { ["friends-sort"] = friendssort } }):catch(function(err)
			local result = Response.error()
			result.statusText = err.message
			return result
		end)
			:expect()

		if not result2.ok then
			reject(GraphQLError.new(result2.statusText, nil, nil, nil, nil, {
				extensions = {
					status = result2.status,
					statusText = result2.statusText,
				},
			}))
			return
		end

		local result3 = result2:json()
			:catch(function()
				return nil
			end)
			:expect()

		if not result3 then
			reject(GraphQLError.new("Failed to decode HTTP response as JSON for friends API"))
			return
		end

		local data = result3.data or {}
		resolve(data)

		if friendssort == nil then
			return
		end
		local list = {}
		for _, v in data do
			table.insert(list, v.id)
		end
		fn2(friendssort, list, telemetry2, "Carousel") -- inferred equivalent call
	end)
end

local function fireLoadingEvent(p, p2, p3)
	local diagMetricString = createDiagMetricString(p, p2)
	local platformSuffix = getPlatformSuffix(PlatformSpecificity.BucketsOnly)
	diagMetricString ..= platformSuffix
	Diag:reportStats(diagMetricString, p3)
end

return {
	getAllFriendsByUserId = reportPromiseLoadingTimeWrapper(getAllFriendsByUserId, function(p)
		return {
			fetch = "friends_find",
			nextPage = p.pageCursor and p.pageCursor ~= "",
		}
	end, { fireEvent = fireLoadingEvent }),
	getOnlineFriendsByUserId = reportPromiseLoadingTimeWrapper(getOnlineFriendsByUserId, function(_)
		return { fetch = "friends_online" }
	end, { fireEvent = fireLoadingEvent }),
}