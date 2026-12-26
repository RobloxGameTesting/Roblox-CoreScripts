local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local defineFastString = game:DefineFastString("UGCValidationBodyPartCollisionFidelity", "Default")

local CollisionFidelityCorrect = {}

CollisionFidelityCorrect.categories = {
	ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
}
CollisionFidelityCorrect.requiredData = { ValidationEnums.SharedDataMember.rootInstance }
CollisionFidelityCorrect.expectedFailures = {}

function CollisionFidelityCorrect.run(call, p)
	local rootInstance = p.rootInstance

	local collisionFidelity = Enum.CollisionFidelity.Default

	pcall(function()
		collisionFidelity = Enum.CollisionFidelity[defineFastString]
	end)

	local descendants = rootInstance:GetDescendants()
	table.insert(descendants, 1, rootInstance)

	for _, part in descendants do
		if part:IsA("MeshPart") and part.CollisionFidelity ~= collisionFidelity then
			call:fail(ErrorSourceStrings.Keys.CollisionFidelityWrong, {
				InstancePath = part:GetFullName(),
				ExpectedFidelity = collisionFidelity.Name,
			})
		end
	end
end

return CollisionFidelityCorrect