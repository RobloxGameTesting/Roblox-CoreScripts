local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local Constants = require(Package.Constants)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local CreateExpectedSchema = require(Package.util.CreateExpectedSchema)
local validateInstanceTreeAgainstSchema = require(Package.util.validateInstanceTreeAgainstSchema)

local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getEngineFeatureEngineUGCValidateInstanceTreesEquivalent = require(Package.flags.getEngineFeatureEngineUGCValidateInstanceTreesEquivalent)
local shouldValidateR15LegacyDuplicate = require(Package.util.shouldValidateR15LegacyDuplicate)
local ExpectedRootSchema = {}

ExpectedRootSchema.categories = Constants.AllUploadCategories
ExpectedRootSchema.requiredData = {
	ValidationEnums.SharedDataMember.entrypointInput,
	ValidationEnums.SharedDataMember.rootInstance,
	ValidationEnums.SharedDataMember.uploadCategory,
	ValidationEnums.SharedDataMember.uploadEnum,
	ValidationEnums.SharedDataMember.consumerConfig,
}

function ExpectedRootSchema.run(call, data)
	local rootInstance = data.rootInstance
	local uploadCategory = data.uploadCategory
	local uploadEnum = data.uploadEnum

	if rootInstance == nil then
		call:fail(ErrorSourceStrings.Keys.SelectionCountNotOne)
		return
	end

	local schema

	if uploadEnum.bundleType then
		if uploadEnum.bundleType == Enum.BundleType.Animations then
			schema = CreateExpectedSchema.generateAnimationPackBundleSchema()
		else
			local entrypointInput = data.entrypointInput
			schema = CreateExpectedSchema.generateBundleSchema(entrypointInput)
		end
	else
		schema = CreateExpectedSchema.generateAssetSchema(uploadCategory, uploadEnum.assetType, rootInstance)
	end

	validateInstanceTreeAgainstSchema(rootInstance, schema, call)

	if getEngineFeatureEngineUGCValidateInstanceTreesEquivalent() and shouldValidateR15LegacyDuplicate(data) then
		if data.r15LegacyDuplicateRoot == nil then
			call:fail(ErrorSourceStrings.Keys.FolderStructureMismatch)
		else
			call:setReportingRoot(data.r15LegacyDuplicateRoot)
			validateInstanceTreeAgainstSchema(data.r15LegacyDuplicateRoot, schema, call)
			call:setReportingRoot(rootInstance)
		end
	end
end

return ExpectedRootSchema