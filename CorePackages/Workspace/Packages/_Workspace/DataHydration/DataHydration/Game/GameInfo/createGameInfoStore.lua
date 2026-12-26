local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent
local Dash = require(parent.Dash)
local DiscoveryUtils = require(parent.DiscoveryUtils)
local logResponseError = DiscoveryUtils.logResponseError
local DiscoveryEventErrorLogger = DiscoveryUtils.DiscoveryEventErrorLogger

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)

local fetchGameDetails = require(script.Parent.fetchGameDetails)
local GameInfoStoreTypes = require(script.Parent.GameInfoStoreTypes)

local trim = require(parent.LuauPolyfill).String.trim

local FFlagLuaAppInExperienceDetailsPrompt = require(parent.SharedFlags).FFlagLuaAppInExperienceDetailsPrompt

local GetFIntLuaAppThrottleRefreshPlayabilityIntervalSeconds = require(parent.SharedFlags).GetFIntLuaAppThrottleRefreshPlayabilityIntervalSeconds
local FFlagLuaAppDataHydrationUpdateItem = require(parent.SharedFlags).FFlagLuaAppDataHydrationUpdateItem

local FFlagSduiUniverseOnlyFetchFetchableFields = require(parent.SharedFlags).FFlagSduiUniverseOnlyFetchFetchableFields

local fIntLuaAppThrottleRefreshPlayabilityIntervalSeconds =
	if FFlagLuaAppInExperienceDetailsPrompt then GetFIntLuaAppThrottleRefreshPlayabilityIntervalSeconds() else nil

local fetchableFields
if FFlagSduiUniverseOnlyFetchFetchableFields then
	local state = {
		name = true,
		rootPlaceId = true,
		universeId = true,
		playerCount = true,
		totalVisits = true,
	}
	if FFlagLuaAppInExperienceDetailsPrompt then
		state.description = true
		state.creator = true
		state.isUnavailable = true
	end
	fetchableFields = table.freeze(state)
end

local function sanitizeGameInfo(value)
	if value.name then
		value.name = trim(value.name)
	end
	return value
end

