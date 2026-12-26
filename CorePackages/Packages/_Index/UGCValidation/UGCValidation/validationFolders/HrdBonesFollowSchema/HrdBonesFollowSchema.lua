local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getAllInstancesIsA = require(Package.util.getAllInstancesIsA)
local R15plusUtils = require(Package.util.R15plusUtils)

local getEngineFeatureEngineUGCValidateInstanceTreesEquivalent = require(Package.flags.getEngineFeatureEngineUGCValidateInstanceTreesEquivalent)
local shouldValidateR15LegacyDuplicate = require(Package.util.shouldValidateR15LegacyDuplicate)
local HrdBonesFollowSchema = {
	categories = { ValidationEnums.UploadCategory.TORSO_AND_LIMBS, ValidationEnums.UploadCategory.DYNAMIC_HEAD },
	requiredData = {
		ValidationEnums.SharedDataMember.rootInstance,
		ValidationEnums.SharedDataMember.uploadEnum,
		ValidationEnums.SharedDataMember.consumerConfig,
	},
	fflag = R15plusUtils.checkFlagEnabledForAllowHrd,
}
local defineFastFlag = game:DefineFastFlag("UGCValidationRemoveHRDBlocker", false)

local function fillBoneTreeFlatList(instance, flag: boolean, reportingInstances)
	for _, bone in instance:GetChildren() do
		local v = flag
		if bone:IsA("Bone") then
			v = true
		end

		if v then
			table.insert(reportingInstances, bone)
		end

		fillBoneTreeFlatList(bone, v, reportingInstances)
	end
end

local function nameIsMappedInRigDescriptions(reportingInstance, humanoidRigDescription, digitsRigDescription)
	for _, hrdJointLabel in R15plusUtils.getHrdJointLabels() do
		if reportingInstance.Name == hrdJointLabel.Name then
			local joint = humanoidRigDescription:GetJoint(hrdJointLabel)
			return joint and joint.UniqueId == reportingInstance.UniqueId
		end
	end

	if digitsRigDescription then
		for _, drdJointLabel in R15plusUtils.getDrdJointLabels() do
			local text = `{digitsRigDescription.Side.Name}Hand{drdJointLabel.Name}`
			if reportingInstance.Name == text then
				local joint = digitsRigDescription:GetJoint(drdJointLabel)
				return joint and joint.UniqueId == reportingInstance.UniqueId
			end
		end
	end

	return false
end

local function validateBonesForRoot(root, call)
	for _, instance in getAllInstancesIsA(root, "MeshPart") do
		local name = instance.Name

		local humanoidRigDescription = instance:FindFirstChildWhichIsA("HumanoidRigDescription")
		local digitsRigDescription = instance:FindFirstChildWhichIsA("DigitsRigDescription")

		if humanoidRigDescription ~= nil and not defineFastFlag then
			call:fail(ErrorSourceStrings.Keys.HrdCheck_TempR15BonesUploadNotAllowed, nil, humanoidRigDescription)
		end

		if humanoidRigDescription == nil then
			local allInstancesIsA = getAllInstancesIsA(instance, "Bone")
			for _, instance2 in allInstancesIsA do
				call:fail(
					ErrorSourceStrings.Keys.HrdCheck_BoneWithoutHrd,
					{ bonePath = instance2:GetFullName() },
					instance2
				)
			end

			if digitsRigDescription ~= nil then
				call:fail(ErrorSourceStrings.Keys.HrdCheck_DrdWithoutHrd, nil, digitsRigDescription)
			end
		else
			local avatarBoneSchema = R15plusUtils.getAvatarBoneSchema(name)

			local schemaFlatHierarchyList = R15plusUtils.getSchemaFlatHierarchyList(avatarBoneSchema, { name })
			local reportingInstances = {}
			fillBoneTreeFlatList(instance, false, reportingInstances)

			local nameSet = { [name] = true }
			for _, reportingInstance in reportingInstances do
				call:setReportingInstance(reportingInstance)
				local reportingInstanceName = reportingInstance.Name
				local schemaFlatHierarchy = schemaFlatHierarchyList[reportingInstanceName]
				if reportingInstanceName ~= R15plusUtils.JointRotationName then
					if schemaFlatHierarchy == nil or schemaFlatHierarchy.ClassName ~= reportingInstance.ClassName then
						call:fail(ErrorSourceStrings.Keys.HrdCheck_UndefinedInstanceInBoneTree, {
							instName = reportingInstanceName,
							className = reportingInstance.ClassName,
						})
					elseif nameSet[reportingInstanceName] then
						call:fail(ErrorSourceStrings.Keys.HrdCheck_DuplicateInstance, {
							instName = reportingInstanceName,
						})
					else
						nameSet[reportingInstanceName] = true
						if
							schemaFlatHierarchy.ClassName == "Bone"
							and not nameIsMappedInRigDescriptions(
								reportingInstance,
								humanoidRigDescription,
								digitsRigDescription
							)
						then
							call:fail(ErrorSourceStrings.Keys.HrdCheck_BoneNotMappedInHRD, {
								boneName = reportingInstanceName,
							})
						end
					end
				end
			end

			for _, attachment in instance:GetDescendants() do
				call:setReportingInstance(attachment)
				local schemaFlatHierarchy = schemaFlatHierarchyList[attachment.Name]
				if
					not schemaFlatHierarchy
					or not attachment:IsA("Attachment")
					or attachment.Name == R15plusUtils.JointRotationName
				then
					continue
				end

				local path = schemaFlatHierarchy.path
				local v = #path - 1
				if attachment.ClassName == "Attachment" then
					while v > 1 and not nameSet[path[v]] do
						v -= 1
					end
				end

				local expectedParentName = schemaFlatHierarchy.path[v]
				local name2 = attachment.Parent.Name

				if name2 ~= expectedParentName then
					call:fail(ErrorSourceStrings.Keys.HrdCheck_ImproperParent, {
						instName = attachment.Name,
						parentName = name2,
						expectedParentName = expectedParentName,
					})
				end
			end
		end
	end
end

function HrdBonesFollowSchema.run(call, p)
	validateBonesForRoot(p.rootInstance, call)

	if getEngineFeatureEngineUGCValidateInstanceTreesEquivalent() and shouldValidateR15LegacyDuplicate(p) then
		if p.r15LegacyDuplicateRoot == nil then
			call:fail(ErrorSourceStrings.Keys.FolderStructureMismatch)
		else
			call:setReportingRoot(p.r15LegacyDuplicateRoot)
			validateBonesForRoot(p.r15LegacyDuplicateRoot, call)
			call:setReportingRoot(p.rootInstance)
		end
	end
end

return HrdBonesFollowSchema