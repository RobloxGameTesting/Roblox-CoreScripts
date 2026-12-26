local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local R15plusUtils = require(Package.util.R15plusUtils)
local CurveAnimBoneHierarchyUtils = require(Package.util.CurveAnimBoneHierarchyUtils)

local CurveAnimBonesHaveValidParents = {
	categories = { ValidationEnums.UploadCategory.EMOTE_ANIMATION, ValidationEnums.UploadCategory.ANIMATION },
	requiredData = { ValidationEnums.SharedDataMember.curveAnimations },
	conditionalData = { ValidationEnums.SharedDataMember.curveAnimBoneData },
	expectedFailures = {},
	prereqTests = { ValidationEnums.ValidationModule.CurveAnimDataAvailable },
}
local list = { "Head", "UpperTorso", "LeftFoot", "RightFoot", "LeftHand", "RightHand" }

local v

local function getParentMap()
	if v then
		return v
	end

	local result = {}

	for _, item in list do
		local avatarBoneSchema = R15plusUtils.getAvatarBoneSchema(item)
		local schemaFlatHierarchyList = R15plusUtils.getSchemaFlatHierarchyList(avatarBoneSchema, { item })

		for k, schemaFlatHierarchy in schemaFlatHierarchyList do
			if schemaFlatHierarchy.ClassName ~= "Bone" then
				continue
			end
			local path = schemaFlatHierarchy.path
			local entry = path[#path - 1]
			local schemaFlatHierarchy2 = schemaFlatHierarchyList[entry]
			if schemaFlatHierarchy2 and schemaFlatHierarchy2.ClassName == "Bone" then
				result[k] = entry
			end
		end
	end

	v = result
	return result
end

function CurveAnimBonesHaveValidParents.run(call, p)
	local parentMap = getParentMap()

	for _, curveAnimation in p.curveAnimations do
		local nameSet = {}
		for _, folder in curveAnimation:GetDescendants() do
			if folder:IsA("Folder") and CurveAnimBoneHierarchyUtils.isBoneFolderName(folder.Name) then
				nameSet[folder.Name] = true
			end
		end

		for boneName in nameSet do
			local parentBoneName = parentMap[boneName]
			if parentBoneName ~= nil and not nameSet[parentBoneName] then
				call:fail(ErrorSourceStrings.Keys.CurveAnim_BoneRequiresParent, {
					boneName = boneName,
					parentBoneName = parentBoneName,
				})
			end
		end
	end
end

return CurveAnimBonesHaveValidParents