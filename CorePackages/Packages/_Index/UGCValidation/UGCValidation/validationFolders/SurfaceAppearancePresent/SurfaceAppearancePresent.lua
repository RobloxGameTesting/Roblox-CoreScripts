local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local sourceSet = {
	InExpServer = true,
	InExpClient = true,
}

local SurfaceAppearancePresent = {}

SurfaceAppearancePresent.categories = {
	ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
	ValidationEnums.UploadCategory.RIGID_ACCESSORY,
}

SurfaceAppearancePresent.requiredData = {}

SurfaceAppearancePresent.expectedFailures = {}

function SurfaceAppearancePresent.run(call, p)
	local rootInstance = p.rootInstance

	local flag = sourceSet[p.consumerConfig.source] == true

	local descendants = rootInstance:GetDescendants()
	table.insert(descendants, rootInstance)

	for _, part in descendants do
		if not part:IsA("MeshPart") then
			continue
		end

		local flag2 = part.TextureID ~= ""
		if flag and not flag2 then
			local textureContent = part.TextureContent
			flag2 = textureContent.Uri ~= nil and textureContent.Uri ~= "" or textureContent.Object ~= nil
		end
		local surfaceAppearance = part:FindFirstChildWhichIsA("SurfaceAppearance")

		if flag2 then
			if surfaceAppearance then
				call:fail(
					ErrorSourceStrings.Keys.SurfaceAppearance_TextureAndSABothDefined,
					{ MeshPartFullName = part:GetFullName() },
					part
				)
			end
		elseif not surfaceAppearance then
			call:fail(
				ErrorSourceStrings.Keys.SurfaceAppearance_MissingSA,
				{ MeshPartFullName = part:GetFullName() },
				part
			)
		end
	end
end

return SurfaceAppearancePresent