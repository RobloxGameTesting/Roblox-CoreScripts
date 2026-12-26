local Package = script.Parent.Parent

local Types = require(Package.util.Types)
local tryYield = require(Package.util.tryYield)
local getEditableMeshFromContext = require(Package.util.getEditableMeshFromContext)

local getAssetMeshesValidationSpaceTransforms = require(Package.util.AssetCalculator).getAssetMeshesValidationSpaceTransforms

local AssetService = game:GetService("AssetService")

local getFIntUGCValidationBodyAssetMaskHeightPixels = require(Package.flags.getFIntUGCValidationBodyAssetMaskHeightPixels)
local getFFlagUGCValidateTinyTrianglesIntersectFix = require(Package.flags.getFFlagUGCValidateTinyTrianglesIntersectFix)

local BodyAssetMasksRenderer = {}
BodyAssetMasksRenderer.__index = BodyAssetMasksRenderer

BodyAssetMasksRenderer.viewIds = {
	Front = "Front",
	Back = "Back",
	Left = "Left",
	Right = "Right",
	Top = "Top",
	Bottom = "Bottom",
}

if getFFlagUGCValidateTinyTrianglesIntersectFix() then
	BodyAssetMasksRenderer.opposingViewIds = {
		Front = BodyAssetMasksRenderer.viewIds.Back,
		Back = BodyAssetMasksRenderer.viewIds.Front,
		Left = BodyAssetMasksRenderer.viewIds.Right,
		Right = BodyAssetMasksRenderer.viewIds.Left,
		Top = BodyAssetMasksRenderer.viewIds.Bottom,
		Bottom = BodyAssetMasksRenderer.viewIds.Top,
	}
end

BodyAssetMasksRenderer.viewDirections = {
	[BodyAssetMasksRenderer.viewIds.Front] = Vector3.zAxis,
	[BodyAssetMasksRenderer.viewIds.Back] = Vector3.new(0, 0, -1),
	[BodyAssetMasksRenderer.viewIds.Left] = Vector3.new(-1, 0, 0),
	[BodyAssetMasksRenderer.viewIds.Right] = Vector3.xAxis,
	[BodyAssetMasksRenderer.viewIds.Top] = Vector3.new(0, -1, 0),
	[BodyAssetMasksRenderer.viewIds.Bottom] = Vector3.yAxis,
}

BodyAssetMasksRenderer.views = nil

function BodyAssetMasksRenderer.getViewToWorldTransforms()
	if not BodyAssetMasksRenderer.views then
		BodyAssetMasksRenderer.views = {}
		for _, viewId in BodyAssetMasksRenderer.viewIds do
			local viewDirection = BodyAssetMasksRenderer.viewDirections[viewId]
			local vector3 = Vector3.yAxis
			if math.abs(viewDirection:Dot(vector3)) > 0.99 then
				vector3 = BodyAssetMasksRenderer.viewDirections[BodyAssetMasksRenderer.viewIds.Front]
			end
			local cframe = CFrame.lookAlong(Vector3.zero, viewDirection, vector3)

			BodyAssetMasksRenderer.views[viewId] = cframe
		end
	end

	return BodyAssetMasksRenderer.views
end

function BodyAssetMasksRenderer.getViewSpacePositionFromNormalized(vector: Vector2, p)
	local vector_2 = (vector - Vector2.new(0.5, 0.5)) * Vector2.new(2, -2)
	local difference = p.max - p.min
	local v = difference / 2
	local sum = p.min + v

	return sum + v * Vector3.new(vector_2.X, vector_2.Y, 0)
end

local function populateViewsToRender(items)
	local viewToWorldTransforms = BodyAssetMasksRenderer.getViewToWorldTransforms()
	local v = {}
	if items then
		for k, item in items do
			if item and viewToWorldTransforms[k] then
				v[k] = viewToWorldTransforms[k]
			end
		end
	else
		v = viewToWorldTransforms
	end

	return v
end

local function addTransformedTriangle(object, face: number, assetMeshesValidationSpaceTransform, list)
	local faceVertices = object:GetFaceVertices(face)

	local positions = {}
	for i = 1, 3 do
		local position = object:GetPosition(faceVertices[i])
		position *= assetMeshesValidationSpaceTransform.scale
		position = assetMeshesValidationSpaceTransform.CFrame * position
		table.insert(positions, position)
	end

	table.insert(list, positions)
end

local function pushTransformedMesh(object, assetMeshesValidationSpaceTransform, p, list)
	local faces = object:GetFaces()
	for _, face in faces do
		addTransformedTriangle(object, face, assetMeshesValidationSpaceTransform, list)
		tryYield(p)
	end
end

local function getViewSpaceMesh(items, cframe: CFrame)
	local inverse = cframe:Inverse()

	local vectors = {
		min = Vector3.new(math.huge, math.huge, math.huge),
		max = Vector3.new(-math.huge, -math.huge, -math.huge),
	}
	local result = {}
	for _, item in items do
		local list = {}
		for _, v in item do
			local product = inverse * v
			table.insert(list, inverse * v)
			vectors.min = vectors.min:Min(product)
			vectors.max = vectors.max:Max(product)
		end
		table.insert(result, list)
	end

	return result, vectors
