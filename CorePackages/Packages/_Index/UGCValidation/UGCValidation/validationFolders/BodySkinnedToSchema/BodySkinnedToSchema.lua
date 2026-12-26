local UGCValidationService = game:GetService("UGCValidationService")
local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local R15plusUtils = require(Package.util.R15plusUtils)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local BodySkinnedToSchema = {}

BodySkinnedToSchema.fflag = require(Package.flags.getFFlagUGCValidationEnableR15plusSkinning)
BodySkinnedToSchema.categories = { ValidationEnums.UploadCategory.TORSO_AND_LIMBS }
BodySkinnedToSchema.requiredData = { ValidationEnums.SharedDataMember.renderMeshesData }

function BodySkinnedToSchema.run(call, p)
	local jointNameWhitelist = R15plusUtils.getJointNameWhitelist()
	for partName, v in p.renderMeshesData do
		local jointNames = { UGCValidationService:GetSkinnedJointNamesFromEditableMesh(v.editable) }
		for _, jointName in jointNames do
			if not jointNameWhitelist[jointName] then
				call:fail(ErrorSourceStrings.Keys.UnallowedJointSkinned, {
					partName = partName,
					jointName = jointName,
				})
			end
		end
	end
end

return BodySkinnedToSchema