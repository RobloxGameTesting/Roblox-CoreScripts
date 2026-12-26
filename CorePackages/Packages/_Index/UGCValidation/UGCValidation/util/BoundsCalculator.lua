local Package = script.Parent.Parent
local Constants = require(Package.Constants)
local Types = require(Package.util.Types)
local ConstantsInterface = require(Package.ConstantsInterface)
local AssetCalculator = require(Package.util.AssetCalculator)
local getPartNamesInHierarchyOrder = require(Package.util.getPartNamesInHierarchyOrder)
local getMeshVerts = require(Package.util.getMeshVerts)
local getMeshInfo = require(Package.util.getMeshInfo)
local BoundsDataUtils = require(Package.util.BoundsDataUtils)
local getExpectedPartSize = require(Package.util.getExpectedPartSize)
local R15plusUtils = require(Package.util.R15plusUtils)
local getAttachmentCFrameInPartSpace = require(Package.util.getAttachmentCFrameInPartSpace)

local BoundsCalculator = {}

local function orientSingleAssetToWorldAxes(world, assetType, callback)
	if
		assetType ~= Enum.AssetType.LeftArm
		and assetType ~= Enum.AssetType.RightArm
		and assetType ~= Enum.AssetType.LeftLeg
		and assetType ~= Enum.AssetType.RightLeg
	then
		return
	end

	local straightenedLimb = AssetCalculator.calculateStraightenedLimb(assetType, world, callback)

	for k, v in straightenedLimb do
		world[k] = v
	end
end

local function orientFullBodyArmsLegsToWorldAxes(allTransformsForFullBody, callback)
	local function orientAndMoveParts(assetType, p: string)
		orientSingleAssetToWorldAxes(allTransformsForFullBody, assetType, callback)

		local partNamesInHierarchyOrder = getPartNamesInHierarchyOrder(assetType)
		local instance = callback(partNamesInHierarchyOrder[1])

		local rigAttachmentToParent = ConstantsInterface.getRigAttachmentToParent(assetType, instance.Name)

		local child = instance:FindFirstChild(rigAttachmentToParent, R15plusUtils.checkFlagEnabledForAllowHrd())
		assert(child)
		local product = allTransformsForFullBody[instance.Name] * getAttachmentCFrameInPartSpace(child)

		local instance2 = callback(p)
		assert(instance2)

		local child2 = instance2:FindFirstChild(rigAttachmentToParent, R15plusUtils.checkFlagEnabledForAllowHrd())
		assert(child2)
		local product2 = allTransformsForFullBody[instance2.Name] * getAttachmentCFrameInPartSpace(child2)

		local offset = product2.Position - product.Position

		for _, key in partNamesInHierarchyOrder do
			allTransformsForFullBody[key] = CFrame.new(allTransformsForFullBody[key].Position + offset)
				* allTransformsForFullBody[key].Rotation
		end
	end

	orientAndMoveParts(Enum.AssetType.LeftArm, "UpperTorso")
	orientAndMoveParts(Enum.AssetType.RightArm, "UpperTorso")
	orientAndMoveParts(Enum.AssetType.LeftLeg, "LowerTorso")
	orientAndMoveParts(Enum.AssetType.RightLeg, "LowerTorso")
end

local function calculateBoundsDataForPart(p, instance, cframe: CFrame, p2, p3)
	assert((p ~= nil) ~= (p3 ~= nil))

	local meshSize = instance.MeshSize

	local expectedPartSize = getExpectedPartSize(instance, p2)
	local ratio = expectedPartSize / meshSize

	local v

	if p3 then
		if p3.meshData and p3.meshData[instance.MeshId] then
			local verts = p3.meshData[instance.MeshId].verts
			if verts then
				v = verts
			end
		end
		if not v then
			return false, { "Verts not found in data cache" }
		end
	end

	if not v then
		local meshVerts, v2, v3 = getMeshVerts(p, p2)
		if not meshVerts then
			return meshVerts, v2
		end
		v = v3
	end

	local overallBounds = {}
	for _, v2 in v do
		BoundsDataUtils.expandMeshBounds(overallBounds, cframe:PointToWorldSpace(v2 * ratio))
	end

	for _, attachment in ConstantsInterface.getAttachments(nil, instance.Name) do
		if string.match(attachment, "RigAttachment$") == nil then
			continue
		end

		local child = instance:FindFirstChild(attachment, R15plusUtils.checkFlagEnabledForAllowHrd())
		assert(child)

		local product = cframe * getAttachmentCFrameInPartSpace(child)
		BoundsDataUtils.expandRigAttachmentBounds(overallBounds, product.Position)
	end

	BoundsDataUtils.setOverallBounds(overallBounds)
	return true, nil, overallBounds
