local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local Promise = require(parent.Promise)
local MomentsTypes = require(parent.MomentsTypes)
local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local MomentsStoreTypes = require(script.Parent.MomentsStoreTypes)
local getEmojiSets = require(script.Parent.Requests.getEmojiSets)
local decodeEmojiSets = require(script.Parent.Util.decodeEmojiSets)
local resolveMomentsEmojiCatalog = require(script.Parent.Util.resolveMomentsEmojiCatalog)
local validateMomentsEmojiCatalog = require(script.Parent.Util.validateMomentsEmojiCatalog)

local function shouldRefreshCachedEmojiSets(p): boolean
	return p == nil
end

local function createMomentsEmojiSetsStore(options)
	local options2 = options or {}
	local dataResolver = createDataResolver({
		cache = createDataCache(),
		supportsMultiGet = false,
		replaceItems = true,

		fetchFn = function(_: string, _)
			return HttpClient.asPromise(getEmojiSets(options2.network))
				:andThen(function(p)
					if not validateMomentsEmojiCatalog.isValidCachedGetEmojiSetsResponse(p) then
						return Promise.reject("Moments emoji-api returned an invalid or empty catalog")
					end
					return p
				end)
		end,
	})

	local function getAndFetchEmojiSets()
		return dataResolver.getAndFetchItem("emoji-sets", shouldRefreshCachedEmojiSets)
	end

	local function getEmojis(p)
		local data = dataResolver.getCachedItem("emoji-sets").data(p)
		return resolveMomentsEmojiCatalog.resolveMomentsEmojiCatalog(data).emojis
	end

	local function getCachedEmojiCatalog(p)
		local cachedItem = dataResolver.getCachedItem("emoji-sets")
		local data = cachedItem.data(p)
		if validateMomentsEmojiCatalog.isValidCachedGetEmojiSetsResponse(data) then
			return {
				emojis = decodeEmojiSets.flattenEmojis(data),
				source = "cache",
				status = cachedItem.status(p),
			}
		end
		return {
			emojis = {},
			source = "unavailable",
			status = cachedItem.status(p),
		}
	end

	local function dispose()
		dataResolver.dispose()
	end

	return {
		getAndFetchEmojiSets = getAndFetchEmojiSets,
		getEmojis = getEmojis,
		getCachedEmojiCatalog = getCachedEmojiCatalog,
		dispose = dispose,
	}
end

return createMomentsEmojiSetsStore