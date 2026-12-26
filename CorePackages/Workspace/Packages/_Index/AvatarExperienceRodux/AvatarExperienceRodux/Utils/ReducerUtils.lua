local AvatarExperienceRodux = script:FindFirstAncestor("AvatarExperienceRodux")
local parent = AvatarExperienceRodux.Parent

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local Constants = AvatarExperienceCommon.Constants

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXCatalogMakeupSupport = AvatarExperienceFlags.FFlagAXCatalogMakeupSupport

local Constants2 = require(script.Parent.Parent.Constants)
local AssetTypeToAssetCategory = Constants2.AssetTypeToAssetCategory

local BodyColors = require(script.Parent.Parent.Types.BodyColors)
local OutfitTryOn = require(script.Parent.Parent.Types.OutfitTryOn)

local LOOK_TYPE = Constants.LOOK_TYPE

local ReducerUtils = {}

function ReducerUtils.filterTryOns(items, p)
	local result = {}
	local foundItem
	for k, item in items do
		local entry = AssetTypeToAssetCategory[p.itemSubType]
		local flag = not entry or AssetTypeToAssetCategory[item.itemSubType] ~= entry
		if item.itemSubType ~= p.itemSubType and flag then
			result[k] = item
		else
			foundItem = item
		end
	end

	return result, foundItem
end

function ReducerUtils.convertDefaultBodyColorRanges(ranges)
	local defaultBodyColorRanges = {}
	for _, range in ranges do
		local defaultBodyColorRange = {}
		defaultBodyColorRange.rangeId = range[1]:ToHex()
		defaultBodyColorRange.range = range
		table.insert(defaultBodyColorRanges, defaultBodyColorRange)
	end
	return defaultBodyColorRanges
end

function ReducerUtils.generateTryOnItemIdKey(p: string, p2, p3)
	if p3 ~= nil and (p3 == LOOK_TYPE.Avatar or FFlagAXCatalogMakeupSupport and p3 == LOOK_TYPE.Makeup) then
		return tostring(p) .. "-" .. p2
	end

	return p
end

function ReducerUtils.generateRecommendedItemsKey(a: string?, b: string?): string
	return (b or "") .. "-" .. (a or "")
end

return ReducerUtils