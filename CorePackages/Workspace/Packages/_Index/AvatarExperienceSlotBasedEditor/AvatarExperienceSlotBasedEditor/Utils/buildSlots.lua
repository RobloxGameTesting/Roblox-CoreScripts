local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent
local Types = require(script.Parent.Parent.Types)
local SlotType = require(script.Parent.Parent.Enums.SlotType)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagEnableSlotsHeadShapeThumbnail = AvatarExperienceFlags.FFlagEnableSlotsHeadShapeThumbnail

local function buildSlotSubcategory(data, thumbnailUrl: string?, currentAssetType) -- 4 equivalent calls inferred from this helper
	return {
		nameTranslationKey = data.nameTranslationKey,
		icon = data.icon,
		thumbnailUrl = thumbnailUrl,
		assetTypes = data.assetTypes,
		editorSubcategory = data.editorSubcategory,
		eligibleSubcategories = data.eligibleSubcategories,
		currentAssetType = currentAssetType,
		hide = data.hide,
		deselectable = data.deselectable,
	}
end

local function buildLayeredSlotSubcategory(item, text: string?, assetType, layerIndex: number) -- 2 equivalent calls inferred from this helper
	local slotSubcategory = buildSlotSubcategory(item, text, assetType) -- inferred equivalent call
	slotSubcategory.slotType = SlotType.LayeredSlot
	slotSubcategory.layerLimit = item.layerLimit
	slotSubcategory.layerIndex = layerIndex

	return slotSubcategory
end

local function getHeadShapeFromEquippedAssets(dict) -- 1 equivalent call inferred from this helper
	local entry = dict[tostring(Enum.AvatarAssetType.DynamicHead.Value)]
	if entry then
		for _, v in entry do
			if v.headShape == "Default" then
				return nil
			end
			return v.headShape
		end
	end
	return nil
end

local function getClassicFaceOrDynamicHeadThumbnail(dict, flag: boolean): string?
	local key
	if flag then
		key = tostring(Enum.AvatarAssetType.DynamicHead.Value)
	else
		key = tostring(Enum.AvatarAssetType.Face.Value)
	end

	local entry = dict[key]
	if entry then
		for k, _ in entry do
			return `rbxthumb://type=Asset&id={k}&w=150&h=150`
		end
	end
	return nil
end

local function buildSlots(items, dict)
	local slotSubcategories = {}
	local flag = false
	local flag2 = false

	for _, item in items do
		if item.slotType == SlotType.LayeredSlot then
			local layerLimit = item.layerLimit

			for i = 0, layerLimit - 1 do
				local found = false
				for _, assetType in item.assetTypes do
					local entry = dict[tostring(assetType.Value)]
					if entry ~= nil and next(entry) then
						for k, v in entry do
							if v.order == i then
								table.insert(
									slotSubcategories,
									buildLayeredSlotSubcategory( -- inferred equivalent call
										item,
										`rbxthumb://type=Asset&id={k}&w=150&h=150`,
										assetType,
										i
									)
								)

								found = true
								break
							end
						end
					end
				end

				if not found then
					table.insert(slotSubcategories, buildLayeredSlotSubcategory(item, nil, nil, i)) -- inferred equivalent call
				end
			end
		else
			local assetTypes = item.assetTypes
			local flag3 = false

			for _, assetType in assetTypes do
				local entry = dict[tostring(assetType.Value)]
				if entry == nil or not next(entry) then
					continue
				end
				if assetType == Enum.AvatarAssetType.Face then
					flag2 = true
				else
					if assetType == Enum.AvatarAssetType.DynamicHead then
						flag = true
					end

					for k, _ in entry do
						local text = `rbxthumb://type=Asset&id={k}&w=150&h=150`
						if flag and FFlagEnableSlotsHeadShapeThumbnail then
							local headShape = getHeadShapeFromEquippedAssets(dict) -- inferred equivalent call
							if headShape then
								text = `rbxthumb://type=Asset&id={k}&headshape={headShape}&w=150&h=150`
							end
						end
						table.insert(slotSubcategories, buildSlotSubcategory(item, text, assetType)) -- inferred equivalent call
						flag3 = true
					end
				end
			end

			for _, assetType in assetTypes do
				if assetType ~= Enum.AvatarAssetType.Face or not flag and not flag2 then
					continue
				end
				table.insert(
					slotSubcategories,
					buildSlotSubcategory(item, getClassicFaceOrDynamicHeadThumbnail(dict, flag), assetType) -- inferred equivalent call
				)

				flag3 = true
			end

			if not flag3 then
				table.insert(slotSubcategories, buildSlotSubcategory(item)) -- inferred equivalent call
			end
		end
	end
	return slotSubcategories
end

return buildSlots