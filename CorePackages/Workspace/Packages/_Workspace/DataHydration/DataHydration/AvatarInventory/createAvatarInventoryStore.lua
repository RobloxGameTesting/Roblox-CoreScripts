local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)

local createDataCache = require(DataHydration.createDataCache)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local DataHydrationUtils = require(DataHydration.DataHydrationUtils)

local fetchAvatarInventoryPage = require(script.Parent.fetchAvatarInventoryPage)
local AvatarInventoryStoreTypes = require(script.Parent.AvatarInventoryStoreTypes)

local getLocalPlayerUserId = DataHydrationUtils.getLocalPlayerUserId

local function createAvatarInventoryStore(options)
	local options2 = options or {}
	local v = { network = options2.network, baseUrl = options2.baseUrl }

	local dataCache = createDataCache()
	local dataCache2 = createDataCache()

	local count = 0

	local function storePage(list)
		local result = table.create(#list)
		local byItemId = {}
		local byItemId2 = {}
		for _, item in list do
			if item.itemId == nil then
				continue
			end
			local itemId = tostring(item.itemId)
			local itemType = item.itemCategory and item.itemCategory.itemType
			if itemType == Enum.AvatarItemType.Asset.Value then
				byItemId[itemId] = item
				table.insert(result, { itemType = "Asset", itemId = itemId })
			elseif itemType == Enum.AvatarItemType.Bundle.Value then
				byItemId2[itemId] = item
				table.insert(result, { itemType = "Outfit", itemId = itemId })
			end
		end

		dataCache.replaceItems(byItemId)
		dataCache2.replaceItems(byItemId2)
		return result
	end

	local function fetchPage(p, p2: string?)
		local localPlayerUserId = getLocalPlayerUserId()
		local thisCount = count
		return fetchAvatarInventoryPage(p, p2, v):andThen(function(p)
			if thisCount ~= count or localPlayerUserId ~= getLocalPlayerUserId() then
				error("AvatarInventory: dropped a page fetched before the store was reset")
			end
			return {
				items = storePage(p.items),
				nextPageToken = p.nextPageToken,
			}
		end)
	end

	return {
		fetchPage = fetchPage,
		getAsset = function(p: string)
			local item = dataCache.getItem(p)
			return item
		end,
		getOutfit = function(p: string)
			local item = dataCache2.getItem(p)
			return item
		end,
		clear = function()
			count += 1
			dataCache.clear()
			dataCache2.clear()
		end,
		dispose = function()
			count += 1
			dataCache.dispose()
			dataCache2.dispose()
		end,
	}
end

return createAvatarInventoryStore