end

local function getNormalizedCoordinates(items, vector3: Vector3, vector3_2: Vector3) -- 1 equivalent call inferred from this helper
	local normalizedCoordinates = {}
	for _, item in items do
		local normalizedCoordinate = (item - vector3) / vector3_2
		table.insert(normalizedCoordinates, normalizedCoordinate)
	end

	return normalizedCoordinates
end

local function getIsNormalizedTriangleVisible(normalizedCoordinates): boolean -- 1 equivalent call inferred from this helper
	local vector = normalizedCoordinates[2] - normalizedCoordinates[1]
	local normalizedCoordinateDifference = normalizedCoordinates[3] - normalizedCoordinates[1]

	local cross = vector:Cross(normalizedCoordinateDifference)

	return cross.Z > 0.001
end

local function normalizedSpaceToScreenSpace(normalizedCoordinate: Vector3, size: Vector2)
	local vector2 = Vector2.new(normalizedCoordinate.X, normalizedCoordinate.Y)
	vector2 = vector2 * Vector2.new(0.5, -0.5) + Vector2.new(0.5, 0.5)
	vector2 *= size - Vector2.new(1, 1)
	return vector2
end

local function rasterMesh(viewSpaceMesh, viewSpaceBounds, y: number, p)
	local vector = viewSpaceBounds.max - viewSpaceBounds.min
	local v = vector / 2
	local sum = viewSpaceBounds.min + v

	local ratio = vector.X / vector.Y
	local size = Vector2.new(ratio * y, y)

	local max = math.max(size.X, size.Y)
	local clamped = math.min(1024 / max, 1)
	size = (size * clamped + Vector2.new(0.5)):Floor()

	local editableImage = AssetService:CreateEditableImage({ Size = size })

	for _, item in viewSpaceMesh do
		local normalizedCoordinates = getNormalizedCoordinates(item, sum, v) -- inferred equivalent call
		if not getIsNormalizedTriangleVisible(normalizedCoordinates) then -- inferred equivalent call
			continue
		end
		local vectors = {}
		for _, normalizedCoordinate in normalizedCoordinates do
			local vector_2 = normalizedSpaceToScreenSpace(normalizedCoordinate, size)
			table.insert(vectors, vector_2)
		end
		editableImage:DrawTriangle(vectors[1], vectors[2], vectors[3], Color3.new(1, 1, 1), 0)
		tryYield(p)
	end

	return editableImage
end

local function createBodyAssetMasks(part, views, p)
	local assetTypeEnum = p.assetTypeEnum

	local parts = {}
	if part:IsA("MeshPart") and p.assetTypeEnum == Enum.AssetType.DynamicHead then
		table.insert(parts, part)
	else
		for _, part2 in part:GetChildren() do
			if part2:IsA("MeshPart") then
				table.insert(parts, part2)
			end
		end
	end

	local assetMeshesValidationSpaceTransforms = getAssetMeshesValidationSpaceTransforms(part, p)

	local items = {}
	for _, part2 in parts do
		local editableMesh, object = getEditableMeshFromContext(part2, "MeshId", p)
		if not editableMesh then
			local message = string.format(
				"Failed to load mesh for MeshPart '%s'. Make sure mesh exists and try again.",
				part2.Name
			)
			if p.isServer then
				error(message)
			else
				return false, { message }
			end
		end

		object:Triangulate()

		local assetMeshesValidationSpaceTransform = assetMeshesValidationSpaceTransforms[part2.Name]
		pushTransformedMesh(object, assetMeshesValidationSpaceTransform, p, items)
	end

	if #items == 0 then
		return false, { string.format("Mesh for %s has no triangles.", assetTypeEnum.Name) }
	end

	local result = {}
	for viewId, view in views do
		local viewSpaceMesh, viewSpaceBounds = getViewSpaceMesh(items, view)
		local fIntUGCValidationBodyAssetMaskHeightPixels = getFIntUGCValidationBodyAssetMaskHeightPixels()
		local mask = rasterMesh(viewSpaceMesh, viewSpaceBounds, fIntUGCValidationBodyAssetMaskHeightPixels, p)
		local v = {
			viewId = viewId,
			mask = mask,
			view = view,
			viewSpaceBounds = viewSpaceBounds,
		}
		result[viewId] = v
	end

	return true, result
end

function BodyAssetMasksRenderer.new(part, items, p)
	local self = setmetatable({}, BodyAssetMasksRenderer)
	local items2 = populateViewsToRender(items)
	local bodyAssetMasks, bodyAssetMasks2 = createBodyAssetMasks(part, items2, p)
	if not bodyAssetMasks then
		return false, bodyAssetMasks2
	end
	self.bodyAssetMasks = bodyAssetMasks2
	return true, self
end

function BodyAssetMasksRenderer:destroyBodyAssetMasks()
	for _, bodyAssetMask in self.bodyAssetMasks do
		if bodyAssetMask.mask then
			bodyAssetMask.mask:Destroy()
			bodyAssetMask.mask = nil
		end
	end
end

return BodyAssetMasksRenderer