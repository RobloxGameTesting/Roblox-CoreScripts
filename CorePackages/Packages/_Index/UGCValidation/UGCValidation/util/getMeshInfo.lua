local Package = script.Parent.Parent

local Constants = require(Package.Constants)

local Types = require(Package.util.Types)
local getEditableMeshFromContext = require(Package.util.getEditableMeshFromContext)

local function getContent(instance, key: string)
	if key == Constants.MESH_CONTENT_TYPE.RENDER_MESH then
		assert(instance:IsA("MeshPart"), "Only MESH_TYPE.RENDER_MESH is only supported for MeshPart")
		return instance.MeshId
	elseif key == Constants.MESH_CONTENT_TYPE.OUTER_CAGE then
		assert(instance:IsA("BaseWrap"), "Only MESH_TYPE.OUTER_CAGE is only supported for BaseWrap")
		return instance.CageMeshId
	elseif key == Constants.MESH_CONTENT_TYPE.INNER_CAGE then
		assert(instance:IsA("WrapLayer"), "Only MESH_TYPE.INNER_CAGE is only supported for WrapLayer")
		return instance.ReferenceMeshId
	end

	error("No valid mesh content type was provided")
end

local function getMeshInfo(instance, key: string, direction)
	local content = getContent(instance, key)
	local fullName = instance:GetFullName()
	local fieldName = Constants.MESH_CONTENT_TYPE_TO_FIELD_NAME[key]
	local editableMesh, editableMesh2 = getEditableMeshFromContext(instance, fieldName, direction)
	if not editableMesh then
		return
			false,
			{ string.format("Mesh for '%s' failed to load. Make sure the mesh exists and try again.", fullName) }
	end

	local v = {
		fullName = fullName,
		fieldName = fieldName,
		contentId = content,
		context = instance.ClassName,
		editableMesh = editableMesh2,
	}

	return true, nil, v
end

return getMeshInfo