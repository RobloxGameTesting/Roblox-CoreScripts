local parent = script.Parent.Parent

local AssetCalculator = require(parent.util.AssetCalculator)

local CurveAnimationHierarchyUtils = {}

local bodyPartsToParents

function CurveAnimationHierarchyUtils.getBodyPartToParentMap()
	if not bodyPartsToParents then
		bodyPartsToParents = AssetCalculator.getBodyPartsToParents()
	end
	return bodyPartsToParents
end

CurveAnimationHierarchyUtils.humanoidRootPartName = "HumanoidRootPart"
CurveAnimationHierarchyUtils.FaceControlsName = "FaceControls"

function CurveAnimationHierarchyUtils.folderHasAnimationTracks(instance): boolean
	local position = instance:FindFirstChild("Position")
	local rotation = instance:FindFirstChild("Rotation")
	return position ~= nil and position:IsA("Vector3Curve")
		or rotation ~= nil and (rotation:IsA("EulerRotationCurve") or rotation:IsA("RotationCurve"))
end

function CurveAnimationHierarchyUtils.isBodyPartFolderNameValid(name: string): boolean
	return CurveAnimationHierarchyUtils.getBodyPartToParentMap()[name] ~= nil
		or name == CurveAnimationHierarchyUtils.humanoidRootPartName
end

function CurveAnimationHierarchyUtils.getBodyPartFolderRoot(instance)
	for _, folder in instance:GetChildren() do
		if folder:IsA("Folder") and CurveAnimationHierarchyUtils.isBodyPartFolderNameValid(folder.Name) then
			return folder
		end
	end
	return nil
end

function CurveAnimationHierarchyUtils.areChildrenAcceptable(instance, list): boolean
	if not instance then
		return true
	end

	local function findAndRemoveMatching(child): boolean
		for index, item in list do
			if item.ClassName == child.ClassName and item.Name == child.Name then
				table.remove(list, index)
				return true
			end
		end
		return false
	end

	for _, child in instance:GetChildren() do
		if not findAndRemoveMatching(child) then
			return false
		end
	end

	return true
end

function CurveAnimationHierarchyUtils.calculateAcceptableChildBodyPartFolders(p: string)
	local acceptableChildBodyPartFolders = {}
	for name, bodyPartToParent in CurveAnimationHierarchyUtils.getBodyPartToParentMap() do
		if bodyPartToParent == p then
			table.insert(acceptableChildBodyPartFolders, {
				ClassName = "Folder",
				Name = name,
			})
		end
	end
	return acceptableChildBodyPartFolders
end

function CurveAnimationHierarchyUtils.calculateAcceptableCurveChildrenArray()
	return {
		{
			ClassName = "FloatCurve",
			Name = "X",
		},
		{
			ClassName = "FloatCurve",
			Name = "Y",
		},
		{ ClassName = "FloatCurve", Name = "Z" },
	}
end

function CurveAnimationHierarchyUtils.containsGrandChildren(instance): boolean
	if not instance then
		return false
	end
	return #instance:GetDescendants() > #instance:GetChildren()
end

return CurveAnimationHierarchyUtils