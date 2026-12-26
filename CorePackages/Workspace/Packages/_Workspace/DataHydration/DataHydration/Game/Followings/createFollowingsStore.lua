local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)

local DiscoveryUtils = require(parent.DiscoveryUtils)
local LuauPolyfill = require(parent.LuauPolyfill)
local logResponseError = DiscoveryUtils.logResponseError
local DiscoveryEventErrorLogger = DiscoveryUtils.DiscoveryEventErrorLogger

local fetchFollowing = require(script.Parent.fetchFollowing)
local requestUpdateFollowing = require(script.Parent.requestUpdateFollowing)
local FollowingsStoreTypes = require(script.Parent.FollowingsStoreTypes)
local FollowingsUrlBuilder = require(script.Parent.FollowingsUrlBuilder)

local FFlagLuaAppDataHydrationUpdateItem = require(parent.SharedFlags).FFlagLuaAppDataHydrationUpdateItem

local function createFollowingsStore()
	local dataCache = createDataCache()
	local v

	local dataResolver = createDataResolver({
		cache = dataCache,
		supportsMultiGet = false,

		logError = function(message)
			logResponseError(FollowingsUrlBuilder.FOLLOWING_STATUS_URL, message)
		end,

		onClear = function()
			v = nil
		end,

		fetchFn = function(universeId: string, _)
			return fetchFollowing(universeId)
				:andThen(function(p)
					local responseBody = p.responseBody
					local followingResponseValidator = FollowingsStoreTypes.followingResponseValidator(responseBody)

					if not followingResponseValidator then
						DiscoveryEventErrorLogger.reportError("createFollowingsStore", "Invalid following response", {
							universeId = responseBody.UniverseId,
							isFollowing = responseBody.IsFollowing,
							userId = responseBody.UserId,
							canFollow = responseBody.CanFollow,
						})
						error({ StatusCode = p.responseCode })
					end

					if responseBody.FollowingCountByType and responseBody.FollowingLimitByType then
						v = {
							followingCountByType = responseBody.FollowingCountByType,
							followingLimitByType = responseBody.FollowingLimitByType,
						}
					end

					return {
						universeId = tostring(responseBody.UniverseId),
						userId = tostring(responseBody.UserId),
						canFollow = responseBody.CanFollow,
						isFollowing = responseBody.IsFollowing,
					}
				end)
				:catch(function(message)
					if type(message) == "table" and message.ClientError ~= nil then
						local message2 = message.message or message.ClientError
						DiscoveryEventErrorLogger.reportError(
							"createFollowingsStore",
							"Client validation error fetching following",
							{
								universeId = universeId,
								clientError = message2,
							}
						)
						return
					end

					error(message)
				end)
		end,
	})

	local function updateFollowing(universeId: string, isFollowing: boolean)
		local signal, fn = Signals.createSignal(nil)

		local item = dataCache.getItem(universeId)

		local data = item and item.data(false)
		local isFollowing2 = if data then data.isFollowing else nil
		local v2 = v

		if isFollowing and v2 and v2.followingCountByType >= v2.followingLimitByType then
			fn({
				type = "error",
				errorType = "LimitReached",
				statusCode = nil,
				statusMessage = nil,
			})
			return signal
		end

		dataCache.updateItem(universeId, { isFollowing = isFollowing })
		if v2 then
			local sign = if isFollowing then 1 else -1
			local followingCountByType = (v2 and v2.followingCountByType or 0) + sign

			v = {
				followingCountByType = followingCountByType,
				followingLimitByType = v2.followingLimitByType,
			}
		end

		requestUpdateFollowing(universeId, isFollowing)
			:andThen(function()
				fn({
					type = "success",
					isFollowing = isFollowing,
				})
			end)
			:catch(function(data)
				dataCache.updateItem(universeId, { isFollowing = isFollowing2 })

				if v2 then
					v = v2
				end

				local hasClientError = type(data) == "table" and data.ClientError ~= nil
				local message = if hasClientError then data.message or data.ClientError else nil

				local statusCode = if type(data) == "table" and data.StatusCode then data.StatusCode else nil
				local statusMessage = if type(data) == "table" and data.StatusMessage then data.StatusMessage else nil

				local errorType = hasClientError and "ClientError"
					or statusCode == 400 and "LimitReached"
					or "NetworkError"

				fn({
					type = "error",
					errorType = errorType,
					statusCode = statusCode,
					statusMessage = message or statusMessage,
				})

				if hasClientError then
					DiscoveryEventErrorLogger.reportError(
						"updateFollowing",
						"Client validation error updating following",
						{
							universeId = universeId,
							method = isFollowing and "POST" or "DELETE",
							clientError = message,
						}
					)
				else
					logResponseError(FollowingsUrlBuilder.FOLLOWING_UPDATE_URL, { StatusCode = statusCode })

					DiscoveryEventErrorLogger.reportError("updateFollowing", "Error updating following", {
						universeId = universeId,
						statusCode = statusCode,
						method = isFollowing and "POST" or "DELETE",
						statusMessage = statusMessage,
					})
				end
			end)

		return signal
	end

	local function clear()
		v = nil
		dataResolver.clear()
	end

	local function dispose()
		dataResolver.dispose()
	end

	return {
		fetchFollowing = dataResolver.fetchItem,
		fetchFollowings = dataResolver.fetchItems,
		getFollowing = dataResolver.getCachedItem,
		getFollowings = dataResolver.getCachedItems,
		getAndFetchFollowing = dataResolver.getAndFetchItem,
		getAndFetchFollowings = dataResolver.getAndFetchItems,

		updateFollowing = updateFollowing,
		updateItem = if FFlagLuaAppDataHydrationUpdateItem then dataCache.updateItem else nil,

		updateUserFollowingLimits = if FFlagLuaAppDataHydrationUpdateItem
			then function(p)
				v = p
			end
			else nil,

		clear = clear,
		dispose = dispose,
	}
end

return createFollowingsStore