local Package = script.Parent.Parent
local Types = require(Package.util.Types)
local AssetTraversalUtils = require(Package.util.AssetTraversalUtils)
local ConstantsInterface = require(Package.ConstantsInterface)
local R15plusUtils = require(Package.util.R15plusUtils)
local getAttachmentCFrameInPartSpace = require(Package.util.getAttachmentCFrameInPartSpace)

return function(part, part2, p, assetType, p2): boolean
	local v = {}
	if Enum.AssetType.DynamicHead == assetType then
		AssetTraversalUtils.calculateBounds(assetType, p, CFrame.new(), v, p2)
		part.CFrame = CFrame.new()
		part2.CFrame = CFrame.new()

		part.Size = part2.Size
	else
		local node = AssetTraversalUtils.assetHierarchy[assetType]
		AssetTraversalUtils.traverseHierarchy(
			nil,
			p,
			assetType,
			nil,
			CFrame.new(),
			node.root,
			node,
			v,
			p2
		)
		local function moveParts(instance, childName: string?, cframe: CFrame, childName2: string, node) -- 1 equivalent call inferred from this helper
			local child = instance:FindFirstChild(childName2)
			local cframe2 = cframe
			if childName then
				local child2 = instance:FindFirstChild(childName)
				local rigAttachmentToParent = ConstantsInterface.getRigAttachmentToParent(assetType, childName2)
				local child3 = child2:FindFirstChild(
					rigAttachmentToParent,
					R15plusUtils.checkFlagEnabledForAllowHrd()
				)
				local child4 = child:FindFirstChild(
					rigAttachmentToParent,
					R15plusUtils.checkFlagEnabledForAllowHrd()
				)
				local product = cframe2 * getAttachmentCFrameInPartSpace(child3)
				cframe2 = product * getAttachmentCFrameInPartSpace(child4):Inverse()
			end
			child.CFrame = cframe2
			if node.children then
				for k, child2 in node.children do
					moveParts(instance, childName2, cframe2, k, child2)
				end
			end
		end
		moveParts(part2, nil, CFrame.new(), node.root, node) -- inferred equivalent call
		local _ = Vector3.new()
		local _ = Vector3.new()
		local vector = if v.maxOverall then v.maxOverall else Vector3.new()
		local vector_2 = if v.minOverall then v.minOverall else Vector3.new()
		if v.minOverall == nil or v.maxOverall == nil then
			return false
		end
		part.Size = Vector3.new(vector.X - vector_2.X, vector.Y - vector_2.Y, vector.Z - vector_2.Z)
		part.Position = Vector3.new(
			vector_2.X + part.Size.X / 2,
			vector_2.Y + part.Size.Y / 2,
			vector_2.Z + part.Size.Z / 2
		)
	end

	return true
end