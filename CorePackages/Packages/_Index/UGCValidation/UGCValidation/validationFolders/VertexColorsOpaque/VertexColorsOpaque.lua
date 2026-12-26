local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local VertexColorsOpaque = {}

VertexColorsOpaque.categories = {
	ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
	ValidationEnums.UploadCategory.RIGID_ACCESSORY,
}

VertexColorsOpaque.requiredData = { ValidationEnums.SharedDataMember.renderMeshesData }

VertexColorsOpaque.expectedFailures = {}

function VertexColorsOpaque.run(call, p)
	local uploadCategory = p.uploadCategory

	local flag = uploadCategory == ValidationEnums.UploadCategory.TORSO_AND_LIMBS
		or uploadCategory == ValidationEnums.UploadCategory.DYNAMIC_HEAD

	for meshName, v in p.renderMeshesData do
		local editable = v.editable

		local result = UGCValidationService:ValidateEditableMeshVertColors(editable, flag)

		if not result then
			call:fail(ErrorSourceStrings.Keys.VertexColors_NotOpaque, {
				MeshName = meshName,
				TransparencyNote = flag and "with no transparency" or "",
			})
		end
	end
end

return VertexColorsOpaque