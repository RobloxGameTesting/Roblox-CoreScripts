local Package = script.Parent.Parent
local Cryo = require(Package.Parent.Cryo)

local ConstantsInterface = require(Package.ConstantsInterface)

local Types = require(Package.util.Types)
local canBeNormalized = require(Package.util.canBeNormalized)
local getPartNamesInHierarchyOrder = require(Package.util.getPartNamesInHierarchyOrder)
local AssetTraversalUtils = require(Package.util.AssetTraversalUtils)
local getMeshScales = require(Package.util.getMeshScales)
local R15plusUtils = require(Package.util.R15plusUtils)
local getAttachmentCFrameInPartSpace = require(Package.util.getAttachmentCFrameInPartSpace)

local lowerTorso = {
	root = "LowerTorso",
	children = {
		UpperTorso = {
			children = {
				Head = AssetTraversalUtils.assetHierarchy[Enum.AssetType.DynamicHead],
				LeftUpperArm = AssetTraversalUtils.assetHierarchy[Enum.AssetType.LeftArm],
				RightUpperArm = AssetTraversalUtils.assetHierarchy[Enum.AssetType.RightArm],
			},
		},
		LeftUpperLeg = AssetTraversalUtils.assetHierarchy[Enum.AssetType.LeftLeg],
		RightUpperLeg = AssetTraversalUtils.assetHierarchy[Enum.AssetType.RightLeg],
	},
}

local v = {
	root = "HumanoidRootPart",
	children = { LowerTorso = lowerTorso },
}

local AssetCalculator = {}

local function calculateCFrame(position: Vector3, position2: Vector3)
	local offset = position - position2

	if not canBeNormalized(offset) then
		return
	end

	offset = offset.Unit

	local unit = offset:Cross(Vector3.zAxis).Unit
	if not canBeNormalized(unit) then
		local v = if offset.Z < 0 then Vector3.yAxis else -Vector3.yAxis
		unit = offset:Cross(v).Unit
	end
	local unit2 = unit:Cross(offset).Unit

	return CFrame.fromMatrix(position, unit, offset, unit2)
end

local function calculatePartTransformInHierarchy(instance, p: string?, cframe: CFrame, callback, byName)
	local v = if byName and byName[instance.Name] then byName[instance.Name] else CFrame.new()

	if p then
		local instance2 = callback(p)
		assert(instance2)

		local rigAttachmentToParent = ConstantsInterface.getRigAttachmentToParent(nil, instance.Name)

		local child = instance2:FindFirstChild(rigAttachmentToParent, R15plusUtils.checkFlagEnabledForAllowHrd())
		assert(child)

		local child2 = instance:FindFirstChild(rigAttachmentToParent, R15plusUtils.checkFlagEnabledForAllowHrd())
		assert(child2)

		local product = cframe * getAttachmentCFrameInPartSpace(child) * v

		return product * getAttachmentCFrameInPartSpace(child2):Inverse()
	end
	return v
end

local function calculateHierarchyTransforms(node, callback, p)
	local partTransformInHierarchiesByName = {}

	local function calculateAllTransformsInternal(root: string, p2: string?, node, cframe: CFrame)
		local instance = callback(root)
		assert(instance)

		local partTransformInHierarchy = calculatePartTransformInHierarchy(instance, p2, cframe, callback, p)
		partTransformInHierarchiesByName[instance.Name] = partTransformInHierarchy

		if not node.children then
			return
		end
		for k, child in node.children do
			calculateAllTransformsInternal(k, root, child, partTransformInHierarchy)
		end
	end

	calculateAllTransformsInternal(node.root, nil, node, CFrame.new())
	return partTransformInHierarchiesByName
end

local function calculateLocalSpaceTransform(cframe: CFrame, cframe2: CFrame): CFrame -- 2 equivalent calls inferred from this helper
	local product = cframe.Rotation:Inverse() * cframe2.Rotation
	local position = cframe.Rotation:Inverse() * (cframe2.Position - cframe.Position)

	return CFrame.new(position) * product
