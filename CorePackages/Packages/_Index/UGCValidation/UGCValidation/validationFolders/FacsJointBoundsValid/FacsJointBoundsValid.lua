local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getFIntFacsJointMaximumDistRatioDirect = require(Package.flags.getFIntFacsJointMaximumDistRatioDirect)
local getFIntFacsJointMaximumDistRatioAccumulated = require(Package.flags.getFIntFacsJointMaximumDistRatioAccumulated)

local getEngineFeatureEngineUGCValidateFACSJointTransformsWithinBounds = require(Package.flags.getEngineFeatureEngineUGCValidateFACSJointTransformsWithinBounds)

local FacsJointBoundsValid = {}

FacsJointBoundsValid.categories = { ValidationEnums.UploadCategory.DYNAMIC_HEAD }
FacsJointBoundsValid.prereqTests = { ValidationEnums.ValidationModule.DynamicHeadFacsPresent }
FacsJointBoundsValid.requiredData = { ValidationEnums.SharedDataMember.renderMeshesData }
FacsJointBoundsValid.expectedFailures = {}

function FacsJointBoundsValid.run(call, p)
	if not getEngineFeatureEngineUGCValidateFACSJointTransformsWithinBounds() then
		return
	end

	local head = p.renderMeshesData.Head

	local success, result = pcall(function()
		return UGCValidationService:GetMaximalJointDistancesWithinFacs(head.editable)
	end)

	if not success then
		call:fail(ErrorSourceStrings.Keys.DynHead_JointBoundsCheckFailed)
		return
	end

	local v, actionName, v2, jointName = unpack(result)
	if getFIntFacsJointMaximumDistRatioDirect() / 100 < v then
		call:fail(ErrorSourceStrings.Keys.DynHead_JointDirectExceeded, { actionName = actionName })
	end

	if getFIntFacsJointMaximumDistRatioAccumulated() / 100 < v2 then
		call:fail(ErrorSourceStrings.Keys.DynHead_JointAccumulatedExceeded, {
			jointName = jointName,
		})
	end
end

return FacsJointBoundsValid