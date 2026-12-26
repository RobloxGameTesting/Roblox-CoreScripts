local UGCValidationService = game:GetService("UGCValidationService")
local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local R15plusUtils = require(Package.util.R15plusUtils)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local Constants = require(Package.Constants)
local FacsNotDrivingSchema = {}

FacsNotDrivingSchema.fflag = require(Package.flags.getFFlagUGCValidationEnableR15plusSkinning)
FacsNotDrivingSchema.categories = { ValidationEnums.UploadCategory.DYNAMIC_HEAD }
FacsNotDrivingSchema.requiredData = { ValidationEnums.SharedDataMember.renderMeshesData }

function FacsNotDrivingSchema.run(call, p)
	local jointNameWhitelist = R15plusUtils.getJointNameWhitelist()
	local head = p.renderMeshesData.Head
	local jointNames = { UGCValidationService:GetFacsDrivenJointNamesFromEditableMesh(head.editable) }
	for _, jointName in jointNames do
		if jointNameWhitelist[jointName] or Constants.ALLOWED_SKINNING_TRANSFER_JOINT_NAMES[jointName] then
			call:fail(ErrorSourceStrings.Keys.UnallowedFacsJoints, { jointName = jointName })
		end
	end
end

return FacsNotDrivingSchema