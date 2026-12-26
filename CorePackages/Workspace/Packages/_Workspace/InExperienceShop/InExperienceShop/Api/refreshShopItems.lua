local InExperienceShop = script:FindFirstAncestor("InExperienceShop")

local Types = require(InExperienceShop.Types)
local multiGetProductInfo = require(script.Parent.multiGetProductInfo)
local shopItemMapping = require(script.Parent.shopItemMapping)

local makeRequestKey = shopItemMapping.makeRequestKey
local toShopItem = shopItemMapping.toShopItem

local function infoTypeForShopItemType(itemType) -- 2 equivalent calls inferred from this helper
	if itemType == "Product" then
		return Enum.InfoType.Product
	elseif itemType == "GamePass" then
		return Enum.InfoType.GamePass
	end
	return nil
end

local function buildRequestsFromSections(list)
	local requestsFromSections = {}
	local requestKeySet = {}
	for _, item in ipairs(list) do
		for _, item2 in ipairs(item.items) do
			local infoType = infoTypeForShopItemType(item2.itemType) -- inferred equivalent call
			if infoType == nil then
				continue
			end
			local id = tonumber(item2.id)
			if id == nil then
				continue
			end
			local requestKey = makeRequestKey(id, infoType)
			if requestKeySet[requestKey] then
				continue
			end
			requestKeySet[requestKey] = true
			table.insert(requestsFromSections, {
				id = id,
				infoType = infoType,
			})
		end
	end
	return requestsFromSections
end

local function appendFailedItemRequests(list, list2)
	local requestKeySet = {}
	for _, item in ipairs(list) do
		requestKeySet[makeRequestKey(item.id, item.infoType)] = true
	end
	for _, item in ipairs(list2) do
		local requestKey = makeRequestKey(item.id, item.infoType)
		if requestKeySet[requestKey] then
			continue
		end
		requestKeySet[requestKey] = true
		table.insert(list, {
			id = item.id,
			infoType = item.infoType,
		})
	end
	return list
end

local function insertRecoveredItemsIntoSections(list, list2, list3)
	local dict = {}
	for _, item in ipairs(list2) do
		dict[makeRequestKey(item.request.id, item.request.infoType)] = item
	end

	local dict2 = {}
	local result = {}
	for _, item in ipairs(list3) do
		local result2 = dict[makeRequestKey(item.id, item.infoType)]
		if result2 == nil or not result2.ok then
			table.insert(result, item)
		else
			local list4 = dict2[item.sectionId]
			if list4 == nil then
				list4 = {}
				dict2[item.sectionId] = list4
			end

			local shopItem = toShopItem(result2.value, item.itemType, item.id)
			shopItem.originalIndex = item.originalIndex
			table.insert(list4, shopItem)
		end
	end
	local result2 = table.create(#list)
	for i, item in ipairs(list) do
		local list4 = dict2[item.id]
		if list4 == nil then
			result2[i] = item
		else
			table.sort(list4, function(a, b)
				return (a.originalIndex or 0) < (b.originalIndex or 0)
			end)

			local items = table.create(#item.items + #list4)
			local i2, i3 = 1, 1
			while i2 <= #item.items or i3 <= #list4 do
				local item2 = item.items[i2]
				local item3 = list4[i3]
				if item3 == nil then
					table.insert(items, item2)
					i2 += 1
				elseif item2 == nil then
					table.insert(items, item3)
					i3 += 1
				elseif (item2.originalIndex or 0) <= (item3.originalIndex or 0) then
					table.insert(items, item2)
					i2 += 1
				else
					table.insert(items, item3)
					i3 += 1
				end
			end
			result2[i] = {
				id = item.id,
				name = item.name,
				items = items,
				categoryType = item.categoryType,
				stableCategoryId = item.stableCategoryId,
				categoryGroup = item.categoryGroup,
				paymentSessionId = item.paymentSessionId,
				bonusJwt = item.bonusJwt,
				robuxPackages = item.robuxPackages,
			}
		end
	end
	return result2, result
end

local function refreshShopItemFromProductInfo(data, value)
	local shopItem = toShopItem(value, data.itemType, tonumber(data.id))
	return {
		id = data.id,
		itemType = data.itemType,
		isOwned = data.isOwned,
		creator = shopItem.creator or data.creator,
		universeId = data.universeId,

		originalIndex = data.originalIndex,
		name = shopItem.name,
		thumbnail = shopItem.thumbnail,
		price = shopItem.price,
		userBasePriceInRobux = shopItem.userBasePriceInRobux,
		description = shopItem.description,
		updated = shopItem.updated,
	}
end

local function mergeProductInfoIntoSections(list, list2)
	local dict = {}
	for _, item in ipairs(list2) do
		dict[makeRequestKey(item.request.id, item.request.infoType)] = item
	end

	local result = table.create(#list)
	for i, item in ipairs(list) do
		local items
		for j, item2 in ipairs(item.items) do
			local infoTypeForShopItemType2 = infoTypeForShopItemType(item2.itemType) -- inferred equivalent call
			local id = tonumber(item2.id)
			local result2
			if infoTypeForShopItemType2 ~= nil and id ~= nil then
				result2 = dict[makeRequestKey(id, infoTypeForShopItemType2)]
			end
			if result2 ~= nil and result2.ok then
				if items == nil then
					items = table.create(#item.items)
					for k = 1, j - 1 do
						items[k] = item.items[k]
					end
				end
				items[j] = refreshShopItemFromProductInfo(item2, result2.value)
			elseif items ~= nil then
				items[j] = item2
			end
		end

		if items == nil then
			result[i] = item
		else
			result[i] = {
				id = item.id,
				name = item.name,
				items = items,
				categoryType = item.categoryType,
				stableCategoryId = item.stableCategoryId,
				categoryGroup = item.categoryGroup,
				paymentSessionId = item.paymentSessionId,
				bonusJwt = item.bonusJwt,
				robuxPackages = item.robuxPackages,
			}
		end
	end
	return result
end

return {
	infoTypeForShopItemType = infoTypeForShopItemType,
	buildRequestsFromSections = buildRequestsFromSections,
	appendFailedItemRequests = appendFailedItemRequests,
	refreshShopItemFromProductInfo = refreshShopItemFromProductInfo,
	mergeProductInfoIntoSections = mergeProductInfoIntoSections,
	insertRecoveredItemsIntoSections = insertRecoveredItemsIntoSections,
}