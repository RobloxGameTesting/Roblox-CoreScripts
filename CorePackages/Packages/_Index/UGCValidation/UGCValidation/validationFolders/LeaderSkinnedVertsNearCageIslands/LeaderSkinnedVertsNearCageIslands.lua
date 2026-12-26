local UGCValidationService = game:GetService("UGCValidationService")
local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local EyelashCageUVReferenceValues = require(Package.EyelashCageUVReferenceValues)

local getFIntUGCValidationLeaderVertsNearCageIslandsDistance = require(Package.flags.getFIntUGCValidationLeaderVertsNearCageIslandsDistance)
local LeaderSkinnedVertsNearCageIslands = {}

LeaderSkinnedVertsNearCageIslands.fflag = require(Package.flags.getEngineFeatureEngineUGCValidateLeaderVertsNearCageIslands)
LeaderSkinnedVertsNearCageIslands.categories = {
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
}
LeaderSkinnedVertsNearCageIslands.requiredData = {
	ValidationEnums.SharedDataMember.renderMeshesData,
	ValidationEnums.SharedDataMember.innerCagesData,
}

local v = getFIntUGCValidationLeaderVertsNearCageIslandsDistance() / 10000

function LeaderSkinnedVertsNearCageIslands.run(call, data)
	if data.uploadEnum.assetType ~= Enum.AssetType.EyelashAccessory then
		return
	end

	local handle = data.renderMeshesData.Handle
	local innerCagesDataHandle = data.innerCagesData.Handle

	if handle == nil or innerCagesDataHandle == nil then
		error("Schema should have ensured data exists for handle")
	end

	local result = UGCValidationService:ValidateLeaderSkinnedVertsNearCageIslands(
		handle.editable,
		innerCagesDataHandle.editable,
		EyelashCageUVReferenceValues,
		innerCagesDataHandle.origin,
		v
	)

	if not result then
		call:fail(ErrorSourceStrings.Keys.LeaderVertsNearCageIslands)
	end
end

return LeaderSkinnedVertsNearCageIslands