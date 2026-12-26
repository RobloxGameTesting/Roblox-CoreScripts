local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent
local Cryo = require(parent.Cryo)
local Categories = require(script.Parent.Parent.Enums.Categories)
local Types = require(script.Parent.Parent.Types)
local Constants = require(script.Parent.Parent.Constants)
local BodyAssetTypes = Constants.BodyAssetTypes

local function getAssetTypesByCategory(p, items)
	local assetTypeSet = {}
	local assetTypes = {}

	if p == Categories.Body then
		assetTypes = Cryo.List.map(BodyAssetTypes, function(bodyAssetType)
			return tostring(bodyAssetType.Value)
		end)
	end

	for _, item in items do
		assetTypes = Cryo.List.join(
			assetTypes or {},
			Cryo.List.map(
				Cryo.List.filter(item.assetTypes, function(assetType): boolean
					if not assetTypeSet[assetType] then
						assetTypeSet[assetType] = true
						return true
					end
					return false
				end),
				function(p)
					return tostring(p.Value)
				end
			)
		)
	end

	if Cryo.List.find(assetTypes, tostring(Enum.AssetType.RightShoeAccessory.Value)) then
		table.insert(assetTypes, tostring(Enum.AssetType.LeftShoeAccessory.Value))
	end

	return assetTypes
end

return getAssetTypesByCategory