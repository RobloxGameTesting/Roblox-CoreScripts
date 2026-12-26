local AssetService = game:GetService("AssetService")

local Package = script.Parent.Parent

local Analytics = require(Package.Analytics)
local bodyAssetMasksRenderer = require(Package.util.bodyAssetMasksRenderer)
local nelderMead = require(Package.util.nelderMead)
local SummedAreaTable = require(Package.util.SummedAreaTable)
local FailureReasonsAccumulator = require(Package.util.FailureReasonsAccumulator)
local AssetCalculator = require(Package.util.AssetCalculator)
local getEditableMeshFromContext = require(Package.util.getEditableMeshFromContext)
local getMeshVerts = require(Package.util.getMeshVerts)
local getAttachmentCFrameInPartSpace = require(Package.util.getAttachmentCFrameInPartSpace)
local Types = require(Package.util.Types)
local FloatVector = require(Package.util.FloatVector)
local Extents = require(Package.util.Extents)
local tryYield = require(Package.util.tryYield)

local validateAccurateBoundingBoxFlags = require(Package.flags.validateAccurateBoundingBoxFlags)
local getFFlagUGCValidateTinyTrianglesIntersectFix = require(Package.flags.getFFlagUGCValidateTinyTrianglesIntersectFix)

local function getHeadNeckAttachmentMeshLocalPosition(instance) -- 1 equivalent call inferred from this helper
	local neckRigAttachment = instance:FindFirstChild("NeckRigAttachment", true)
	if not neckRigAttachment then
		return nil
	end

	local attachmentCFrameInPartSpace = getAttachmentCFrameInPartSpace(neckRigAttachment)
	local ratio = instance.Size / instance.MeshSize
	return attachmentCFrameInPartSpace.Position / ratio
end

local function projectMeshLocalPointToImageRow(headNeckAttachmentMeshLocalPosition: Vector3, data)
	local product = data.view:Inverse() * headNeckAttachmentMeshLocalPosition

	local viewSpaceBounds = data.viewSpaceBounds
	local midpointY = (viewSpaceBounds.max.Y + viewSpaceBounds.min.Y) / 2
	local v = (viewSpaceBounds.max.Y - viewSpaceBounds.min.Y) / 2
	local ratio = (product.Y - midpointY) / v

	local size = data.mask.Size
	local v2 = ratio * -0.5 + 0.5
	return v2 * (size.Y - 1)
end

local function cloneMaskZeroedBelowRow(mask, p: number)
	local size = mask.Size
	local x, y = size.X, size.Y

	local pixelsBuffer = mask:ReadPixelsBuffer(Vector2.zero, size)

	local clamped = math.max(0, math.min(y, math.floor(p) + 1))
	if y > clamped then
		local offset = clamped * x * 4
		local count = (y - clamped) * x * 4
		buffer.fill(pixelsBuffer, offset, 0, count)
	end

	local editableImage = AssetService:CreateEditableImage({ Size = size })
	editableImage:WritePixelsBuffer(Vector2.zero, size, pixelsBuffer)
	return editableImage
end

local function sampleAreaTable(summedAreaTable, x, x2, y, y2) -- 1 equivalent call inferred from this helper
	local vector2 = Vector2.new(x, y)
	local vector2_2 = Vector2.new(x2, y2)
	local product = vector2 * summedAreaTable.size
	local product2 = vector2_2 * summedAreaTable.size

	local areaDensityContinuous = summedAreaTable:GetAreaDensityContinuous(product, product2 - product)
	return areaDensityContinuous
end

local function shrinkBounds(list, callback, size: Vector2)
	local function fn(x: number): number -- 1 equivalent call inferred from this helper
		if x % 2 == 0 then
			return x - 1
		end
		return x + 1
	end

	for i = 1, 4 do
		local v = list[fn(i)] -- inferred equivalent call

		local key = i < 3 and "X" or "Y"

		local v2 = 1 / size[key]

		local floatVector = FloatVector.new(list)
		local v3 = callback(list)
		local v4 = list[i]
		while math.abs(v4 - v) >= v2 do
			local midpoint = (v4 + v) / 2
			floatVector[i] = midpoint
			local result = callback(floatVector)

			if result < v3 then
				floatVector[i] = midpoint + (v - midpoint) * 0.01

				local result2 = callback(floatVector)
				if result2 - result > 0 then
					v = v4
				end

				v4 = midpoint
				v3 = result
			else
				v = midpoint
			end
		end
		list[i] = v4
	end
