local Package = script.Parent.Parent.Parent

local Constants = require(Package.Constants)
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local MaterialsAllowed = {
	categories = {
		ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
		ValidationEnums.UploadCategory.DYNAMIC_HEAD,
		ValidationEnums.UploadCategory.LAYERED_CLOTHING,
		ValidationEnums.UploadCategory.EYEBROW_EYELASH,
		ValidationEnums.UploadCategory.RIGID_ACCESSORY,
	},
	requiredData = { ValidationEnums.SharedDataMember.rootInstance },
	expectedFailures = {},
}
local function buildAcceptedMaterialList(): string
	local names = {}
	for k in pairs(Constants.MATERIAL_WHITELIST) do
		table.insert(names, k.Name)
	end
	return table.concat(names, ", ")
end

function MaterialsAllowed.run(call, p)
	local rootInstance = p.rootInstance

	local descendants = rootInstance:GetDescendants()
	table.insert(descendants, rootInstance)

	local allowedMaterials
	for _, part in descendants do
		if not part:IsA("BasePart") or Constants.MATERIAL_WHITELIST[part.Material] then
			continue
		end
		allowedMaterials = allowedMaterials or buildAcceptedMaterialList()
		call:fail(ErrorSourceStrings.Keys.MaterialNotAllowed, {
			InstanceNameList = part:GetFullName(),
			AllowedMaterials = allowedMaterials,
		})
	end
end

return MaterialsAllowed