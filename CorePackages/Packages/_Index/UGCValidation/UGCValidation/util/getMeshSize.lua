local UGCValidationService = game:GetService("UGCValidationService")

local parent = script.Parent.Parent

local Types = require(parent.util.Types)

local function getMeshSize(p): Vector3
	local editableMeshVerts = UGCValidationService:GetEditableMeshVerts(p.editableMesh)

	local minX, maxX = math.huge, -math.huge
	local minY, maxY = math.huge, -math.huge
	local minZ, maxZ = math.huge, -math.huge

	for i = 1, #editableMeshVerts do
		local editableMeshVert = editableMeshVerts[i]
		minX = math.min(minX, editableMeshVert.X)
		minY = math.min(minY, editableMeshVert.Y)
		minZ = math.min(minZ, editableMeshVert.Z)
		maxX = math.max(maxX, editableMeshVert.X)
		maxY = math.max(maxY, editableMeshVert.Y)
		maxZ = math.max(maxZ, editableMeshVert.Z)
	end

	return Vector3.new(maxX - minX, maxY - minY, maxZ - minZ)
end

return getMeshSize