end

local function createSimplex(floatVector, p: number)
	local simplex = {}
	table.insert(simplex, floatVector)
	table.insert(simplex, floatVector + FloatVector.new(p, 0, 0, 0))
	table.insert(simplex, floatVector + FloatVector.new(0, p, 0, 0))
	table.insert(simplex, floatVector + FloatVector.new(0, 0, p, 0))
	table.insert(simplex, floatVector + FloatVector.new(0, 0, 0, p))
	return simplex
end

local function calculateMinimumBoundsForView(item, p)
	local floatVector = FloatVector.new(0, 1, 0, 1)
	local simplex = createSimplex(floatVector, 0.9)

	local mask = item.mask
	local size = mask.Size
	local summedAreaTable = SummedAreaTable.new(size, function(color): number
		if color.R > 0 or color.G > 0 or color.B > 0 then
			return 1
		end

		return 0
	end)

	summedAreaTable:BuildSummedAreaTable(mask)
	local areaDensity = summedAreaTable:GetAreaDensity(Vector2.zero, size)
	if areaDensity <= 0 then
		return false, { string.format(
				"%s asset not visible from the %s, cannot determine quality of asset bounding box",
				p.assetTypeEnum.Name,
				item.viewId
			) }
	end

	local targetPercentage = validateAccurateBoundingBoxFlags.targetPercentage()
	local percentageWeight = validateAccurateBoundingBoxFlags.percentageWeight()

	local function fn(list)
		assert(list:getSize() == 4)
		local areaTable = 0
		if list[1] <= list[2] and list[3] <= list[4] then
			areaTable = sampleAreaTable(summedAreaTable, list[1], list[2], list[3], list[4]) -- inferred equivalent call
		end

		local v = areaTable / areaDensity * 100
		local difference = math.abs(v - targetPercentage)
		local product = difference * percentageWeight

		local vector2 = Vector2.new(list[2] - list[1], list[4] - list[3])
		local sum = vector2.X + vector2.Y
		return product + sum
	end

	local maxIterations = validateAccurateBoundingBoxFlags.maxIterations()
	local vector2 = Vector2.new(1 / size.X, 1 / size.Y)
	local convergedLength = validateAccurateBoundingBoxFlags.convergedLength()
	local product = vector2.Magnitude * convergedLength
	local function fn2(p2, p3: number): boolean
		if p3 >= maxIterations then
			return true
		end

		local maxLengthBetweenVertices = nelderMead.calculateMaxLengthBetweenVertices(p2)

		if maxLengthBetweenVertices <= product then
			return true
		end

		tryYield(p)
		return false
	end

	local object = nelderMead.new(simplex, fn, fn2)
	object:evaluate()

	local v = object.simplex[1]
	shrinkBounds(v, fn, size)

	v = FloatVector.new(
		math.clamp(v[1], 0, 1),
		math.clamp(v[2], 0, 1),
		math.clamp(v[3], 0, 1),
		math.clamp(v[4], 0, 1)
	)

	return true, v
end

local function transformIsAlignedWithAxis(view: CFrame, vector: Vector3): boolean -- 3 equivalent calls inferred from this helper
	if vector:FuzzyEq(view.XVector:Abs()) then
		return true
	elseif vector:FuzzyEq(view.YVector:Abs()) then
		return true
	end

	return false
end

