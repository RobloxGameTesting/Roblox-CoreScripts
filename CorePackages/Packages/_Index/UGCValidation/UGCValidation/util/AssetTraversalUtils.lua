local Package = script.Parent.Parent
local Types = require(Package.util.Types)
local calculateMinMax = require(Package.util.calculateMinMax)
local getExpectedPartSize = require(Package.util.getExpectedPartSize)
local ConstantsInterface = require(Package.ConstantsInterface)
local getPartNamesInHierarchyOrder = require(Package.util.getPartNamesInHierarchyOrder)
local R15plusUtils = require(Package.util.R15plusUtils)
local getAttachmentCFrameInPartSpace = require(Package.util.getAttachmentCFrameInPartSpace)
local AssetTraversalUtils = {}

function AssetTraversalUtils.calculateBounds(p, instance, cframe: CFrame, state, p2)
	if p2 then
		local expectedPartSize = getExpectedPartSize(instance, p2)
		state.minMeshCorner, state.maxMeshCorner = calculateMinMax(
			state.minMeshCorner,
			state.maxMeshCorner,
			cframe:PointToWorldSpace(-(expectedPartSize / 2)),
			cframe:PointToWorldSpace(-(expectedPartSize / 2))
		)

		state.minMeshCorner, state.maxMeshCorner = calculateMinMax(
			state.minMeshCorner,
			state.maxMeshCorner,
			cframe:PointToWorldSpace(expectedPartSize / 2),
			cframe:PointToWorldSpace(expectedPartSize / 2)
		)
	else
		state.minMeshCorner, state.maxMeshCorner = calculateMinMax(
			state.minMeshCorner,
			state.maxMeshCorner,
			cframe:PointToWorldSpace(-(instance.Size / 2)),
			cframe:PointToWorldSpace(-(instance.Size / 2))
		)

		state.minMeshCorner, state.maxMeshCorner = calculateMinMax(
			state.minMeshCorner,
			state.maxMeshCorner,
			cframe:PointToWorldSpace(instance.Size / 2),
			cframe:PointToWorldSpace(instance.Size / 2)
		)
	end

	for _, childName in ConstantsInterface.getAttachments(p, instance.Name) do
		local child = instance:FindFirstChild(childName, R15plusUtils.checkFlagEnabledForAllowHrd())
		assert(child)

		if string.match(child.Name, "RigAttachment$") == nil then
			continue
		end

		local product = cframe * getAttachmentCFrameInPartSpace(child)
		state.minRigAttachment, state.maxRigAttachment = calculateMinMax(
			state.minRigAttachment,
			state.maxRigAttachment,
			product.Position,
			product.Position
		)
	end

	state.minOverall, state.maxOverall = calculateMinMax(
		state.minOverall,
		state.maxOverall,
		state.minMeshCorner,
		state.maxMeshCorner
	)

	state.minOverall, state.maxOverall = calculateMinMax(
		state.minOverall,
		state.maxOverall,
		state.minRigAttachment,
		state.maxRigAttachment
	)
end

function AssetTraversalUtils.traverseHierarchy(
	byChildName,
	instance,
	p,
	childName: string?,
	cframe: CFrame,
	childName2: string,
	child,
	state,
	p2
)
	assert((byChildName ~= nil) ~= ((instance and p) ~= nil))

	local instance2
	if byChildName then
		instance2 = byChildName[childName2]
	else
		instance2 = instance:FindFirstChild(childName2)
	end

	assert(instance2)

	local v

	if childName then
		local instance3
		if byChildName then
			instance3 = byChildName[childName]
		else
			instance3 = instance:FindFirstChild(childName)
		end

		assert(instance3)

		local rigAttachmentToParent = ConstantsInterface.getRigAttachmentToParent(p, childName2)

		local child2 = instance3:FindFirstChild(rigAttachmentToParent, R15plusUtils.checkFlagEnabledForAllowHrd())
		assert(child2)

		local child3 = instance2:FindFirstChild(rigAttachmentToParent, R15plusUtils.checkFlagEnabledForAllowHrd())
		assert(child3)

		local product = cframe * getAttachmentCFrameInPartSpace(child2)
		v = product * getAttachmentCFrameInPartSpace(child3):Inverse()
	else
		v = CFrame.new()
	end
	AssetTraversalUtils.calculateBounds(p, instance2, v, state, p2)

	if child.children then
		for k, child2 in child.children do
			AssetTraversalUtils.traverseHierarchy(
				byChildName,
				instance,
				p,
				childName2,
				v,
				k,
				child2,
				state,
				p2
			)
		end
	end
end

local dict
local function initRigParentToChild()
	if dict then
		return
	end
	dict = {}

	for _, v in { Enum.AssetType.LeftArm, Enum.AssetType.RightArm, Enum.AssetType.LeftLeg, Enum.AssetType.RightLeg } do
		local partNamesInHierarchyOrder = getPartNamesInHierarchyOrder(v)
		dict[v] = {}
		for i = 1, #partNamesInHierarchyOrder - 1 do
			dict[v][partNamesInHierarchyOrder[i]] = partNamesInHierarchyOrder[i + 1]
		end
	end
end

function AssetTraversalUtils.getAssetRigChild(key, key2: string)
	initRigParentToChild()

	local result = assert(dict[key], "Invalid asset type")
	return result[key2]
end

AssetTraversalUtils.assetHierarchy = {
	[Enum.AssetType.DynamicHead] = { root = "Head" },
	[Enum.AssetType.Torso] = {
		root = "LowerTorso",
		children = { UpperTorso = {} },
	},
	[Enum.AssetType.LeftArm] = {
		root = "LeftUpperArm",
		children = {
			LeftLowerArm = {
				children = { LeftHand = {} },
			},
		},
	},
	[Enum.AssetType.RightArm] = {
		root = "RightUpperArm",
		children = {
			RightLowerArm = {
				children = { RightHand = {} },
			},
		},
	},
	[Enum.AssetType.LeftLeg] = {
		root = "LeftUpperLeg",
		children = {
			LeftLowerLeg = {
				children = { LeftFoot = {} },
			},
		},
	},
	[Enum.AssetType.RightLeg] = {
		root = "RightUpperLeg",
		children = {
			RightLowerLeg = {
				children = { RightFoot = {} },
			},
		},
	},
}

return AssetTraversalUtils