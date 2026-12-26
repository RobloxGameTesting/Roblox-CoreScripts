local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Promise = require(parent.Promise)
local SharedFlags = require(parent.SharedFlags)
local Constants = require(InExperienceShop.Constants)
local Types = require(InExperienceShop.Types)
local FFlagEnableInExperienceShop = SharedFlags.FFlagEnableInExperienceShop
local FFlagEnableBonusJwtInShop = SharedFlags.FFlagEnableBonusJwtInShop
local multiGetProductInfo = require(script.Parent.multiGetProductInfo)
local parseGamePassTrialAvailabilities = require(script.Parent.parseGamePassTrialAvailabilities)
local shopItemMapping = require(script.Parent.shopItemMapping)
local robuxWidgetMapping = require(script.Parent.robuxWidgetMapping)
local hydrateRobuxBonusItems = require(script.Parent.hydrateRobuxBonusItems)
local toRobuxPackageItem = robuxWidgetMapping.toRobuxPackageItem
local appendBonusItemRequests = hydrateRobuxBonusItems.appendBonusItemRequests
local mergeBonusItemDetailsIntoSections = hydrateRobuxBonusItems.mergeBonusItemDetailsIntoSections
local makeRequestKey = shopItemMapping.makeRequestKey
local toShopItem = shopItemMapping.toShopItem
local logCounter = require(InExperienceShop.Internal.logCounter)
local ProductInfoFailedItemsCounter = require(InExperienceShop.Events.ProductInfoFailedItemsCounter)

local FFlagEnableExperienceShopGlobalIcon = require(InExperienceShop.Flags.FFlagEnableExperienceShopGlobalIcon)
local FFlagIdentifyTopPicksByCategoryType = require(InExperienceShop.Flags.FFlagIdentifyTopPicksByCategoryType)
local FFlagParseStableCategoryId = require(InExperienceShop.Flags.FFlagParseStableCategoryId)
local FFlagLuaAppEnableGamePassFreeTrials = require(InExperienceShop.Flags.FFlagLuaAppEnableGamePassFreeTrials)

local name = game:DefineFastString("FreeTrialTopBarChipSettingName", "FreeTrialTopBarChip")

local function isNotificationSettingEnabled(isEnabled) -- 1 equivalent call inferred from this helper
	if typeof(isEnabled) == "boolean" then
		return isEnabled
	end
	if typeof(isEnabled) == "string" then
		return isEnabled == "true"
	end
	return false
end

local function readFreeTrialTopBarChipFromNotificationSettings(data)
	local notificationSettings = data.notificationSettings
	if notificationSettings == nil then
		return false
	end
	for _, notificationSetting in ipairs(notificationSettings) do
		if notificationSetting.name == name then
			return isNotificationSettingEnabled(notificationSetting.isEnabled) -- inferred equivalent call
		end
	end
	return false
end

local v = {
	id = Constants.HOME_CATEGORY_ID,
	name = "CommonUI.Features.Label.Home",
}