local function alignedExtentsFromReprojectedPoint(viewSpacePosition: Vector3, view: CFrame)
	local state = { X = -math.huge, Y = -math.huge, Z = -math.huge }
	local state2 = { X = math.huge, Y = math.huge, Z = math.huge }
	if transformIsAlignedWithAxis(view, Vector3.xAxis) then -- inferred equivalent call
		state.X = math.max(state.X, viewSpacePosition.X)
		state2.X = math.min(state2.X, viewSpacePosition.X)
	end
	if transformIsAlignedWithAxis(view, Vector3.yAxis) then -- inferred equivalent call
		state.Y = math.max(state.Y, viewSpacePosition.Y)
		state2.Y = math.min(state2.Y, viewSpacePosition.Y)
	end
	if transformIsAlignedWithAxis(view, Vector3.zAxis) then -- inferred equivalent call
		state.Z = math.max(state.Z, viewSpacePosition.Z)
		state2.Z = math.min(state2.Z, viewSpacePosition.Z)
	end

	return Extents.fromMinMax(
		Vector3.new(state2.X, state2.Y, state2.Z),
		Vector3.new(state.X, state.Y, state.Z)
	)
end

local function calculateValidBounds(items, p)
	local extents = Extents.new()

	local v = if getFFlagUGCValidateTinyTrianglesIntersectFix() then {} else nil

	for k, item in items do
		local minimumBoundsForView, v2 = calculateMinimumBoundsForView(item, p)
		if not minimumBoundsForView then
			return false, v2
		end

		local vector2 = Vector2.new(v2[2], v2[3])
		local vector2_2 = Vector2.new(v2[1], v2[4])

		local viewSpacePosition = bodyAssetMasksRenderer.getViewSpacePositionFromNormalized(
			vector2,
			item.viewSpaceBounds
		)
		viewSpacePosition = item.view * viewSpacePosition

		local viewSpacePosition2 = bodyAssetMasksRenderer.getViewSpacePositionFromNormalized(
			vector2_2,
			item.viewSpaceBounds
		)
		viewSpacePosition2 = item.view * viewSpacePosition2

		local result = alignedExtentsFromReprojectedPoint(viewSpacePosition, item.view)

		local result2 = alignedExtentsFromReprojectedPoint(viewSpacePosition2, item.view)

		if getFFlagUGCValidateTinyTrianglesIntersectFix() then
			local unionExtents = Extents.new():unionExtents(result)
			unionExtents = unionExtents:unionExtents(result2)

			local opposingViewId = bodyAssetMasksRenderer.opposingViewIds[k]
			if v[opposingViewId] then
				v[opposingViewId] = unionExtents:intersectExtents(v[opposingViewId])
			else
				v[k] = unionExtents
			end
		else
			extents = extents:unionExtents(result)
			extents = extents:unionExtents(result2)
		end
	end

	if getFFlagUGCValidateTinyTrianglesIntersectFix() then
		for _, v2 in v do
			extents = extents:unionExtents(v2)
		end
		assert(extents:isValid())
	end

	return true, extents
end

local function worldSpacePositionFromPointInMeshPart(vector3: Vector3, instance) -- 1 equivalent call inferred from this helper
	local cframe = instance.CFrame
	local ratio = instance.Size / instance.MeshSize
	return cframe * (vector3 * ratio)
end

local function getHighestInflatingPointInEachAxis(
	object,
	assetMeshesValidationSpaceTransforms,
	editableMeshes,
	callback,
	p
)
	local dict = {
		X = {
			positive = { inflationScale = 0, furthestPointWorldSpace = nil },
			negative = { inflationScale = 0, furthestPointWorldSpace = nil },
		},
		Y = {
			positive = { inflationScale = 0, furthestPointWorldSpace = nil },
			negative = { inflationScale = 0, furthestPointWorldSpace = nil },
		},
		Z = {
			positive = { inflationScale = 0, furthestPointWorldSpace = nil },
			negative = { inflationScale = 0, furthestPointWorldSpace = nil },
		},
	}

	local size = object:size()

	for fullName, editableMesh in editableMeshes do
		local meshVerts, v, v2 = getMeshVerts({ editableMesh = editableMesh, fullName = fullName }, p)
		if not meshVerts then
			return false, v
		end

		local assetMeshesValidationSpaceTransform = assetMeshesValidationSpaceTransforms[fullName]

		for _, v3 in v2 do
			local value = v3 * assetMeshesValidationSpaceTransform.scale
			value = assetMeshesValidationSpaceTransform.CFrame * value
			local furthestPointWorldSpace = worldSpacePositionFromPointInMeshPart(v3, callback(fullName)) -- inferred equivalent call
			local inflationScales = (value - object.max) / size
			local inflationScales2 = (object.min - value) / size

			for _, key in { "X", "Y", "Z" } do
				local entry = dict[key]
				local positive = entry.positive
				local inflationScale = inflationScales[key]
				if inflationScale > positive.inflationScale then
					positive.furthestPointWorldSpace = furthestPointWorldSpace
					positive.inflationScale = inflationScale
				end
				local negative = entry.negative
				local inflationScale2 = inflationScales2[key]
				if inflationScale2 > negative.inflationScale then
					negative.furthestPointWorldSpace = furthestPointWorldSpace
					negative.inflationScale = inflationScale2
				end
			end
		end
	end

	return true, dict
