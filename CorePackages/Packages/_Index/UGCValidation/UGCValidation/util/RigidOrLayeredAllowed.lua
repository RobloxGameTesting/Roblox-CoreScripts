local Package = script.Parent.Parent

local Constants = require(Package.Constants)

local getFStringUGCLCAllowedAssetTypeIds = require(Package.flags.getFStringUGCLCAllowedAssetTypeIds)

local RigidOrLayeredAllowed = {}

function RigidOrLayeredAllowed.isRigidAccessoryAllowed(key): boolean
	local entry = Constants.ASSET_TYPE_INFO[key]
	if entry == nil then
		return false
	end

	return entry.rigidAllowed == true
end

function RigidOrLayeredAllowed.isLayeredClothingAllowed(p): boolean
	return table.find(string.split(getFStringUGCLCAllowedAssetTypeIds(), ","), tostring(p.Value)) ~= nil
end

return RigidOrLayeredAllowed