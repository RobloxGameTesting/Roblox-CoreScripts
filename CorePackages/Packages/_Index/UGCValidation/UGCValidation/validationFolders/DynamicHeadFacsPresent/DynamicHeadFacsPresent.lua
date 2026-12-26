local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local DynamicHeadFacsPresent = {}
DynamicHeadFacsPresent.categories = { ValidationEnums.UploadCategory.DYNAMIC_HEAD }
DynamicHeadFacsPresent.requiredData = { ValidationEnums.SharedDataMember.renderMeshesData }
DynamicHeadFacsPresent.expectedFailures = {}

function DynamicHeadFacsPresent.run(call, p)
	local head = p.renderMeshesData.Head

	local success, result = pcall(function()
		return UGCValidationService:ValidateDynamicHeadEditableMesh(head.editable)
	end)

	if not success then
		call:fetchError(
			string.format(
				"Failed to load model for dynamic head '%s'. Make sure model exists and try again.",
				p.rootInstance.Name
			)
		)
	end

	if not result then
		call:fail(ErrorSourceStrings.Keys.DynHead_FacsMissing, { headName = p.rootInstance.Name })
	end
end

return DynamicHeadFacsPresent