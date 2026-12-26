local parent = script.Parent

local Constants = require(parent.Constants)
local ValidationRulesUtil = require(parent.util.ValidationRulesUtil)

local flags = parent.flags
local getEngineUGCValidateAssetTextureLimits = require(flags.getEngineUGCValidateAssetTextureLimits)
local ConstantsInterface = {}

function ConstantsInterface.isBodyPart(key)
	return Constants.ASSET_TYPE_INFO[key] and Constants.ASSET_TYPE_INFO[key].isBodyPart
end

function ConstantsInterface.isMakeupAsset(assetType): boolean
	return assetType == Enum.AssetType.LipMakeup
		or assetType == Enum.AssetType.EyeMakeup
		or assetType == Enum.AssetType.FaceMakeup
end

function ConstantsInterface.getBodyPartAssets()
	local bodyPartAssets = {}
	for bodyPartAsset, v in Constants.ASSET_TYPE_INFO do
		if v.isBodyPart then
			table.insert(bodyPartAssets, bodyPartAsset)
		end
	end
	return bodyPartAssets
end

function ConstantsInterface.getRigAttachmentToParent(key, key2: string)
	if not key then
		key = Constants.UGC_BODY_PART_NAMES_TO_ASSET_TYPE[key2]
	end

	if key then
		local entry = Constants.ASSET_TYPE_INFO[key]
		if not entry.isBodyPart then
			return ""
		end
		return entry.subParts[key2].rigAttachmentToParent.name
	end
	return ""
end

function ConstantsInterface.getAttachments(key, key2: string)
	if not key then
		key = Constants.UGC_BODY_PART_NAMES_TO_ASSET_TYPE[key2]
	end

	local subPart
	if key then
		local entry = Constants.ASSET_TYPE_INFO[key]
		if not entry.isBodyPart then
			return {}
		end
		subPart = entry.subParts[key2]
	end
	local result = {}
	if subPart then
		table.insert(result, subPart.rigAttachmentToParent.name)

		for k in subPart.otherAttachments do
			table.insert(result, k)
		end
	end
	return result
end

function ConstantsInterface.getTextureLimit(key, instance, kind: string)
	if not getEngineUGCValidateAssetTextureLimits() then
		return Constants.MAX_TEXTURE_SIZE
	end

	if not key then
		return Constants.MAX_TEXTURE_SIZE
	end

	local assetTextureLimit = ValidationRulesUtil:getRules().TextureRules.AssetTextureLimits[key]
	if not assetTextureLimit then
		return Constants.MAX_TEXTURE_SIZE
	end

	if instance:IsA("SpecialMesh") and kind == "TextureId" then
		return assetTextureLimit.ColorMapSize
	end

	if instance:IsA("MeshPart") and kind == "TextureID" then
		return assetTextureLimit.ColorMapSize
	end

	local isDecal = instance:IsA("Decal")
	if instance:IsA("SurfaceAppearance") or isDecal then
		if kind == "ColorMap" then
			return assetTextureLimit.ColorMapSize
		elseif kind == "MetalnessMap" then
			return assetTextureLimit.MetalnessMapSize
		elseif kind == "NormalMap" then
			return assetTextureLimit.NormalMapSize
		elseif kind == "RoughnessMap" then
			return assetTextureLimit.RoughnessMapSize
		end
	end

	return Constants.MAX_TEXTURE_SIZE
end

return ConstantsInterface