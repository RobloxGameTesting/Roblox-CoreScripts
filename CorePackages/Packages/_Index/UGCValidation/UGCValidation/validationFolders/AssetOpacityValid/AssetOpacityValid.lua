local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local AssetCalculator = require(Package.util.AssetCalculator)
local RasterUtil = require(Package.util.RasterUtil)
local TransparencyUtil = require(Package.util.TransparencyUtil)
local tryYield = require(Package.util.tryYield)

local ConstantsTransparencyValidation = require(Package.ConstantsTransparencyValidation)

local AssetOpacityValid = {
	categories = {
		ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
		ValidationEnums.UploadCategory.DYNAMIC_HEAD,
	},

	requiredData = { ValidationEnums.SharedDataMember.renderMeshesData },

	expectedFailures = {},
}
local function getViews()
	return {
		{
			axis1 = Vector3.xAxis,
			axis2 = Vector3.yAxis,
			normal = Vector3.zAxis,
			viewId = ConstantsTransparencyValidation.CAMERA_ANGLES.Front,
		},
		{
			axis1 = Vector3.xAxis,
			axis2 = Vector3.yAxis,
			normal = Vector3.new(0, 0, -1),
			viewId = ConstantsTransparencyValidation.CAMERA_ANGLES.Back,
		},
		{
			axis1 = Vector3.zAxis,
			axis2 = Vector3.yAxis,
			normal = Vector3.new(-1, 0, 0),
			viewId = ConstantsTransparencyValidation.CAMERA_ANGLES.Left,
		},
		{
			axis1 = Vector3.zAxis,
			axis2 = Vector3.yAxis,
			normal = Vector3.xAxis,
			viewId = ConstantsTransparencyValidation.CAMERA_ANGLES.Right,
		},
		{
			axis1 = Vector3.xAxis,
			axis2 = Vector3.zAxis,
			normal = Vector3.new(0, -1, 0),
			viewId = ConstantsTransparencyValidation.CAMERA_ANGLES.Top,
		},
		{
			axis1 = Vector3.xAxis,
			axis2 = Vector3.zAxis,
			normal = Vector3.yAxis,
			viewId = ConstantsTransparencyValidation.CAMERA_ANGLES.Bottom,
		},
	}
end

local function getAspectRatio(vector: Vector3, viewId: string): number -- 1 equivalent call inferred from this helper
	if
		viewId == ConstantsTransparencyValidation.CAMERA_ANGLES.Front
		or viewId == ConstantsTransparencyValidation.CAMERA_ANGLES.Back
	then
		return vector.X / vector.Y
	end
	if
		viewId == ConstantsTransparencyValidation.CAMERA_ANGLES.Left
		or viewId == ConstantsTransparencyValidation.CAMERA_ANGLES.Right
	then
		return vector.Z / vector.Y
	end
	return vector.X / vector.Z
end

local function getScaleFactor(vector: Vector3, viewId: string): Vector2
	local aspectRatio = getAspectRatio(vector, viewId) -- inferred equivalent call
	local v, v2

	if aspectRatio > 1 then
		v2 = ConstantsTransparencyValidation.ASSET_TRANSPARENCY_RASTER_SIZE / aspectRatio
		v = ConstantsTransparencyValidation.ASSET_TRANSPARENCY_RASTER_SIZE
	elseif aspectRatio < 1 then
		v = ConstantsTransparencyValidation.ASSET_TRANSPARENCY_RASTER_SIZE * aspectRatio
		v2 = ConstantsTransparencyValidation.ASSET_TRANSPARENCY_RASTER_SIZE
	else
		v = ConstantsTransparencyValidation.ASSET_TRANSPARENCY_RASTER_SIZE
		v2 = ConstantsTransparencyValidation.ASSET_TRANSPARENCY_RASTER_SIZE
	end

	local vector2 = Vector2.new(
		v / ConstantsTransparencyValidation.ASSET_TRANSPARENCY_RASTER_SIZE,
		v2 / ConstantsTransparencyValidation.ASSET_TRANSPARENCY_RASTER_SIZE
	)
	local max = math.max(vector2.X, vector2.Y)
	if max > 1 then
		return vector2 / max
	end

	return vector2
end

local function addTransformedTriangle(editable, list, face, cframe: CFrame, vector3: Vector3)
	local transformedTriangle = { orderedVerts = {} }

	local faceVertices = editable:GetFaceVertices(face)

	local position = editable:GetPosition(faceVertices[1])
	local editablePosition = editable:GetPosition(faceVertices[2])
	local position2 = editable:GetPosition(faceVertices[3])

	local transformedTriangle2, orderedVert, orderedVert2, normal = TransparencyUtil.transformTriangleToWorld(
		position,
		editablePosition,
		position2,
		cframe,
		vector3
	)
	table.insert(transformedTriangle.orderedVerts, transformedTriangle2)
	table.insert(transformedTriangle.orderedVerts, orderedVert)
	table.insert(transformedTriangle.orderedVerts, orderedVert2)
	transformedTriangle.normal = normal

	table.insert(list, transformedTriangle)

	return transformedTriangle
end

