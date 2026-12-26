local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent
local Dash = require(parent.Dash)

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)

local fetchGameIcons = require(script.Parent.fetchGameIcons)
local GameIconStoreTypes = require(script.Parent.GameIconStoreTypes)
local GameIconSize = require(script.Parent.GameIconSize)
local GameIconConstants = require(script.Parent.GameIconConstants)
local sizeString = GameIconConstants.sizeString

local FIntGameIconSmallSizePx = GameIconConstants.FIntGameIconSmallSizePx
local FIntGameIconLargeSizePx = GameIconConstants.FIntGameIconLargeSizePx

local function toId(p): string -- 3 equivalent calls inferred from this helper
	return tostring(p)
end

local function toIds(items) -- 3 equivalent calls inferred from this helper
	local texts = {}
	for _, item in items do
		table.insert(texts, tostring(item))
	end
	return texts
end

local function createResolver(size: string)
	local dataCache = createDataCache()
	local dataResolver = createDataResolver({
		cache = dataCache,
		queueProcessDelaySec = 0,
		requestBatchSize = 100,
		fetchFn = function(p)
			local keys = Dash.keys(p)
			return fetchGameIcons(keys, size):andThen(function(items)
				local result = {}

				for _, item in items do
					if type(item) == "table" and type(item.targetId) == "number" and item.state ~= "Pending" then
						local targetId = tostring(item.targetId)
						result[targetId] = {
							universeId = targetId,
							state = item.state,
							url = item.imageUrl,
							size = size,
						}
					end
				end

				return result
			end)
		end,
	})
	return dataCache, dataResolver
end

local function createGameIconStore()
	local resolver, dataResolver = createResolver(sizeString(FIntGameIconSmallSizePx))
	local resolver2, dataResolver2 = createResolver(sizeString(FIntGameIconLargeSizePx))

	local function resolverFor(p) -- 6 equivalent calls inferred from this helper
		if p == GameIconSize.Large then
			return dataResolver2
		end
		return dataResolver
	end

	local function cacheFor(p) -- 1 equivalent call inferred from this helper
		if p == GameIconSize.Large then
			return resolver2
		end
		return resolver
	end

	return {
		fetchGameIcon = function(p, p2)
			return resolverFor(p2).fetchItem(toId(p)) -- inferred equivalent call
		end,
		fetchGameIcons = function(items, p)
			return resolverFor(p).fetchItems(toIds(items)) -- inferred equivalent call
		end,
		getGameIcon = function(p, p2)
			return resolverFor(p2).getCachedItem(toId(p)) -- inferred equivalent call
		end,
		getGameIcons = function(items, p)
			return resolverFor(p).getCachedItems(toIds(items)) -- inferred equivalent call
		end,
		getAndFetchGameIcon = function(p, p2, p3)
			return resolverFor(p2).getAndFetchItem(toId(p), p3) -- inferred equivalent call
		end,
		getAndFetchGameIcons = function(items, p, p2)
			return resolverFor(p).getAndFetchItems(toIds(items), p2) -- inferred equivalent call
		end,

		updateGameIcons = function(p, p2)
			cacheFor(p2).updateItems(p) -- inferred equivalent call
		end,

		clear = function()
			dataResolver.clear()
			dataResolver2.clear()
		end,
		dispose = function()
			dataResolver.dispose()
			dataResolver2.dispose()
		end,
	}
end

return createGameIconStore