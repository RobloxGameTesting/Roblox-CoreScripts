local Package = script.Parent.Parent.Parent
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local FetchEditables = require(Package.validationSystem.dataFetchModules.FetchEditables)
local FetchCurveAnimations = require(Package.validationSystem.dataFetchModules.FetchCurveAnimations)
local FetchCurveAnimComputedFrames = require(Package.validationSystem.dataFetchModules.FetchCurveAnimComputedFrames)
local FetchContentIds = require(Package.validationSystem.dataFetchModules.FetchContentIds)
local FetchHSRAssets = require(Package.validationSystem.dataFetchModules.FetchHSRAssets)
local FetchCurveAnimBoneData = require(Package.validationSystem.dataFetchModules.FetchCurveAnimBoneData)
local FetchFullBodyPartsMetrics = require(Package.validationSystem.dataFetchModules.FetchFullBodyPartsMetrics)
local Types = require(Package.util.Types)
local SharedDataMember = ValidationEnums.SharedDataMember

local getFFlagUGCValidationAllowFullVaas = require(Package.flags.getFFlagUGCValidationAllowFullVaas)
local getFFlagUGCValidateHeadAboveTorso = require(Package.flags.getFFlagUGCValidateHeadAboveTorso)
local resetPhysicsData = require(Package.util.resetPhysicsData)

local list = {
	SharedDataMember.renderMeshesData,
	SharedDataMember.innerCagesData,
	SharedDataMember.outerCagesData,
	SharedDataMember.meshTextures,
}

local FetchAllDesiredData = {}
FetchAllDesiredData.DATA_FETCH_FAILURE = {}

function FetchAllDesiredData.storeDesiredData(self, dict)
	local rootInstance = self.rootInstance
	local preloadedEditableMeshes = self.consumerConfig.preloadedEditableMeshes or {}
	local preloadedEditableImages = self.consumerConfig.preloadedEditableImages or {}

	if
		not getFFlagUGCValidationAllowFullVaas()
		and self.consumerConfig.consumerEnv ~= ValidationEnums.ConsumerEnv.IEC
	then
		local isBackend = self.consumerConfig.consumerEnv == ValidationEnums.ConsumerEnv.Backend
		pcall(resetPhysicsData, { rootInstance }, { isServer = isBackend, bypassFlags = {} })
	end

	local flag = self.consumerConfig.consumerEnv == ValidationEnums.ConsumerEnv.IEC
	for _, item in list do
		if dict[item] then
			local success, result = pcall(function()
				return (FetchEditables.getDatas(
					rootInstance,
					item,
					flag,
					preloadedEditableMeshes,
					preloadedEditableImages
				))
			end)

			if success and result then
				self[item] = result
			else
				self[item] = FetchAllDesiredData.DATA_FETCH_FAILURE
			end
		end
	end

	local v
	if dict[SharedDataMember.curveAnimations] then
		local data
		data, v = FetchCurveAnimations.getData(rootInstance, self.consumerConfig)
		self.curveAnimations = data or FetchAllDesiredData.DATA_FETCH_FAILURE
	end

	if dict[SharedDataMember.curveAnimComputedFrames] then
		if self.curveAnimations and self.curveAnimations ~= FetchAllDesiredData.DATA_FETCH_FAILURE then
			local data = FetchCurveAnimComputedFrames.getData(self.curveAnimations, v)
			self.curveAnimComputedFrames = data or FetchAllDesiredData.DATA_FETCH_FAILURE
		else
			self.curveAnimComputedFrames = FetchAllDesiredData.DATA_FETCH_FAILURE
		end
	end

	if dict[SharedDataMember.contentIds] then
		self.contentIds = FetchContentIds.getData(self)
	end

	if dict[SharedDataMember.hsrAssets] then
		local data = FetchHSRAssets.getData(rootInstance, self.consumerConfig)
		self.hsrAssets = data or FetchAllDesiredData.DATA_FETCH_FAILURE
	end

	if dict[SharedDataMember.curveAnimBoneData] then
		local data = FetchCurveAnimBoneData.getData(self[SharedDataMember.curveAnimations])
		self[SharedDataMember.curveAnimBoneData] = data
	end

	if getFFlagUGCValidateHeadAboveTorso() and dict[SharedDataMember.fullBodyPartsMetrics] then
		if
			self.uploadCategory == ValidationEnums.UploadCategory.FULL_BODY
			and self.renderMeshesData
			and self.renderMeshesData ~= FetchAllDesiredData.DATA_FETCH_FAILURE
		then
			local success, result = pcall(FetchFullBodyPartsMetrics.getData, self)
			if success and result then
				self.fullBodyPartsMetrics = result
			else
				self.fullBodyPartsMetrics = {}
			end
		else
			self.fullBodyPartsMetrics = {}
		end
	end
end

return FetchAllDesiredData