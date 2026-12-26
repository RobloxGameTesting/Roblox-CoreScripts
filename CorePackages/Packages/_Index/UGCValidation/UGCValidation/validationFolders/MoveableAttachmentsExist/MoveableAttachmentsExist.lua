local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getAllInstancesIsA = require(Package.util.getAllInstancesIsA)
local getAllInstancesWithName = require(Package.util.getAllInstancesWithName)
local R15plusUtils = require(Package.util.R15plusUtils)
local MoveableAttachmentsExist = {}

MoveableAttachmentsExist.categories = {
	ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
}
MoveableAttachmentsExist.requiredData = { ValidationEnums.SharedDataMember.rootInstance }
MoveableAttachmentsExist.fflag = R15plusUtils.checkFlagEnabledForAllowHrd

function MoveableAttachmentsExist.run(call, p)
	local rootInstance = p.rootInstance
	for _, reportingInstance in getAllInstancesIsA(rootInstance, "MeshPart") do
		call:setReportingInstance(reportingInstance)
		local avatarBoneSchema = R15plusUtils.getAvatarBoneSchema(reportingInstance.Name)
		local nameWhitelistOfClassInSchema = R15plusUtils.getNameWhitelistOfClassInSchema(
			avatarBoneSchema,
			"Attachment"
		)
		for attName, v in nameWhitelistOfClassInSchema do
			if not v then
				continue
			end

			local allInstances = getAllInstancesWithName(reportingInstance, attName)
			if #allInstances ~= 1 or allInstances[1].ClassName ~= "Attachment" then
				call:fail(ErrorSourceStrings.Keys.MissingRequiredAttachment, {
					attName = attName,
					partName = reportingInstance.Name,
				})
			end
		end
	end
end

return MoveableAttachmentsExist