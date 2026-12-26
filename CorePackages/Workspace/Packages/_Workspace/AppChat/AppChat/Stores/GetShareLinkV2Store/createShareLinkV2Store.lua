local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local DataHydration = require(parent.DataHydration)
local HttpClient = require(parent.HttpClient)

local classifyShareLinkV2 = require(AppChat.Components.ChatConversation.Utils.RobloxUrlUtils.classifyShareLinkV2)
local FFlagAppChatGenericShareLinkCard = require(AppChat.Flags.FFlagAppChatGenericShareLinkCard)
local result = require(AppChat.Logger):new(script.Name)
local fetchResolvedShareLink = require(script.Parent.Requests.fetchResolvedShareLink)

local function createShareLinkV2Store(options)
	local options2 = options or {}

	local dataCache = DataHydration.createDataCache(options2.ttlSeconds, options2.failedTtlSeconds)
	local dataResolver = DataHydration.createDataResolver({
		cache = dataCache,
		supportsMultiGet = false,
		replaceItems = true,
		logError = function(message)
			result:warning(`Error resolving share link v2: {tostring(message)}`)
		end,
		fetchFn = function(p: string)
			return HttpClient.asPromise(fetchResolvedShareLink(p, options2.network))
				:andThen(classifyShareLinkV2)
		end,
	})

	local set = {}

	return {
		getCachedClassification = dataResolver.getCachedItem,
		fetchClassification = dataResolver.fetchItem,
		getAndFetchClassification = dataResolver.getAndFetchItem,
		claimFirstRenderLog = function(key: string): boolean
			if set[key] then
				return false
			end
			set[key] = true
			return true
		end,
		clear = if FFlagAppChatGenericShareLinkCard
			then function()
				table.clear(set)
				dataResolver.clear()
			end
			else dataResolver.clear,
		dispose = dataResolver.dispose,
	}
end

return createShareLinkV2Store