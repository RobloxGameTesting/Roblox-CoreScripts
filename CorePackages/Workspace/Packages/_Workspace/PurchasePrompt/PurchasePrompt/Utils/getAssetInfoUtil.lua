local Package = script.Parent.Parent
local isCreatorStoreAssetType = require(Package.Utils.isCreatorStoreAssetType)
local Promise = require(Package.Promise)

local GetAssetInfoUtil = {}

function GetAssetInfoUtil.isAssetValid(data): boolean
	if isCreatorStoreAssetType(data.type) and not (data.id and data.type and data.typeId and data.creator) then
		return false
	end

	return true
end

function GetAssetInfoUtil.fromAsset(data)
	local v = {}

	v.id = data.id
	v.type = data.type
	v.typeId = data.typeId
	v.creator = data.creator
	v.description = data.description
	v.isPublicDomainEnabled = data.isPublicDomainEnabled
	v.name = data.name

	return v
end

return GetAssetInfoUtil