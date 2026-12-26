local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local floatEquals = require(Package.util.floatEquals)

local BodyBlockingTestsPass = {
	categories = {
		ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
		ValidationEnums.UploadCategory.DYNAMIC_HEAD,
		ValidationEnums.UploadCategory.FULL_BODY,
	},

	requiredData = {
		ValidationEnums.SharedDataMember.rootInstance,
		ValidationEnums.SharedDataMember.renderMeshesData,
	},

	expectedFailures = {},
}
local function validateMeshMin(call, originalSize: Vector3, meshName: string)
	local texts = {}

	for _, v in { "X", "Y", "Z" } do
		local entry = originalSize[v]
		if floatEquals(entry, 0, 0.0001) then
			table.insert(texts, "Size on " .. v .. " axis is zero")
		end
	end

	if #texts > 0 then
		call:fail(ErrorSourceStrings.Keys.BodyBlocking_ZeroMeshSize, {
			meshName = meshName,
			details = table.concat(texts, ". "),
		})
	end
end

function BodyBlockingTestsPass.run(object, p)
	for k, v in p.renderMeshesData do
		validateMeshMin(object, v.originalSize, k)
	end
end

return BodyBlockingTestsPass