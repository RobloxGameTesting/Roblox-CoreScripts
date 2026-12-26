local Package = script.Parent.Parent

local Analytics = require(Package.Analytics)
local Constants = require(Package.Constants)
local ConstantsInterface = require(Package.ConstantsInterface)

local Types = require(Package.util.Types)
local FailureReasonsAccumulator = require(Package.util.FailureReasonsAccumulator)
local validateWithSchema = require(Package.util.validateWithSchema)

local validateSingleInstance = require(Package.validation.validateSingleInstance)

local createDynamicHeadMeshPartSchema = require(Package.util.createDynamicHeadMeshPartSchema)
local createLimbsAndTorsoSchema = require(Package.util.createLimbsAndTorsoSchema)
local resetPhysicsData = require(Package.util.resetPhysicsData)
local ParseContentIds = require(Package.util.ParseContentIds)
local R15plusUtils = require(Package.util.R15plusUtils)
local getFFlagDebugAllowHRDUploadOnBundleBackend = require(Package.flags.getFFlagDebugAllowHRDUploadOnBundleBackend)

local function getInstance(allSelectedInstances, name: string) -- 2 equivalent calls inferred from this helper
	for _, allSelectedInstance in allSelectedInstances do
		if allSelectedInstance.Name == name then
			return allSelectedInstance
		end
	end
	return nil
end

local function validateAllAssetsWithSchema(fullBodyData, items, data): boolean
	for _, item in fullBodyData do
		if Enum.AssetType.DynamicHead == item.assetTypeEnum then
			local result = validateSingleInstance(item.allSelectedInstances, data)
			if not result then
				return false
			end
			local result2 = validateWithSchema(
				createDynamicHeadMeshPartSchema(data),
				item.allSelectedInstances[1],
				data
			)
			if not result2.success then
				return false
			end
		else
			for _, item2 in items do
				local instance = getInstance(item.allSelectedInstances, item2) -- inferred equivalent call
				if not instance then
					return false
				end
				local result = validateWithSchema(
					createLimbsAndTorsoSchema(item.assetTypeEnum, item2, data),
					instance,
					data
				)
				if not result.success then
					return false
				end
			end
		end
	end
	return true
end

local function validateCorrectAssetTypesExist(fullBodyData): boolean
	local assetTypeEnumSet = {}
	local len = #ConstantsInterface.getBodyPartAssets()

	local count = 0
	for _, item in fullBodyData do
		if not ConstantsInterface.isBodyPart(item.assetTypeEnum) then
			return false
		end
		if assetTypeEnumSet[item.assetTypeEnum] then
			return false
		end
		assetTypeEnumSet[item.assetTypeEnum] = true
		count += 1
	end
	return count == len
end

local function createAllBodyPartsTable(name: string, fullBodyData)
	local allBodyPartsTable = {}
	for _, item in fullBodyData do
		if Enum.AssetType.DynamicHead == item.assetTypeEnum then
			allBodyPartsTable[item.allSelectedInstances[1].Name] = item.allSelectedInstances[1]
		else
			local instance = getInstance(item.allSelectedInstances, name) -- inferred equivalent call
			for _, child in instance:GetChildren() do
				allBodyPartsTable[child.Name] = child
			end
		end
	end
	return allBodyPartsTable
end

local function validateMeshIds(fullBodyData, data)
	local v = {
		MeshPart = { "MeshId" },
	}

	local v2 = {
		MeshPart = { MeshId = true },
	}
	for _, item in fullBodyData do
		for _, allSelectedInstance in item.allSelectedInstances do
			local v3 = {}
			local v4 = {}

			local parsed = ParseContentIds.parseWithErrorCheck(
				v4,
				v3,
				allSelectedInstance,
				v,
				v2,
				data
			)
			if not parsed then
				Analytics.reportFailure(Analytics.ErrorType.validateFullBody_MeshIdsMissing, nil, data)

				return
					false,
					{ "Unable to run full body validation due to previous errors detected while processing individual body parts" }
			end
		end
	end
	return true
end

local function validateInstanceHierarchy(fullBodyData, list, data)
	local isServer = if data then data.isServer else nil
	if not validateCorrectAssetTypesExist(fullBodyData) then
		Analytics.reportFailure(Analytics.ErrorType.validateFullBody_IncorrectAssetTypeSet, nil, data)
		if isServer then
			error("Full body check did not receive the correct set of body part Asset Types (i.e. Head, Torso, LeftArm, RightArm, LeftLeg, RightLeg). Make sure the body model is valid and try again.")
		end
		return
			false,
			{ "Full body check did not receive the correct set of body part Asset Types (i.e. Head, Torso, LeftArm, RightArm, LeftLeg, RightLeg). Make sure the body model is valid and try again." }
	end

	if not validateAllAssetsWithSchema(fullBodyData, list, data) then
		Analytics.reportFailure(Analytics.ErrorType.validateFullBody_InstancesMissing, nil, data)

		return
			false,
			{ "Unable to run full body validation due to previous errors detected while processing individual body parts." }
	end

	local success, result = validateMeshIds(fullBodyData, data)
	if not success then
		return false, result
	end

	return true
end

local function resetAllPhysicsData(data)
	local fullBodyData = data.fullBodyData

	for _, v in fullBodyData do
		local success, result = resetPhysicsData(v.allSelectedInstances, data)
		if not success then
			return false, { result }
		end
	end

	return true
end

local function validateFullBody(data)
	assert(data.fullBodyData ~= nil, "fullBodyData required in validationContext for validateFullBody")
	local fullBodyData = data.fullBodyData
	local requireAllFolders = data.requireAllFolders
	if getFFlagDebugAllowHRDUploadOnBundleBackend() then
		R15plusUtils.setIsBackendBundleUpload(data.isBackendBundleUpload == true)
	end

	local list = { Constants.FOLDER_NAMES.R15ArtistIntent }
	if requireAllFolders then
		table.insert(list, Constants.FOLDER_NAMES.R15Fixed)
	end

	local success, result = validateInstanceHierarchy(fullBodyData, list, data)
	if not success then
		if getFFlagDebugAllowHRDUploadOnBundleBackend() then
			R15plusUtils.setIsBackendBundleUpload(false)
		end
		return false, result
	end

	local success2, result2 = resetAllPhysicsData(data)
	if not success2 then
		if getFFlagDebugAllowHRDUploadOnBundleBackend() then
			R15plusUtils.setIsBackendBundleUpload(false)
		end
		return false, result2
	end

	local failureReasonsAccumulator = FailureReasonsAccumulator.new()

	for _, name in list do
		local allBodyPartsTable = createAllBodyPartsTable(name, fullBodyData)
		assert(allBodyPartsTable)
	end

	if getFFlagDebugAllowHRDUploadOnBundleBackend() then
		R15plusUtils.setIsBackendBundleUpload(false)
	end

	return failureReasonsAccumulator:getFinalResults()
end

return validateFullBody