end

local function calculateAssetCFrameFromPartsCFrames(assetType, allTransformsForAsset) -- 1 equivalent call inferred from this helper
	local partNamesInHierarchyOrder = getPartNamesInHierarchyOrder(assetType)
	local position = allTransformsForAsset[partNamesInHierarchyOrder[1]].Position
	local position2 = allTransformsForAsset[partNamesInHierarchyOrder[3]].Position

	return calculateCFrame(position, position2)
end

local function assertTypesToOrient(assetType) -- 2 equivalent calls inferred from this helper
	assert(
		assetType == Enum.AssetType.LeftArm
			or assetType == Enum.AssetType.RightArm
			or assetType == Enum.AssetType.LeftLeg
			or assetType == Enum.AssetType.RightLeg
	)
end

local function getAttachmentCFrame(instance, childName: string, cframe: CFrame) -- 4 equivalent calls inferred from this helper
	local child = instance:FindFirstChild(childName, R15plusUtils.checkFlagEnabledForAllowHrd())
	assert(child)
	return cframe * getAttachmentCFrameInPartSpace(child)
end

function AssetCalculator.calculatePartCFrameFromRigAttachments(assetTypeEnum, instance, cframe: CFrame)
	assertTypesToOrient(assetTypeEnum) -- inferred equivalent call

	local rigAttachmentToParent = ConstantsInterface.getRigAttachmentToParent(assetTypeEnum, instance.Name)
	if rigAttachmentToParent == "" then
		return
	end
	local attachmentCFrame = getAttachmentCFrame(instance, rigAttachmentToParent, cframe) -- inferred equivalent call
	local assetRigChild = AssetTraversalUtils.getAssetRigChild(assetTypeEnum, instance.Name)
	if not assetRigChild then
		return
	end

	local rigAttachmentToParent2 = ConstantsInterface.getRigAttachmentToParent(assetTypeEnum, assetRigChild)
	local attachmentCFrame2 = getAttachmentCFrame(instance, rigAttachmentToParent2, cframe) -- inferred equivalent call

	return calculateCFrame(attachmentCFrame.Position, attachmentCFrame2.Position)
end

function AssetCalculator.calculateStraightenedLimb(assetTypeEnum, allTransformsForAsset, callback)
	assertTypesToOrient(assetTypeEnum) -- inferred equivalent call

	local joined = Cryo.Dictionary.join(allTransformsForAsset)

	local position
	local cframe = CFrame.new()
	for _, v in getPartNamesInHierarchyOrder(assetTypeEnum) do
		local instance = callback(v)

		local currentCFrame = cframe
		local assetRigChild = AssetTraversalUtils.getAssetRigChild(assetTypeEnum, v)

		local flag = assetRigChild == nil
		if not flag then
			currentCFrame = AssetCalculator.calculatePartCFrameFromRigAttachments(
				assetTypeEnum,
				instance,
				allTransformsForAsset[v]
			) or currentCFrame
		end

		joined[v] = calculateLocalSpaceTransform(currentCFrame, allTransformsForAsset[v]) -- inferred equivalent call

		if position then
			local attachmentCFrame = getAttachmentCFrame( -- inferred equivalent call
				instance,
				ConstantsInterface.getRigAttachmentToParent(assetTypeEnum, v),
				joined[v]
			)

			local offset = position - attachmentCFrame.Position
			joined[v] = CFrame.new(joined[v].Position + offset) * joined[v].Rotation
		end

		if not flag then
			cframe = currentCFrame

			position = getAttachmentCFrame( -- inferred equivalent call
				instance,
				ConstantsInterface.getRigAttachmentToParent(assetTypeEnum, assetRigChild),
				joined[v]
			).Position
		end
	end
	return joined
end