end

local function buildValidationContextFromRenderMeshes(descendant, assetTypeEnum, byName)
	local editableMeshes = {}
	local descendants = descendant:GetDescendants()
	table.insert(descendants, descendant)
	for _, descendant2 in descendants do
		local entry = byName[descendant2.Name]
		if entry and entry.editable then
			editableMeshes[descendant2] = {
				MeshId = { instance = entry.editable, created = entry.createdInValidation or false },
			}
		end
	end
	return {
		assetTypeEnum = assetTypeEnum,
		editableMeshes = editableMeshes,
	}
end

local function calculateAllPartsBoundsData(items, callback, p, p2)
	local result = {}
	for k, item in items do
		local instance = callback(k)

		local v
		if not p2 then
			local meshInfo, v2, v3 = getMeshInfo(instance, Constants.MESH_CONTENT_TYPE.RENDER_MESH, p)
			if not meshInfo then
				return meshInfo, v2
			end
			v = v3
		end

		local boundsDataForPart, v2, v3 = calculateBoundsDataForPart(v, instance, item, p, p2)
		if not boundsDataForPart then
			return boundsDataForPart, v2
		end
		result[k] = v3
	end
	return true, nil, result
end

local function calculateTotalBoundsForAsset(items, callback, p)
	local allPartsBoundsData, v, v2 = calculateAllPartsBoundsData(items, callback, p)
	if not allPartsBoundsData then
		return allPartsBoundsData, v
	end

	local v3 = {}
	for _, v4 in v2 do
		v3 = BoundsDataUtils.combineBounds(v3, v4)
	end
	return true, nil, v3
end

local function calculatePartBounds(instance, validationContextFromRenderMeshes)
	local items = { [instance.Name] = CFrame.new() }
	local function findMeshHandle(name: string)
		assert(name == instance.Name)
		return instance
	end

	local totalBoundsForAsset, v, v2 = calculateTotalBoundsForAsset(
		items,
		findMeshHandle,
		validationContextFromRenderMeshes
	)
	if not totalBoundsForAsset then
		return totalBoundsForAsset, v
	end
	return true, nil, v2
end

function BoundsCalculator.calculateAssetBounds(instance, validationContextFromRenderMeshes)
	local assetTypeEnum = validationContextFromRenderMeshes.assetTypeEnum
	assert(assetTypeEnum)

	if assetTypeEnum == Enum.AssetType.DynamicHead then
		return calculatePartBounds(instance, validationContextFromRenderMeshes)
	end

	local allTransformsForAsset = AssetCalculator.calculateAllTransformsForAsset(assetTypeEnum, instance)

	local function findMeshHandle(childName: string): Instance?
		return (instance:FindFirstChild(childName))
	end

	orientSingleAssetToWorldAxes(allTransformsForAsset, assetTypeEnum, findMeshHandle)

	local totalBoundsForAsset, v, v2 = calculateTotalBoundsForAsset(
		allTransformsForAsset,
		findMeshHandle,
		validationContextFromRenderMeshes
	)
	if not totalBoundsForAsset then
		return totalBoundsForAsset, v
	end
	return true, nil, v2
end

