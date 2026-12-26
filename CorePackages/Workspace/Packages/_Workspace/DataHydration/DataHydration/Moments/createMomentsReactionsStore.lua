local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local Promise = require(parent.Promise)
local MomentsTypes = require(parent.MomentsTypes)
local MomentsStoreTypes = require(script.Parent.MomentsStoreTypes)
local requestsReactToFeedItem = require(script.Parent.Requests.reactToFeedItem)
local reactToFeedItemV2_2 = require(script.Parent.Requests.reactToFeedItemV2)
local createMomentsEmojiSetsStore = require(script.Parent.createMomentsEmojiSetsStore)
local FFlagMomentsEmojiSetsApi = require(script.Parent.FFlagMomentsEmojiSetsApi)
local FFlagMomentsComments = require(parent.SharedFlags).FFlagMomentsComments

local function createMomentsReactionsStore(options)
	local options2 = options or {}

	local function reactToFeedItem(p)
		return HttpClient.asPromise(requestsReactToFeedItem(p, options2.network))
	end

	local function reactToFeedItemV2(p)
		return HttpClient.asPromise(reactToFeedItemV2_2(p, options2.network)):catch(function(err)
			warn(`[Moments] Failed to react to feed item (v2): {tostring(err)}`)
			return Promise.reject(err)
		end)
	end

	if FFlagMomentsEmojiSetsApi or FFlagMomentsComments then
		local momentsEmojiSetsStore = createMomentsEmojiSetsStore(options2)
		local state = {
			reactToFeedItem = reactToFeedItem,
			getAndFetchEmojiSets = momentsEmojiSetsStore.getAndFetchEmojiSets,
		}
		if FFlagMomentsComments then
			state.getCachedEmojiCatalog = momentsEmojiSetsStore.getCachedEmojiCatalog
		end
		if FFlagMomentsEmojiSetsApi then
			state.reactToFeedItemV2 = reactToFeedItemV2

			state.getEmojis = momentsEmojiSetsStore.getEmojis
		end
		return state
	end

	return { reactToFeedItem = reactToFeedItem }
end

return createMomentsReactionsStore