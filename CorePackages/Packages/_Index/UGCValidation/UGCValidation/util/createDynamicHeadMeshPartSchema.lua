local Package = script.Parent.Parent

local Types = require(Package.util.Types)

local createIndividualBodyPartSchema = require(Package.util.createIndividualBodyPartSchema)

local function createDynamicHeadMeshPartSchema(part)
	local individualBodyPartSchema = createIndividualBodyPartSchema(Enum.AssetType.DynamicHead, "Head", part)

	table.insert(individualBodyPartSchema._children, {
		Name = { "FaceControls" },
		ClassName = "FaceControls",
	})
	return individualBodyPartSchema
end

return createDynamicHeadMeshPartSchema