function BoundsCalculator.calculateIndividualAssetPartsData(instance, validationContextFromRenderMeshes)
	local assetTypeEnum = validationContextFromRenderMeshes.assetTypeEnum
	assert(assetTypeEnum)

	local allTransformsForAsset = AssetCalculator.calculateAllTransformsForAsset(assetTypeEnum, instance)

	local function findMeshHandle(childName: string)
		if assetTypeEnum == Enum.AssetType.DynamicHead then
			return instance
		end
		return (instance:FindFirstChild(childName))
	end

	orientSingleAssetToWorldAxes(allTransformsForAsset, assetTypeEnum, findMeshHandle)

	local allPartsBoundsData, v, boundsData = calculateAllPartsBoundsData(
		allTransformsForAsset,
		findMeshHandle,
		validationContextFromRenderMeshes
	)
	if not allPartsBoundsData then
		return allPartsBoundsData, v
	end

	local result = {}
	for k, boundsData2 in boundsData do
		result[k] = { boundsData = boundsData2, cframe = allTransformsForAsset[k] }
	end
	return true, nil, result
end

function BoundsCalculator.calculateIndividualFullBodyPartsData(
	items,
	validationContextFromRenderMeshes,
	p,
	flag: boolean
)
	local function findMeshHandle(key: string)
		return items[key]
	end

	local allTransformsForFullBody = AssetCalculator.calculateAllTransformsForFullBody(items)
	if flag then
		orientFullBodyArmsLegsToWorldAxes(allTransformsForFullBody, findMeshHandle)
	end

	local allPartsBoundsData, v, boundsData = calculateAllPartsBoundsData(
		allTransformsForFullBody,
		findMeshHandle,
		validationContextFromRenderMeshes,
		p
	)
	if not allPartsBoundsData then
		return allPartsBoundsData, v
	end

	local result = {}
	for k, boundsData2 in boundsData do
		result[k] = { boundsData = boundsData2, cframe = allTransformsForFullBody[k] }
	end
	return true, nil, result
end

function BoundsCalculator.calculateFullBodyBounds(items, validationContextFromRenderMeshes)
	local function findMeshHandle(key: string)
		return items[key]
	end

	local allTransformsForFullBody = AssetCalculator.calculateAllTransformsForFullBody(items)
	orientFullBodyArmsLegsToWorldAxes(allTransformsForFullBody, findMeshHandle)

	local totalBoundsForAsset, v, v2 = calculateTotalBoundsForAsset(
		allTransformsForFullBody,
		findMeshHandle,
		validationContextFromRenderMeshes
	)
	if not totalBoundsForAsset then
		return totalBoundsForAsset, v
	end
	return true, nil, v2
end

function BoundsCalculator.calculateAssetBoundsFromData(instance, assetTypeEnum, p)
	local validationContextFromRenderMeshes = buildValidationContextFromRenderMeshes(instance, assetTypeEnum, p)
	return BoundsCalculator.calculateAssetBounds(instance, validationContextFromRenderMeshes)
end

function BoundsCalculator.calculateFullBodyBoundsFromData(items, p)
	local key = next(items)
	if not key then
		return false, { "No body parts provided" }
	end
	local parent = items[key].Parent
	local validationContextFromRenderMeshes = buildValidationContextFromRenderMeshes(parent, nil, p)
	return BoundsCalculator.calculateFullBodyBounds(items, validationContextFromRenderMeshes)
end

function BoundsCalculator.calculateIndividualAssetPartsDataFromData(instance, assetTypeEnum, p)
	local validationContextFromRenderMeshes = buildValidationContextFromRenderMeshes(instance, assetTypeEnum, p)
	return BoundsCalculator.calculateIndividualAssetPartsData(instance, validationContextFromRenderMeshes)
end

function BoundsCalculator.calculateIndividualFullBodyPartsDataFromData(items, p)
	local key = next(items)
	if not key then
		return false, { "No body parts provided" }
	end
	local parent = items[key].Parent
	local validationContextFromRenderMeshes = buildValidationContextFromRenderMeshes(parent, nil, p)
	return BoundsCalculator.calculateIndividualFullBodyPartsData(items, validationContextFromRenderMeshes, nil, true)
end

return BoundsCalculator