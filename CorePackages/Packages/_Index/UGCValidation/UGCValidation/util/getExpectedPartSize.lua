local Package = script.Parent.Parent

local Types = require(Package.util.Types)
local getEditableMeshFromContext = require(Package.util.getEditableMeshFromContext)
local getMeshSize = require(Package.util.getMeshSize)
local pcallDeferred = require(Package.util.pcallDeferred)

return function(instance, state, flag: boolean?)
	if not state.bypassFlags or not state.bypassFlags.skipPhysicsDataReset then
		return if flag then instance.MeshSize else instance.Size
	end

	if not state.partSizes then
		state.partSizes = {}
	end

	if state.partSizes[instance] then
		return state.partSizes[instance]
	end

	local state2 = {
		fullName = instance:GetFullName(),
		fieldName = "MeshId",
		contentId = instance.MeshId,
		context = instance.Name,
	}

	local editableMesh, editableMesh2 = getEditableMeshFromContext(instance, "MeshId", state)
	if not editableMesh then
		return if flag then instance.MeshSize else instance.Size
	end

	state2.editableMesh = editableMesh2

	if state.editableMeshes[instance].MeshId.created then
		return if flag then instance.MeshSize else instance.Size
	end

	local success, partSize = pcallDeferred(function()
		return getMeshSize(state2)
	end, state)
	if not success then
		return if flag then instance.MeshSize else instance.Size
	end

	state.partSizes[instance] = partSize
	return partSize
end