local function updateMinMaxBounds(vectors, transformedTriangle)
	local x = vectors.min.X
	local x2 = vectors.max.X
	local y = vectors.min.Y
	local y2 = vectors.max.Y
	local z = vectors.min.Z
	local z2 = vectors.max.Z

	local orderedVert = transformedTriangle.orderedVerts[1]
	local orderedVert2 = transformedTriangle.orderedVerts[2]
	local orderedVert3 = transformedTriangle.orderedVerts[3]

	x = math.min(orderedVert.X, orderedVert2.X, orderedVert3.X, x)
	x2 = math.max(orderedVert.X, orderedVert2.X, orderedVert3.X, x2)
	y = math.min(orderedVert.Y, orderedVert2.Y, orderedVert3.Y, y)
	y2 = math.max(orderedVert.Y, orderedVert2.Y, orderedVert3.Y, y2)
	z = math.min(orderedVert.Z, orderedVert2.Z, orderedVert3.Z, z)
	z2 = math.max(orderedVert.Z, orderedVert2.Z, orderedVert3.Z, z2)

	vectors.min = Vector3.new(x, y, z)
	vectors.max = Vector3.new(x2, y2, z2)
end

local function getOpacity(object)
	local pixelsBuffer = object:ReadPixelsBuffer(Vector2.new(0, 0), object.Size)
	local count = 0
	local count2 = 0
	for i = 0, buffer.len(pixelsBuffer) - 1, 4 do
		local byte = buffer.readu8(pixelsBuffer, i)
		local byte2 = buffer.readu8(pixelsBuffer, i + 1)
		local byte3 = buffer.readu8(pixelsBuffer, i + 2)

		if byte == 0 and byte2 == 0 and byte3 == 0 then
			count2 += 1
		end

		count += 1
	end

	if count == 0 then
		return false, 0
	end

	return true, 1 - count2 / count
end

local assetTypeSet = {
	[Enum.AssetType.LeftArm] = true,
	[Enum.AssetType.RightArm] = true,
	[Enum.AssetType.LeftLeg] = true,
	[Enum.AssetType.RightLeg] = true,
}

function AssetOpacityValid.run(call, data)
	local rootInstance = data.rootInstance
	local assetType = data.uploadEnum.assetType
	local renderMeshesData = data.renderMeshesData
	local validationEnv = data.consumerConfig.validationEnv

	local v = {
		shouldYield = validationEnv ~= ValidationEnums.ValidationEnv.Backend,
		lastTickSeconds = tick(),
	}

	local list = {}
	if rootInstance:IsA("MeshPart") and assetType == Enum.AssetType.DynamicHead then
		table.insert(list, rootInstance)
	else
		for _, part in rootInstance:GetChildren() do
			if part:IsA("MeshPart") then
				table.insert(list, part)
			end
		end
	end

	local names = {}
	for _, item in list do
		if item.Transparency ~= 0 then
			table.insert(names, item.Name)
		end
	end

	if #names > 0 then
		for _, partName in names do
			call:fail(ErrorSourceStrings.Keys.AssetOpacity_NonZeroTransparency, {
				PartName = partName,
			})
		end
		return
	end

	local allTransformsForAsset = AssetCalculator.calculateAllTransformsForAsset(assetType, rootInstance)

	if assetTypeSet[assetType] then
		local function findMeshHandle(childName: string): Instance?
			return (rootInstance:FindFirstChild(childName))
		end
		local straightenedLimb = AssetCalculator.calculateStraightenedLimb(
			assetType,
			allTransformsForAsset,
			findMeshHandle
		)
		for k, v2 in straightenedLimb do
			allTransformsForAsset[k] = v2
		end
	end

	local list2 = {}
	local vectors = {
		min = Vector3.new(math.huge, math.huge, math.huge),
		max = Vector3.new(-math.huge, -math.huge, -math.huge),
	}

	for _, item in list do
		local entry = renderMeshesData[item.Name]
		if not entry then
			call:fail(ErrorSourceStrings.Keys.AssetOpacity_MeshLoadFailed, { PartName = item.Name })
			return
		end
		local editable = entry.editable
		editable:Triangulate()

		local ratio = item.Size / item.MeshSize

		local cframe = allTransformsForAsset[item.Name] or CFrame.new()
		local faces = editable:GetFaces()
		for _, face in faces do
			local transformedTriangle = addTransformedTriangle(editable, list2, face, cframe, ratio)
			updateMinMaxBounds(vectors, transformedTriangle)
			tryYield(v)
		end
	end

	if (vectors.max - vectors.min).Magnitude == 0 then
		call:fail(ErrorSourceStrings.Keys.AssetOpacity_ZeroSize, { AssetName = assetType.Name })
		return
	end

	local views = getViews()
	for _, view in views do
		if #list2 == 0 then
			call:fail(ErrorSourceStrings.Keys.AssetOpacity_NoTriangles, {
				AssetName = assetType.Name,
			})
		else
			local vector = vectors.max - vectors.min
			local sum = vectors.min + vector / 2
			local product = Vector2.new(
				ConstantsTransparencyValidation.ASSET_TRANSPARENCY_RASTER_SIZE,
				ConstantsTransparencyValidation.ASSET_TRANSPARENCY_RASTER_SIZE
			) * getScaleFactor(vector, view.viewId)

			local instance = RasterUtil.rasterMesh(list2, product, view, sum, vector, v)

			local entry = ConstantsTransparencyValidation.ASSET_TRANSPARENCY_THRESHOLDS[assetType][view.viewId]
			local opacity, v2 = getOpacity(instance)
			if opacity then
				if entry > v2 then
					call:fail(ErrorSourceStrings.Keys.AssetOpacity_BelowThreshold, {
						AssetName = assetType.Name,
						ViewName = view.viewId,
						Opacity = string.format("%.2f", v2),
						Threshold = string.format("%.2f", entry),
					})
				end
			else
				call:fail(ErrorSourceStrings.Keys.AssetOpacity_Invisible, {
					AssetName = assetType.Name,
				})
			end
			instance:Destroy()
		end
	end
end

return AssetOpacityValid