local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local CurveAnimationHierarchyUtils = require(Package.util.CurveAnimationHierarchyUtils)
local CurveAnimBoneHierarchyUtils = require(Package.util.CurveAnimBoneHierarchyUtils)

local getFFlagUGCValidateRestrictNumFaceControls = require(Package.flags.getFFlagUGCValidateRestrictNumFaceControls)
local getFIntUGCValidateMaxTotalFaceControls = require(Package.flags.getFIntUGCValidateMaxTotalFaceControls)

local CurveAnimBoneHierarchyValid = {
	categories = { ValidationEnums.UploadCategory.EMOTE_ANIMATION, ValidationEnums.UploadCategory.ANIMATION },
	requiredData = { ValidationEnums.SharedDataMember.curveAnimations },
	conditionalData = { ValidationEnums.SharedDataMember.curveAnimBoneData },
	expectedFailures = {},
	prereqTests = { ValidationEnums.ValidationModule.CurveAnimDataAvailable },
}

local function buildAcceptableForFolder(instance, p: string)
	if CurveAnimBoneHierarchyUtils.isBoneFolderName(instance.Name) then
		local result = {}
		local childBoneNames = CurveAnimBoneHierarchyUtils.getChildBoneNames(instance.Name)
		for _, name in childBoneNames do
			table.insert(result, { ClassName = "Folder", Name = name })
		end

		local found = false
		if #childBoneNames == 1 then
			local childBoneName = childBoneNames[1]
			for _, folder in instance:GetChildren() do
				if folder:IsA("Folder") and folder.Name == childBoneName then
					found = true
					break
				end
			end
		end
		if not found then
			for _, acceptableChildBodyPartFolder in CurveAnimationHierarchyUtils.calculateAcceptableChildBodyPartFolders(p) do
				table.insert(result, acceptableChildBodyPartFolder)
			end
		end
		table.insert(result, { ClassName = "Vector3Curve", Name = "Position" })
		table.insert(result, { ClassName = "EulerRotationCurve", Name = "Rotation" })
		return result
	end

	local acceptableChildBodyPartFolders = CurveAnimationHierarchyUtils.calculateAcceptableChildBodyPartFolders(instance.Name)

	for _, name in CurveAnimBoneHierarchyUtils.getRootBoneNamesForBodyPart(instance.Name) do
		table.insert(acceptableChildBodyPartFolders, { ClassName = "Folder", Name = name })
	end

	if instance.Name == CurveAnimationHierarchyUtils.humanoidRootPartName then
		return acceptableChildBodyPartFolders
	end

	table.insert(acceptableChildBodyPartFolders, { ClassName = "Vector3Curve", Name = "Position" })
	table.insert(acceptableChildBodyPartFolders, { ClassName = "EulerRotationCurve", Name = "Rotation" })

	if instance.Name == "Head" then
		table.insert(acceptableChildBodyPartFolders, {
			ClassName = "Folder",
			Name = CurveAnimationHierarchyUtils.FaceControlsName,
		})
	end

	return acceptableChildBodyPartFolders
end

local function getFirstUnacceptableChildDetail(instance, acceptableForFolder): string?
	if not instance then
		return nil
	end
	for _, child in instance:GetChildren() do
		local found = false
		for index, item in acceptableForFolder do
			if item.ClassName == child.ClassName and item.Name == child.Name then
				table.remove(acceptableForFolder, index)
				found = true
				break
			end
		end
		if not found then
			return `unexpected {child.ClassName} '{child.Name}'`
		end
	end
	return nil
end

local function validateFolderStructure(instance, name: string, name2: string): string?
	local acceptableForFolder = buildAcceptableForFolder(instance, name2)
	local firstUnacceptableChildDetail = getFirstUnacceptableChildDetail(instance, acceptableForFolder)
	if firstUnacceptableChildDetail then
		return `{firstUnacceptableChildDetail} under '{name}'`
	end

	local acceptableCurveChildrenArray = CurveAnimationHierarchyUtils.calculateAcceptableCurveChildrenArray()
	local position = instance:FindFirstChild("Position")
	if not CurveAnimationHierarchyUtils.areChildrenAcceptable(position, acceptableCurveChildrenArray) then
		return `unexpected child under '{name}/Position'`
	end

	local acceptableCurveChildrenArray2 = CurveAnimationHierarchyUtils.calculateAcceptableCurveChildrenArray()
	local rotation = instance:FindFirstChild("Rotation")
	if not CurveAnimationHierarchyUtils.areChildrenAcceptable(rotation, acceptableCurveChildrenArray2) then
		return `unexpected child under '{name}/Rotation'`
	end

	local child = instance:FindFirstChild(CurveAnimationHierarchyUtils.FaceControlsName)
	if child then
		local children = child:GetChildren()

		if getFFlagUGCValidateRestrictNumFaceControls() and #children > getFIntUGCValidateMaxTotalFaceControls() then
			return `FaceControls under '{name}' exceeds max count ({#children})`
		end
		for _, floatCurve in children do
			if not floatCurve:IsA("FloatCurve") then
				return `unexpected {floatCurve.ClassName} '{floatCurve.Name}' under '{name}/FaceControls'`
			end
		end
	end

	if CurveAnimationHierarchyUtils.containsGrandChildren(position) then
		return `'{name}/Position' contains unexpected grandchildren`
	end
	if CurveAnimationHierarchyUtils.containsGrandChildren(rotation) then
		return `'{name}/Rotation' contains unexpected grandchildren`
	end
	if CurveAnimationHierarchyUtils.containsGrandChildren(child) then
		return `'{name}/FaceControls' contains unexpected grandchildren`
	end

	return nil
end

local function validateHierarchyTree(bodyPartFolderRoot, name: string, name2: string, call)
	local detail = validateFolderStructure(bodyPartFolderRoot, name, name2)
	if detail then
		call:fail(ErrorSourceStrings.Keys.CurveAnim_InvalidBodyPartHierarchyDetail, {
			folderName = bodyPartFolderRoot.Name,
			detail = detail,
		})
		return
	end

	for _, folder in bodyPartFolderRoot:GetChildren() do
		if folder:IsA("Folder") and folder.Name ~= CurveAnimationHierarchyUtils.FaceControlsName then
			local name3
			if CurveAnimBoneHierarchyUtils.isBoneFolderName(folder.Name) then
				name3 = name2
			else
				name3 = folder.Name
			end
			validateHierarchyTree(folder, `{name}/{folder.Name}`, name3, call)
		end
	end
end

function CurveAnimBoneHierarchyValid.run(object, p)
	for _, curveAnimation in p.curveAnimations do
		local bodyPartFolderRoots = {}
		local bodyPartFolderRoot = CurveAnimationHierarchyUtils.getBodyPartFolderRoot(curveAnimation)
		if bodyPartFolderRoot then
			table.insert(bodyPartFolderRoots, bodyPartFolderRoot)
		end

		for _, bodyPartFolderRoot2 in bodyPartFolderRoots do
			if CurveAnimationHierarchyUtils.isBodyPartFolderNameValid(bodyPartFolderRoot2.Name) then
				validateHierarchyTree(bodyPartFolderRoot2, bodyPartFolderRoot2.Name, bodyPartFolderRoot2.Name, object)
			end
		end
	end
end

return CurveAnimBoneHierarchyValid