end

local function getBodyPartAssetEditableMeshes(part, p)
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

	local result = {}
	for _, part2 in parts do
		local editableMesh, v = getEditableMeshFromContext(part2, "MeshId", p)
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
		result[part2.Name] = v
	end

	return true, result
end

local function tryReportInflationError(dict, assetTypeEnum)
	local failureReasonsAccumulator = FailureReasonsAccumulator.new()
	local assetTypeToAxisThreshold = validateAccurateBoundingBoxFlags.AssetTypeToAxisThresholds[assetTypeEnum]

	for _, v in { "X", "Y", "Z" } do
		local entry = dict[v]
		local sum = entry.negative.inflationScale + entry.positive.inflationScale
		local entry2 = assetTypeToAxisThreshold[v]

		if sum > entry2 then
			local furthestPointWorldSpaces = {}
			if entry.positive.inflationScale > entry2 * 0.2 then
				table.insert(furthestPointWorldSpaces, entry.positive.furthestPointWorldSpace)
			end
			if entry.negative.inflationScale > entry2 * 0.2 then
				table.insert(furthestPointWorldSpaces, entry.negative.furthestPointWorldSpace)
			end

			local text = ""
			if #furthestPointWorldSpaces > 0 then
				text = " near "
					.. string.format(
						"{%.4f, %.4f, %.4f}",
						furthestPointWorldSpaces[1].X,
						furthestPointWorldSpaces[1].Y,
						furthestPointWorldSpaces[1].Z
					)
				if #furthestPointWorldSpaces > 1 then
					text ..= string.format(
						", and {%.4f, %.4f, %.4f}",
						furthestPointWorldSpaces[2].X,
						furthestPointWorldSpaces[2].Y,
						furthestPointWorldSpaces[2].Z
					)
				end
			end

			local v2 = sum * 100
			local v3 = entry2 * 100

			failureReasonsAccumulator:updateReasons(false, { string.format(
					"Detected low visibility geometry%s that increases %s bounding box size by %.2f%% (threshold is %.2f%%) in the %s axis. Remove the geometry or increase its size so that it is more visible",
					text,
					assetTypeEnum.Name,
					v2,
					v3,
					v
				) })
		end
	end

	return failureReasonsAccumulator
end

local ValidateAccurateBoundingBoxRasterMethod = {}

local dict

function ValidateAccurateBoundingBoxRasterMethod.getBoundsViewsForAssetType(assetTypeEnum)
	if not dict then
		local function fn() -- 4 equivalent calls inferred from this helper
			local viewIdSet = {}
			for _, viewId in bodyAssetMasksRenderer.viewIds do
				viewIdSet[viewId] = true
			end
			return viewIdSet
		end
		local viewIdSet = fn() -- inferred equivalent call
		viewIdSet[bodyAssetMasksRenderer.viewIds.Left] = false
		viewIdSet[bodyAssetMasksRenderer.viewIds.Bottom] = false
		local viewIdSet2 = fn() -- inferred equivalent call
		viewIdSet2[bodyAssetMasksRenderer.viewIds.Right] = false
		viewIdSet2[bodyAssetMasksRenderer.viewIds.Bottom] = false
		local viewIdSet3 = fn() -- inferred equivalent call
		viewIdSet3[bodyAssetMasksRenderer.viewIds.Left] = false
		viewIdSet3[bodyAssetMasksRenderer.viewIds.Bottom] = false
		local viewIdSet4 = fn() -- inferred equivalent call
		viewIdSet4[bodyAssetMasksRenderer.viewIds.Right] = false
		viewIdSet4[bodyAssetMasksRenderer.viewIds.Bottom] = false

		dict = {
			[Enum.AssetType.DynamicHead] = nil,
			[Enum.AssetType.Torso] = nil,
			[Enum.AssetType.LeftArm] = viewIdSet,
			[Enum.AssetType.RightArm] = viewIdSet2,
			[Enum.AssetType.LeftLeg] = viewIdSet3,
			[Enum.AssetType.RightLeg] = viewIdSet4,
		}
	end

	return dict[assetTypeEnum]
