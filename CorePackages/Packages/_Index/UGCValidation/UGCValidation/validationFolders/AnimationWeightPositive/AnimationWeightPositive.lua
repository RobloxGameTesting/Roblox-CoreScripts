local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local AnimationWeightPositive = {}

AnimationWeightPositive.categories = { ValidationEnums.UploadCategory.ANIMATION }
AnimationWeightPositive.requiredData = {
	ValidationEnums.SharedDataMember.rootInstance,
	ValidationEnums.SharedDataMember.uploadEnum,
}
AnimationWeightPositive.expectedFailures = {}
AnimationWeightPositive.prereqTests = { ValidationEnums.ValidationModule.ExpectedRootSchema }

function AnimationWeightPositive.run(call, p)
	local assetType = p.uploadEnum.assetType
	if assetType ~= Enum.AssetType.IdleAnimation then
		return
	end

	local rootInstance = p.rootInstance
	for _, numberValue in rootInstance:GetDescendants() do
		if numberValue:IsA("NumberValue") and numberValue.Name == "Weight" then
			local weight = numberValue.Value
			if weight <= 0 then
				call:fail(ErrorSourceStrings.Keys.Animation_WeightNotPositive, {
					animationName = if numberValue.Parent then numberValue.Parent:GetFullName() else "Unknown",
					weight = tostring(weight),
				})
			end
		end
	end
end

return AnimationWeightPositive