local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local DataHydration = require(parent.DataHydration)
local MomentsTypes = require(parent.MomentsTypes)
local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)
local MomentsGetMomentsStore = require(parent.DataHydration.MomentsGetMomentsStore)

local FFlagAppChatMomentShareCardEdgeCases = require(AppChat.Flags.FFlagAppChatMomentShareCardEdgeCases)

local result = require(AppChat.Logger):new(script.Name)

local MomentStatus = MomentsTypes.Enums.MomentStatus
local ShareLinkTargetIdType = MomentsTypes.Enums.ShareLinkTargetIdType

local function createMomentDetailsStore(options)
	local options2 = options or {}

	local function createResolver(p)
		local dataCache = DataHydration.createDataCache(options2.ttlSeconds, options2.failedTtlSeconds)
		return DataHydration.createDataResolver({
			cache = dataCache,
			supportsMultiGet = true,
			queueProcessDelaySec = 0,
			replaceItems = true,
			logError = function(message)
				result:warning(`Error resolving Moment details: {tostring(message)}`)
			end,
			fetchFn = function(items)
				local keys = {}
				for key in items do
					table.insert(keys, key)
				end

				local momentsGetMomentsStore = MomentsGetMomentsStore(false)
				local moments = momentsGetMomentsStore.getMomentsByIds(keys, p)
				return moments:andThen(function(p2)
					local momentsById = {}
					for _, moment in p2.moments do
						local flag = moment.isModerated ~= true and moment.status ~= MomentStatus.Deleted
						if FFlagAppChatMomentShareCardEdgeCases or flag then
							local id
							if p == ShareLinkTargetIdType.FeedItemId then
								id = moment.recommendationMetadata.feedItemId
							else
								id = moment.momentId
							end
							if id ~= nil and items[id] ~= nil then
								momentsById[id] = moment
							end
						end
					end
					return momentsById
				end)
			end,
		})
	end

	local resolver = createResolver(nil)
	local resolver2 = createResolver(ShareLinkTargetIdType.FeedItemId)

	local function getResolver(p) -- 3 equivalent calls inferred from this helper
		if p == ShareLinkTargetIdType.FeedItemId then
			return resolver2
		end
		return resolver
	end

	local function getCachedMomentDetails(p: string, p2)
		return getResolver(p2).getCachedItem(p) -- inferred equivalent call
	end

	local function fetchMomentDetails(p: string, p2)
		return getResolver(p2).fetchItem(p) -- inferred equivalent call
	end

	local function getAndFetchMomentDetails(p: string, p2)
		return getResolver(p2).getAndFetchItem(p) -- inferred equivalent call
	end

	local function clear()
		resolver.clear()
		resolver2.clear()
	end

	local function dispose()
		resolver.dispose()
		resolver2.dispose()
	end

	return {
		getCachedMomentDetails = getCachedMomentDetails,
		fetchMomentDetails = fetchMomentDetails,
		getAndFetchMomentDetails = getAndFetchMomentDetails,
		clear = clear,
		dispose = dispose,
	}
end

return createMomentDetailsStore