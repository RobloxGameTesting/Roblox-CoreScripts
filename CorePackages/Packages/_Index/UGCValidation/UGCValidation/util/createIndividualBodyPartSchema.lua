local Package = script.Parent.Parent

local Types = require(Package.util.Types)

local Constants = require(Package.Constants)
local R15plusUtils = require(Package.util.R15plusUtils)
local flags = Package.flags
local getFFlagUGCValidationEnforceHRDUpload = require(flags.getFFlagUGCValidationEnforceHRDUpload)
local dict = {
	LeftHand = "LeftHand",
	RightHand = "RightHand",
}

local function createIndividualBodyPartSchema(key, key2: string, _)
	local entry = Constants.ASSET_TYPE_INFO[key]
	local subPart = entry.subParts[key2]

	local meshPart = {
		ClassName = "MeshPart",
		Name = { key2 },
		_children = {
			{
				Name = { "AvatarPartScaleType" },
				ClassName = "StringValue",
			},
			{
				Name = { key2, key2 .. "WrapTarget", "WrapTarget" },
				ClassName = "WrapTarget",
			},
			{
				Name = { "SurfaceAppearance" },
				ClassName = "SurfaceAppearance",
				_optional = true,
			},
		},
	}

	table.insert(meshPart._children, {
		Name = { subPart.rigAttachmentToParent.name },
		ClassName = "Attachment",
	})

	for k in pairs(subPart.otherAttachments) do
		table.insert(meshPart._children, {
			Name = { k },
			ClassName = "Attachment",
		})
	end

	if R15plusUtils.checkFlagEnabledForAllowHrd() then
		table.insert(meshPart._children, {
			Name = { "HumanoidRigDescription" },
			ClassName = "HumanoidRigDescription",
			_optional = not getFFlagUGCValidationEnforceHRDUpload(),
		})

		if dict[key2] ~= nil then
			local text = `{dict[key2]}Description`
			table.insert(meshPart._children, {
				Name = { "DigitsRigDescription", text },
				ClassName = "DigitsRigDescription",
				_optional = true,
			})
		end

		local avatarBoneSchema = R15plusUtils.getAvatarBoneSchema(key2)
		local nameWhitelistOfClassInSchema = R15plusUtils.getNameWhitelistOfClassInSchema(
			avatarBoneSchema,
			"Attachment"
		)
		for _, child in meshPart._children do
			if child.ClassName == "Attachment" and nameWhitelistOfClassInSchema[child.Name[1]] then
				child._optional = true
			end

			local start = string.find(child.Name[1], "ShoulderRigAttachment")
			if start then
				if child._children == nil then
					child._children = {}
				end

				table.insert(child._children, {
					Name = { R15plusUtils.JointRotationName },
					ClassName = "Attachment",
					_optional = true,
				})
			end
		end

		local nameWhitelistOfClassInSchema2 = R15plusUtils.getNameWhitelistOfClassInSchema(avatarBoneSchema, "Bone")
		for k, v in nameWhitelistOfClassInSchema2 do
			if v then
				table.insert(meshPart._children, {
					Name = { k },
					ClassName = "Bone",
					_optional = true,
					_ignoreDescendants = true,
				})
			end
		end
	end

	return meshPart
end

return createIndividualBodyPartSchema