end

function ValidateAccurateBoundingBoxRasterMethod.validate(instance, p, p2)
	local assetTypeEnum = p2.assetTypeEnum
	assert(assetTypeEnum)

	local function findMeshHandle(childName: string)
		if assetTypeEnum == Enum.AssetType.DynamicHead then
			return instance
		end
		return (instance:FindFirstChild(childName))
	end

	local boundsViews = ValidateAccurateBoundingBoxRasterMethod.getBoundsViewsForAssetType(assetTypeEnum)
	local v = {}
	if boundsViews then
		for k, boundsView in boundsViews do
			if boundsView then
				assert(p.bodyAssetMasks[k])
				v[k] = p.bodyAssetMasks[k]
			end
		end
	else
		v = p.bodyAssetMasks
	end

	local maskZeroedBelowRows = {}
	if assetTypeEnum == Enum.AssetType.DynamicHead and validateAccurateBoundingBoxFlags.neckAttachmentCrop() then
		local headNeckAttachmentMeshLocalPosition = getHeadNeckAttachmentMeshLocalPosition(instance) -- inferred equivalent call
		if headNeckAttachmentMeshLocalPosition then
			local neckAttachmentCropMargin = validateAccurateBoundingBoxFlags.neckAttachmentCropMargin()
			local dict = {}
			for k, data in v do
				local flag = k ~= bodyAssetMasksRenderer.viewIds.Top and k ~= bodyAssetMasksRenderer.viewIds.Bottom
				if flag then
					local result = projectMeshLocalPointToImageRow(headNeckAttachmentMeshLocalPosition, data)
					local mask = data.mask
					local y = mask.Size.Y
					local v2 = neckAttachmentCropMargin * (y - 1) / 2
					local maskZeroedBelowRow = cloneMaskZeroedBelowRow(mask, result + v2)
					table.insert(maskZeroedBelowRows, maskZeroedBelowRow)

					dict[k] = {
						mask = maskZeroedBelowRow,
						view = data.view,
						viewSpaceBounds = data.viewSpaceBounds,
						viewId = data.viewId,
					}
				else
					dict[k] = data
				end
			end
			v = dict
		end
	end

	local function fn()
		local validBounds, object = calculateValidBounds(v, p2)

		if not validBounds then
			return false, object
		end

		local assetMeshesValidationSpaceTransforms = AssetCalculator.getAssetMeshesValidationSpaceTransforms(
			instance,
			p2
		)

		local bodyPartAssetEditableMeshes, items = getBodyPartAssetEditableMeshes(instance, p2)
		if not bodyPartAssetEditableMeshes then
			return false, items
		end

		local highestInflatingPointInEachAxis, v2 = getHighestInflatingPointInEachAxis(
			object,
			assetMeshesValidationSpaceTransforms,
			items,
			findMeshHandle,
			p2
		)
		if not highestInflatingPointInEachAxis then
			return false, v2
		end

		local failureReasonsAccumulator = tryReportInflationError(v2, assetTypeEnum)

		if not failureReasonsAccumulator:getFinalResults() then
			Analytics.reportFailure(Analytics.ErrorType.validateAccurateBoundingBox, nil, p2)
		end

		return failureReasonsAccumulator:getFinalResults()
	end

	local v2, v3 = fn()

	for _, maskZeroedBelowRow in maskZeroedBelowRows do
		maskZeroedBelowRow:Destroy()
	end

	return v2, v3
end

return ValidateAccurateBoundingBoxRasterMethod