function AssetCalculator.calculateAssetCFrame(assetType, instance)
	local allTransformsForAsset = AssetCalculator.calculateAllTransformsForAsset(assetType, instance)
	if Enum.AssetType.DynamicHead == assetType then
		return allTransformsForAsset.Head
	elseif Enum.AssetType.Torso == assetType then
		return allTransformsForAsset.LowerTorso
	end

	return calculateAssetCFrameFromPartsCFrames(assetType, allTransformsForAsset)
end

function AssetCalculator.calculateAllTransformsForAsset(assetType, instance)
	if Enum.AssetType.DynamicHead == assetType then
		return { Head = CFrame.new() }
	end

	local function findMeshHandle(childName: string): Instance?
		return (instance:FindFirstChild(childName))
	end

	return calculateHierarchyTransforms(AssetTraversalUtils.assetHierarchy[assetType], findMeshHandle)
end

function AssetCalculator.calculateAllTransformsForFullBody(dict, p)
	local function findMeshHandle(key: string)
		return dict[key]
	end

	local node = if p then v else lowerTorso
	return calculateHierarchyTransforms(node, findMeshHandle, p)
end

function AssetCalculator.calculatePartsLocalToAsset(assetType, allTransformsForAsset)
	assert(
		assetType == Enum.AssetType.LeftArm
			or assetType == Enum.AssetType.RightArm
			or assetType == Enum.AssetType.LeftLeg
			or assetType == Enum.AssetType.RightLeg
	)
	local assetCFrameFromPartsCFrames = calculateAssetCFrameFromPartsCFrames(assetType, allTransformsForAsset) -- inferred equivalent call
	local partsLocalToAsset = {}
	for _, key in getPartNamesInHierarchyOrder(assetType) do
		partsLocalToAsset[key] = if assetCFrameFromPartsCFrames
			then calculateLocalSpaceTransform(assetCFrameFromPartsCFrames, allTransformsForAsset[key]) -- inferred equivalent call
			else allTransformsForAsset[key]
	end
	return partsLocalToAsset
end

function AssetCalculator.getBodyPartsToParents()
	local roots = {}

	local function calculateAllTransformsInternal(root: string, root2: string?, lowerTorso) -- 1 equivalent call inferred from this helper
		roots[root] = root2 or "HumanoidRootPart"

		if not lowerTorso.children then
			return
		end
		for k, child in lowerTorso.children do
			calculateAllTransformsInternal(k, root, child)
		end
	end

	calculateAllTransformsInternal(lowerTorso.root, nil, lowerTorso) -- inferred equivalent call
	return roots
end

function AssetCalculator.getAssetMeshesValidationSpaceTransforms(instance, p)
	local assetTypeEnum = p.assetTypeEnum
	assert(assetTypeEnum)

	local names = {}
	if assetTypeEnum == Enum.AssetType.DynamicHead then
		table.insert(names, instance.Name)
	else
		for _, part in instance:GetChildren() do
			if part:IsA("MeshPart") then
				table.insert(names, part.Name)
			end
		end
	end

	local allTransformsForAsset = AssetCalculator.calculateAllTransformsForAsset(assetTypeEnum, instance)

	local function findMeshHandle(childName: string)
		if assetTypeEnum == Enum.AssetType.DynamicHead then
			return instance
		end
		return (instance:FindFirstChild(childName))
	end

	if assetTypeEnum ~= Enum.AssetType.DynamicHead and assetTypeEnum ~= Enum.AssetType.Torso then
		local straightenedLimb = AssetCalculator.calculateStraightenedLimb(
			assetTypeEnum,
			allTransformsForAsset,
			findMeshHandle
		)

		for k, v in straightenedLimb do
			allTransformsForAsset[k] = v
		end
	end

	local meshScales = getMeshScales(names, findMeshHandle, p)

	local assetMeshesValidationSpaceTransforms = {}
	for _, name in names do
		assetMeshesValidationSpaceTransforms[name] = { CFrame = allTransformsForAsset[name], scale = meshScales[name] }
	end

	return assetMeshesValidationSpaceTransforms
end

return AssetCalculator