local function buildShopDataFromWidgets(data, callback)
	local list = { v }
	local entriesByCategoryIndex = {}
	local list2 = {}

	local list3 = {}

	local categoryIndexSet = {}

	local gamePassTrialAvailabilities
	if FFlagLuaAppEnableGamePassFreeTrials and typeof(data.gamePassTrialAvailabilities) == "table" then
		gamePassTrialAvailabilities = parseGamePassTrialAvailabilities(data.gamePassTrialAvailabilities)
	end

	for _, category in ipairs(data.categories) do
		if Constants.BLACKLISTED_CATEGORY_NAMES[string.lower(category.name)] then
			continue
		end

		local id = tostring(category.id)
		table.insert(list, {
			id = id,
			name = category.name,
		})

		local categoryIndex = #entriesByCategoryIndex + 1
		local entry = {
			id = id,
			name = category.name,
			items = {},
		}
		local metadata = category.metadata
		if FFlagIdentifyTopPicksByCategoryType and metadata ~= nil and metadata.categoryType ~= nil then
			entry.categoryType = metadata.categoryType
		end
		if FFlagParseStableCategoryId and metadata ~= nil and metadata.categoryId ~= nil then
			entry.stableCategoryId = metadata.categoryId
		end
		if FFlagParseStableCategoryId and metadata ~= nil and metadata.categoryGroup ~= nil then
			entry.categoryGroup = metadata.categoryGroup
		end
		if FFlagEnableInExperienceShop and metadata ~= nil and metadata.paymentSessionId ~= nil then
			entry.paymentSessionId = metadata.paymentSessionId
		end
		if FFlagEnableBonusJwtInShop and metadata ~= nil and metadata.bonusJwt ~= nil then
			entry.bonusJwt = metadata.bonusJwt
		end
		entriesByCategoryIndex[categoryIndex] = entry

		local sectionItemIndex = 0

		for _, item in ipairs(category.items) do
			local kind = item.type
			local infoType, itemType

			if kind == "Product" then
				infoType = Enum.InfoType.Product
				itemType = kind
			elseif kind == "GamePass" then
				infoType = Enum.InfoType.GamePass
				itemType = kind
			elseif kind == "Robux" and FFlagEnableInExperienceShop then
				local robuxPackageItem = toRobuxPackageItem(item)
				if robuxPackageItem == nil then
					continue
				end
				if entry.robuxPackages == nil then
					entry.robuxPackages = {}
				end
				local robuxPackages = entry.robuxPackages

				if #robuxPackages == 0 then
					robuxPackageItem.isPrimaryRobuxPackage = true
				end
				table.insert(robuxPackages, robuxPackageItem)
				continue
			else
				continue
			end

			sectionItemIndex += 1
			categoryIndexSet[categoryIndex] = true
			table.insert(list2, {
				id = item.id,
				infoType = infoType,
			})
			table.insert(list3, {
				categoryIndex = categoryIndex,
				sectionId = id,
				itemType = itemType,
				sectionItemIndex = sectionItemIndex,
			})
		end
	end

	local function filterOutput(list4)
		local result = {}
		local idSet = {}
		for i, item in ipairs(list4) do
			if categoryIndexSet[i] or item.robuxPackages ~= nil and #item.robuxPackages > 0 then
				table.insert(result, item)
				idSet[item.id] = true
			end
		end
		local result2 = {}
		for _, item in ipairs(list) do
			if item.id == Constants.HOME_CATEGORY_ID or idSet[item.id] then
				table.insert(result2, item)
			end
		end
		return result2, result
	end

	if callback == nil then
		local failedItems = table.create(#list2)
		for i, item in ipairs(list2) do
			local item2 = list3[i]
			failedItems[i] = {
				id = item.id,
				infoType = item.infoType,
				itemType = item2.itemType,
				sectionId = item2.sectionId,
				originalIndex = item2.sectionItemIndex,
			}
		end
		local categories, sections = filterOutput(entriesByCategoryIndex)
		return Promise.resolve({
			categories = categories,
			sections = sections,
			failedItems = failedItems,
			metadata = if FFlagEnableExperienceShopGlobalIcon then data.metadata else nil,
			notificationFreeTrialTopBarChip = readFreeTrialTopBarChipFromNotificationSettings(data),
			gamePassTrialAvailabilities = gamePassTrialAvailabilities,
		})
	end

	local len = #list2
	if FFlagEnableInExperienceShop then
		appendBonusItemRequests(list2, entriesByCategoryIndex)
	end

	return callback(list2):andThen(function(list)
		local dict = {}
		for _, item in ipairs(list) do
			dict[makeRequestKey(item.request.id, item.request.infoType)] = item
		end

		local failedItems = {}

		for i = 1, len do
			local item = list2[i]

			local item2 = list3[i]
			local result = dict[makeRequestKey(item.id, item.infoType)]
			if result == nil or not result.ok then
				table.insert(failedItems, {
					id = item.id,
					infoType = item.infoType,
					itemType = item2.itemType,
					sectionId = item2.sectionId,
					originalIndex = item2.sectionItemIndex,
				})
			else
				local entry = entriesByCategoryIndex[item2.categoryIndex]

				local shopItem = toShopItem(result.value, item2.itemType, item.id)
				shopItem.originalIndex = item2.sectionItemIndex
				table.insert(entry.items, shopItem)
			end
		end

		if #failedItems > 0 then
			logCounter(ProductInfoFailedItemsCounter, #failedItems)
		end

		local currentEntries = entriesByCategoryIndex
		if FFlagEnableInExperienceShop then
			currentEntries = mergeBonusItemDetailsIntoSections(entriesByCategoryIndex, list)
		end

		local categories, sections = filterOutput(currentEntries)
		return {
			categories = categories,
			sections = sections,
			failedItems = failedItems,
			metadata = if FFlagEnableExperienceShopGlobalIcon then data.metadata else nil,
			notificationFreeTrialTopBarChip = readFreeTrialTopBarChipFromNotificationSettings(data),
			gamePassTrialAvailabilities = gamePassTrialAvailabilities,
		}
	end)
end

return buildShopDataFromWidgets