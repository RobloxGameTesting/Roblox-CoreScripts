local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local AXCommon = require(parent.AXCommon)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local Cryo = require(parent.Cryo)
local Constants = AXCommon.Constants
local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum
local ASSET_TYPE_TO_ACCESSORY_TYPE = Constants.ASSET_TYPE_TO_ACCESSORY_TYPE
local ASSET_TYPE_NAME_TO_ID_STRING = Constants.ASSET_TYPE_NAME_TO_ID_STRING
local ASSET_TYPE_ID_STRING_TO_HUMANOID_DESCRIPTION_PROP = Constants.ASSET_TYPE_ID_STRING_TO_HUMANOID_DESCRIPTION_PROP
local LAYERED_CLOTHING_ORDER = Constants.LAYERED_CLOTHING_ORDER
local LAYERED_ASSET_TYPES = Constants.LAYERED_ASSET_TYPES
local BODY_BUNDLE_TYPE_ID = Constants.BODY_BUNDLE_TYPE_ID
local SHOES_BUNDLE_TYPE_ID = Constants.SHOES_BUNDLE_TYPE_ID
local DYNAMIC_HEAD_BUNDLE_TYPE_ID = Constants.DYNAMIC_HEAD_BUNDLE_TYPE_ID

local Types = require(AvatarExperienceInspectAndBuy.Types)

local function fn(kind: string, id: string) -- 2 equivalent calls inferred from this helper
	local assetId = tonumber(id) or 0

	return {
		AssetId = assetId,
		Order = LAYERED_CLOTHING_ORDER[kind],
		AccessoryType = ASSET_TYPE_TO_ACCESSORY_TYPE[kind],
		IsLayered = LAYERED_ASSET_TYPES[kind] ~= nil,
	}
end

local function fn2(accessories, accessoryTypes) -- 1 equivalent call inferred from this helper
	return Cryo.List.filter(accessories, function(accessory): boolean
		for _, accessoryType in accessoryTypes do
			if accessory.AccessoryType == accessoryType then
				return false
			end
		end
		return true
	end)
end

local function fn3(assetsInBundle, items)
	local result = {}

	for _, item in assetsInBundle do
		local assetType = item.assetType
		local id = item.id

		if not assetType or not id then
			continue
		end
		local entry = ASSET_TYPE_TO_ACCESSORY_TYPE[assetType]

		local flag = true
		if items then
			flag = false
			for _, item2 in items do
				if entry == item2 then
					flag = true
					break
				end
			end
		end

		if flag and entry then
			table.insert(result, fn(assetType, id)) -- inferred equivalent call
		end
	end

	return result
end

local function fn4(object, items)
	local accessories = object:GetAccessories(true)

	local accessoryTypes = {}
	for _, item in items do
		table.insert(accessoryTypes, item.AccessoryType)
	end
	local result = fn2(accessories, accessoryTypes) -- inferred equivalent call
	local joined = Cryo.List.join(result, items)

	object:SetAccessories(joined, true)
end

local function applyTryOnItemToHumanoidDescription(data, object)
	if
		data.itemType == ItemTypeEnum.Asset
		and (
			ASSET_TYPE_TO_ACCESSORY_TYPE[data.itemSubType]
			or ASSET_TYPE_ID_STRING_TO_HUMANOID_DESCRIPTION_PROP[data.itemSubType]
		)
	then
		local itemSubType = data.itemSubType
		local itemId = data.itemId
		local key = ASSET_TYPE_ID_STRING_TO_HUMANOID_DESCRIPTION_PROP[itemSubType]

		if
			itemId
			and itemSubType ~= ASSET_TYPE_NAME_TO_ID_STRING.Gear
			and ASSET_TYPE_TO_ACCESSORY_TYPE[itemSubType]
		then
			local items = { fn(itemSubType, itemId) } -- inferred equivalent call
			fn4(object, items)
		elseif key and itemId then
			object[key] = itemId
		end
	end

	if data.itemType == ItemTypeEnum.Bundle and data.assetsInBundle and data.itemSubType == BODY_BUNDLE_TYPE_ID then
		local result = fn3(data.assetsInBundle, { Enum.AccessoryType.Hair })
		if #result > 0 then
			fn4(object, result)
		end

		for _, v in data.assetsInBundle do
			local assetType = v.assetType
			if not assetType then
				continue
			end

			local key = ASSET_TYPE_ID_STRING_TO_HUMANOID_DESCRIPTION_PROP[assetType]

			if ASSET_TYPE_TO_ACCESSORY_TYPE[assetType] ~= Enum.AccessoryType.Hair and key and v.id then
				object[key] = v.id
			end
		end
	end

	if data.itemSubType == SHOES_BUNDLE_TYPE_ID and data.assetsInBundle then
		local result = fn3(data.assetsInBundle, { Enum.AccessoryType.LeftShoe, Enum.AccessoryType.RightShoe })

		if #result > 0 then
			fn4(object, result)
		end
	end

	if data.itemSubType == DYNAMIC_HEAD_BUNDLE_TYPE_ID and data.assetsInBundle then
		for _, v in data.assetsInBundle do
			local assetType = v.assetType
			local id = v.id
			if assetType then
				local key = ASSET_TYPE_ID_STRING_TO_HUMANOID_DESCRIPTION_PROP[assetType]
				if key and id then
					object[key] = id
				end
			end
		end
	end
end

return applyTryOnItemToHumanoidDescription