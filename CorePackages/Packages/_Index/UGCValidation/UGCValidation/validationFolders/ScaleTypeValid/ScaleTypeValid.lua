local Package = script.Parent.Parent.Parent

local Constants = require(Package.Constants)
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local ScaleTypeValid = {}

ScaleTypeValid.categories = {
	ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
	ValidationEnums.UploadCategory.RIGID_ACCESSORY,
}
ScaleTypeValid.requiredData = { ValidationEnums.SharedDataMember.rootInstance }
ScaleTypeValid.expectedFailures = {}

function ScaleTypeValid.run(call, p)
	local rootInstance = p.rootInstance

	local descendants = rootInstance:GetDescendants()
	table.insert(descendants, rootInstance)

	for _, stringValue in descendants do
		if
			stringValue:IsA("StringValue")
			and stringValue.Name == "AvatarPartScaleType"
			and not Constants.AvatarPartScaleTypes[stringValue.Value]
		then
			call:fail(ErrorSourceStrings.Keys.ScaleTypeInvalid, {
				ParentName = if stringValue.Parent then stringValue.Parent.Name else stringValue.Name,
			})
		end
	end
end

return ScaleTypeValid