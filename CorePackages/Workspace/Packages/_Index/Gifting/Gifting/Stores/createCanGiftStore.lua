local HttpService = game:GetService("HttpService")

local Gifting = script:FindFirstAncestor("Gifting")
local parent = Gifting.Parent

local DataHydration = require(parent.DataHydration)
local Promise = require(parent.Promise)
local createDataCache = DataHydration.createDataCache
local createDataResolver = DataHydration.createDataResolver

local CanGiftResponseModel = require(Gifting.Models.CanGiftResponseModel)
local FindRecipientsResponseModel = require(Gifting.Models.FindRecipientsResponseModel)
local GiftModelUtils = require(Gifting.Models.GiftModelUtils)
local postCanGift = require(Gifting.WebApi.postCanGift)
local postFindRecipients = require(Gifting.WebApi.postFindRecipients)
local itemGiftabilityCacheKey = require(Gifting.Stores.itemGiftabilityCacheKey)
local Types = require(Gifting.Types)

local DataStatus = DataHydration.DataStatus
local buildItemGiftabilityKey = itemGiftabilityCacheKey.buildItemGiftabilityKey
local parseItemGiftabilityKey = itemGiftabilityCacheKey.parseItemGiftabilityKey

local function buildRecipientsKey(options): string
	local itemGiftabilityKeys = {}
	for _, item in options.items do
		table.insert(itemGiftabilityKeys, buildItemGiftabilityKey(item))
	end
	local value = { itemGiftabilityKeys, options.searchTerm or "", options.cursor or "" }
	return HttpService:JSONEncode(value)
end

local function createCanGiftStore(data)
	local postCanGift2 = if data and data.postCanGift then data.postCanGift else postCanGift
	local postFindRecipients2 = if data and data.postFindRecipients then data.postFindRecipients else postFindRecipients

	local network = if data then data.network else nil

	local dataCache = createDataCache(45)

	local dataCache2 = createDataCache(45)
	local dataResolver = createDataResolver({
		cache = dataCache2,
		replaceItems = true,
		requestBatchSize = 20,
		queueProcessDelaySec = 0,

		fetchFn = function(items)
			local items2 = {}
			for k in items do
				local itemGiftabilityKey = parseItemGiftabilityKey(k)
				if itemGiftabilityKey ~= nil then
					table.insert(items2, itemGiftabilityKey)
				end
			end

			return postCanGift2({ items = items2 }, network)
				:andThen(function(data)
					dataCache.replaceItem("sender", {
						eligibility = data.eligibility,
						requiredActions = data.requiredActions,
					})

					local result = {}
					for _, item in data.items do
						result[buildItemGiftabilityKey(item.item)] = item
					end
					return result
				end)
				:catch(function(err)
					local item = dataCache.getItem("sender")
					if item.status(false) ~= DataStatus.Ready then
						dataCache.markItemsAsFailed({ "sender" })
					end
					return Promise.reject(err)
				end)
		end,
	})

	local function isValidItem(p) -- 2 equivalent calls inferred from this helper
		return p ~= nil and GiftModelUtils.nonEmptyString(p.itemId)
	end

	local function invalidItemResult() -- 2 equivalent calls inferred from this helper
		local item = dataCache2.getItem("invalid")
		dataCache2.markItemsAsFailed({ "invalid" })
		return item
	end

	local dict = {}

	local dataResolver2 = createDataResolver({
		cache = createDataCache(45, 0),
		supportsMultiGet = false,
		replaceItems = true,

		fetchFn = function(key: string)
			local entry = dict[key]
			return postFindRecipients2({
				items = entry.items,
				searchTerm = if entry.searchTerm ~= "" then entry.searchTerm else nil,
				limit = 25,
				cursor = entry.cursor,
			}, network)
		end,
	})

	local function recipientsKeyFor(options) -- 1 equivalent call inferred from this helper
		local recipientsKey = buildRecipientsKey(options)
		dict[recipientsKey] = options
		return recipientsKey
	end

	return {
		getSenderEligibility = function()
			local item = dataCache.getItem("sender")
			return item
		end,
		getAndFetchItemGiftability = function(p)
			if not isValidItem(p) then -- inferred equivalent call
				return invalidItemResult() -- inferred equivalent call
			end

			local fetchItem = dataResolver.getAndFetchItem(buildItemGiftabilityKey(p))
			return fetchItem
		end,
		getAndFetchItemGiftabilities = function(items)
			local itemGiftabilityKeys = {}
			local flag = false
			for _, item in items do
				if isValidItem(item) then -- inferred equivalent call
					table.insert(itemGiftabilityKeys, buildItemGiftabilityKey(item))
				else
					flag = true
				end
			end

			local fetchItems = dataResolver.getAndFetchItems(itemGiftabilityKeys)
			if flag then
				fetchItems.invalid = invalidItemResult() -- inferred equivalent call
			end
			return fetchItems
		end,
		getAndFetchRecipients = function(options)
			local fetchItem = dataResolver2.getAndFetchItem(recipientsKeyFor(options)) -- inferred equivalent call
			return fetchItem
		end,
		clear = function()
			dataCache.clear()
			dataResolver.clear()
			dict = {}
			dataResolver2.clear()
		end,
		dispose = function()
			dataCache.dispose()
			dataResolver.dispose()
			dict = {}
			dataResolver2.dispose()
		end,
	}
end

return createCanGiftStore