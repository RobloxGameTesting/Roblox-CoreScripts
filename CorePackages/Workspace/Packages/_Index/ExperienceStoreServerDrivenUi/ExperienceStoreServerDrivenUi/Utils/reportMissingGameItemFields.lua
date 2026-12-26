local ExperienceStoreServerDrivenUi = script:FindFirstAncestor("ExperienceStoreServerDrivenUi")
local parent = ExperienceStoreServerDrivenUi.Parent

local DataHydration = require(parent.DataHydration)

local GameItemDetailsMissingFieldCounter = require(ExperienceStoreServerDrivenUi.Events.GameItemDetailsMissingFieldCounter)
local GameItemType = require(ExperienceStoreServerDrivenUi.Utils.GameItemType)
local logCounter = require(ExperienceStoreServerDrivenUi.Utils.logCounter)

local function getRequiredFields(p, p2)
	local hydration_data = p2.hydration_data
	if hydration_data == nil then
		return nil
	end

	if p.itemType == GameItemType.GamePass then
		local gamePass = hydration_data.gamePass
		local v = if gamePass then gamePass[p.itemId] else nil
		if v == nil then
			return nil
		end
		local list = {
			{ name = "displayName", value = v.displayName },
			{ name = "displayIconImageAssetId", value = v.displayIconImageAssetId },
		}
		if v.isPurchasable then
			table.insert(list, { name = "price", value = v.price })
		end
		return list
	elseif p.itemType == GameItemType.DeveloperProduct then
		local gameDeveloperProduct = hydration_data.gameDeveloperProduct
		local v = if gameDeveloperProduct then gameDeveloperProduct[p.itemId] else nil
		if v == nil then
			return nil
		end
		local list = {
			{ name = "name", value = v.name },
			{ name = "imageAssetId", value = v.imageAssetId },
		}
		if v.isPurchasable then
			table.insert(list, { name = "priceInRobux", value = v.priceInRobux })
		end
		return list
	end
	local gameSubscription = hydration_data.gameSubscription
	local v = if gameSubscription then gameSubscription[p.itemId] else nil
	if v == nil then
		return nil
	end
	return {
		{ name = "name", value = v.name },
		{ name = "imageAssetId", value = v.imageAssetId },
		{ name = "priceDisplay", value = v.priceDisplay },
	}
end

local function isMissing(kind): boolean -- 1 equivalent call inferred from this helper
	return kind == nil or kind == "" or kind == 0 or kind == "0"
end

local function logMissingField(itemType: string, field: string) -- 2 equivalent calls inferred from this helper
	logCounter(GameItemDetailsMissingFieldCounter, 1, { itemType = itemType, field = field })
end

local function reportMissingGameItemFields(p, p2)
	if p2 == nil then
		return
	end

	local requiredFields = getRequiredFields(p, p2)
	if requiredFields == nil then
		logMissingField(p.itemType, "item") -- inferred equivalent call
	else
		for _, requiredField in requiredFields do
			if isMissing(requiredField.value) then -- inferred equivalent call
				logMissingField(p.itemType, requiredField.name) -- inferred equivalent call
			end
		end
	end
end

return reportMissingGameItemFields