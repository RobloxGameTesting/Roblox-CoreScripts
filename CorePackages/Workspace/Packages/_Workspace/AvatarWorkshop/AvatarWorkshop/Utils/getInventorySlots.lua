local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local Foundation = require(parent.Foundation)

local AvatarStateTypes = require(AvatarWorkshop.Stores.AvatarStateTypes)
local InventoryPagesData = require(AvatarWorkshop.Constants.InventoryPagesData)
local InventorySlotsData = require(AvatarWorkshop.Constants.InventorySlotsData)
local ItemSlotCard = require(AvatarWorkshop.Components.ItemSlots.ItemSlotCard)
local BodyPartColors = require(script.Parent.BodyPartColors)
local getEquippedAssetIdsOfTypes = require(script.Parent.getEquippedAssetIdsOfTypes)

local IconName = Foundation.Enums.IconName

local CirclePlus = IconName.CirclePlus

local function getSlotAssetIds(key: string, p)
	local inventorySlotsData = InventorySlotsData[key]
	local inventoryPagesData = InventoryPagesData[key]
	local assetTypes = inventorySlotsData and inventorySlotsData.equippedAssetTypes
		or inventoryPagesData and inventoryPagesData.assetTypes
	if assetTypes == nil then
		return {}
	end

	local result = {}

	for _, equippedAssetIdsOfType in getEquippedAssetIdsOfTypes(p, assetTypes) do
		local number = tonumber(equippedAssetIdsOfType)
		if number then
			table.insert(result, number)
		end
	end
	return result
end

local function getInventorySlots(key: string, p)
	local inventorySlotsData = InventorySlotsData[key]
	local placeholderIcon = if inventorySlotsData then inventorySlotsData.placeholderIcon else CirclePlus
	local v = { slotType = "Asset", content = { placeholderIcon = placeholderIcon } }

	if p == nil then
		return { v }
	end

	if inventorySlotsData and inventorySlotsData.showsBody then
		local humanoidDescription = p.humanoidDescription
		return {
			{
				slotType = "Body",
				content = {
					head = humanoidDescription.Head,
					torso = humanoidDescription.Torso,
					rightArm = humanoidDescription.RightArm,
					leftArm = humanoidDescription.LeftArm,
					rightLeg = humanoidDescription.RightLeg,
					leftLeg = humanoidDescription.LeftLeg,
				},
			},
		}
	end

	if inventorySlotsData and inventorySlotsData.showsSkinColors then
		return {
			{
				slotType = "SkinColor",
				content = { skinColors = BodyPartColors.getColors(p.humanoidDescription) },
			},
		}
	end

	local slotAssetIds = getSlotAssetIds(key, p)
	if #slotAssetIds == 0 then
		return { v }
	end
	local result = {}
	for _, assetId in slotAssetIds do
		table.insert(result, { slotType = "Asset", content = { assetId = assetId, placeholderIcon = placeholderIcon } })
	end
	return result
end

return getInventorySlots