local function createGameInfoStore()
	local dict = {}

	local function indexPlaceId(p: string, p2) -- 3 equivalent calls inferred from this helper
		if p2 and p2.rootPlaceId then
			dict[tostring(p2.rootPlaceId)] = p
		end
	end

	local dataCache = if FFlagLuaAppInExperienceDetailsPrompt
		then createDataCache(fIntLuaAppThrottleRefreshPlayabilityIntervalSeconds, nil, {
			sanitizeItem = sanitizeGameInfo,
		})
		else createDataCache(nil, nil, { sanitizeItem = sanitizeGameInfo })
	local dataResolver = createDataResolver({
		cache = dataCache,
		logError = if FFlagLuaAppInExperienceDetailsPrompt
			then function(data)
				if type(data) == "table" then
					if data.responseCode then
						logResponseError("v1/games/universeIds", { StatusCode = tonumber(data.responseCode) })
					end
					if data.errorType and data.errorMessage then
						DiscoveryEventErrorLogger.reportError(data.errorType, data.errorMessage, data.customFields)
					end
				else
					DiscoveryEventErrorLogger.reportError("FetchGameDetailsError", tostring(data))
				end
			end
			else nil,

		fetchFn = function(p)
			local universeIds = Dash.keys(p)
			return fetchGameDetails(universeIds)
				:andThen(function(data)
					if FFlagLuaAppInExperienceDetailsPrompt then
						if not data or not data.responseBody then
							error({
								responseCode = data and data.responseCode,
								errorType = "FetchGameDetailsResponseError",
								errorMessage = data and "Missing response body" or "No response",
								customFields = { universeIds = universeIds },
							})
						end
					else
						if not data then
							error("No response")
						end
						if not data.responseBody or not data.responseBody.data then
							error(`Response Code: {data.reponseCode}`)
						end
					end

					if FFlagLuaAppInExperienceDetailsPrompt then
						local gameInfoResponseValidator, errorMessage = GameInfoStoreTypes.gameInfoResponseValidator(data.responseBody)
						if not gameInfoResponseValidator then
							error({
								responseCode = data.responseCode,
								errorType = "FetchGameDetailsResponseInvalidInterface",
								errorMessage = errorMessage,
								customFields = { universeIds = universeIds },
							})
						end
					end

					local result = {}
					local data2 = data.responseBody.data
					if FFlagLuaAppInExperienceDetailsPrompt then
						for _, v in data2 do
							if v then
								result[tostring(v.id)] = {
									name = v.name,
									rootPlaceId = tostring(v.rootPlaceId),
									universeId = tostring(v.id),
									description = v.description,
									creator = if v.creator
										then {
											id = tostring(v.creator.id),
											name = v.creator.name,
											hasVerifiedBadge = v.creator.hasVerifiedBadge,
										}
										else nil,

									playerCount = v.playing,
									totalVisits = v.visits,
								}
							end
						end
						for _, universeId in universeIds do
							if not result[tostring(universeId)] then
								result[tostring(universeId)] = { isUnavailable = true }
							end
						end
					else
						Dash.forEach(data2, function(data)
							result[tostring(data.id)] = {
								name = data.name,
								rootPlaceId = tostring(data.rootPlaceId),
								universeId = tostring(data.id),
								playerCount = data.playing,
								totalVisits = data.visits,
							}
						end)
					end
					for k, v in result do
						indexPlaceId(k, v) -- inferred equivalent call
					end

					return result
				end)
				:catch(function(message)
					error(message)
				end)
		end,
	})

	local function applyVoteChange(p: string, flag: boolean?, flag2: boolean?)
		local cachedItem = dataResolver.getCachedItem(p)
		local data = cachedItem and cachedItem.data(false)
		if not data or data.totalUpVotes == nil then
			return nil
		end

		local totalUpVotes = tonumber(data.totalUpVotes) or 0
		local totalDownVotes = tonumber(data.totalDownVotes) or 0
		local votes = { totalUpVotes = data.totalUpVotes, totalDownVotes = data.totalDownVotes }

		local difference = (flag2 == true and 1 or 0) - (flag == true and 1 or 0)
		local difference2 = (flag2 == false and 1 or 0) - (flag == false and 1 or 0)
		dataCache.updateItem(p, {
			totalUpVotes = tostring(math.max(0, totalUpVotes + difference)),
			totalDownVotes = tostring(math.max(0, totalDownVotes + difference2)),
		}, false)

		return votes
	end

	local function updateGameInfo(p: string, p2, flag: boolean?)
		indexPlaceId(p, p2) -- inferred equivalent call
		dataCache.updateItem(p, p2, flag)
	end

	local function updateGameInfos(items, flag: boolean?)
		for k, item in items do
			indexPlaceId(k, item) -- inferred equivalent call
		end

		dataCache.updateItems(items, flag)
	end

	local function getUniverseIdForPlaceId(p)
		return dict[tostring(p)]
	end

	local function clear()
		if not FFlagLuaAppInExperienceDetailsPrompt then
			dataCache.clear()
			dataResolver.clear()
		end
	end

	local function dispose()
		if not FFlagLuaAppInExperienceDetailsPrompt then
			dataCache.dispose()
			dataResolver.dispose()
		end
	end

	return {
		fetchGameInfo = dataResolver.fetchItem,
		fetchGameInfos = dataResolver.fetchItems,
		getGameInfo = dataResolver.getCachedItem,
		getGameInfos = dataResolver.getCachedItems,
		getAndFetchGameInfo = dataResolver.getAndFetchItem,
		getAndFetchGameInfos = dataResolver.getAndFetchItems,

		updateGameInfo = if FFlagLuaAppDataHydrationUpdateItem then updateGameInfo else nil,
		updateGameInfos = updateGameInfos,
		getUniverseIdForPlaceId = getUniverseIdForPlaceId,
		fetchableFields = fetchableFields,
		applyVoteChange = applyVoteChange,
		clear = if FFlagLuaAppInExperienceDetailsPrompt then dataResolver.clear else clear,
		dispose = if FFlagLuaAppInExperienceDetailsPrompt then dataResolver.dispose else dispose,
	}
end

return createGameInfoStore