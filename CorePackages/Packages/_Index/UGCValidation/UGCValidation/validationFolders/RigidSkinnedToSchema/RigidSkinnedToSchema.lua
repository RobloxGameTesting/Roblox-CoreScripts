local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local RigidSkinnedToSchema = {}

RigidSkinnedToSchema.fflag = require(Package.flags.getEngineFeatureEngineUGCValidationConsolidateAccessorySkinning)
RigidSkinnedToSchema.categories = { ValidationEnums.UploadCategory.RIGID_ACCESSORY }
RigidSkinnedToSchema.requiredData = { ValidationEnums.SharedDataMember.renderMeshesData }

function RigidSkinnedToSchema.run(call, p)
	local handle = p.renderMeshesData.Handle
	if handle == nil then
		error("Schema should have ensured data exists for handle")
	end

	if #handle.editable:GetBones() > 0 then
		call:fail(
			ErrorSourceStrings.Keys.AccessorySkinning_RigidIsSkinned,
			nil,
			p.rootInstance:FindFirstChild("Handle")
		)
	end
end

return RigidSkinnedToSchema