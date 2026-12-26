local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local getDiffBetweenOrientations = require(Package.util.getDiffBetweenOrientations)
local valueToString = require(Package.util.valueToString)

local getAllInstancesWithName = require(Package.util.getAllInstancesWithName)
local R15plusUtils = require(Package.util.R15plusUtils)
local JointRotationAttachmentsLimited = {
	categories = { ValidationEnums.UploadCategory.TORSO_AND_LIMBS, ValidationEnums.UploadCategory.DYNAMIC_HEAD },
	requiredData = { ValidationEnums.SharedDataMember.rootInstance },
	fflag = R15plusUtils.checkFlagEnabledForAllowHrd,
}
local defineFastInt = game:DefineFastInt("UGCValidationJointRotationMaximumHundredthPositionOffset", 1)

local defineFastInt2 = game:DefineFastInt("UGCValidationJointRotationMaximumDegreeOrientationOffset", 1)

local byAssetType = {
	[Enum.AssetType.Torso] = {
		RightShoulderRigAttachment = CFrame.fromOrientation(0, 0, 0),
		LeftShoulderRigAttachment = CFrame.fromOrientation(0, math.pi, 0),
	},
	[Enum.AssetType.RightArm] = {
		RightShoulderRigAttachment = CFrame.fromOrientation(0, 0, math.rad(-90)),
	},
	[Enum.AssetType.LeftArm] = {
		LeftShoulderRigAttachment = CFrame.fromOrientation(0, math.pi, math.rad(-90)),
	},
}

function JointRotationAttachmentsLimited.run(call, p)
	local rootInstance = p.rootInstance
	local byName = {
		LeftShoulderRigAttachment = 0,
		RightShoulderRigAttachment = 0,
	}

	for _, reportingInstance in getAllInstancesWithName(rootInstance, R15plusUtils.JointRotationName) do
		local parent = reportingInstance.Parent
		call:setReportingInstance(reportingInstance)

		if reportingInstance.ClassName ~= "Attachment" or not parent:IsA("Attachment") then
			call:fail(ErrorSourceStrings.Keys.JointRotAtt_WrongInstanceClass, {
				instPath = reportingInstance:GetFullName(),
			})
		elseif byName[parent.Name] == nil then
			call:fail(ErrorSourceStrings.Keys.JointRotAtt_UnrecognizedParent, {
				parentPath = parent:GetFullName(),
			})
		elseif byName[parent.Name] == 1 then
			call:fail(ErrorSourceStrings.Keys.JointRotAtt_MultipleAttachments, {
				parentPath = parent:GetFullName(),
			})
		else
			byName[parent.Name] += 1

			if
				byAssetType[p.uploadEnum.assetType] ~= nil
				and byAssetType[p.uploadEnum.assetType][parent.Name] ~= nil
			then
				local cframe = byAssetType[p.uploadEnum.assetType][parent.Name]
				local reportingInstanceCFrame = reportingInstance.CFrame

				if getDiffBetweenOrientations(cframe, reportingInstanceCFrame) > defineFastInt2 then
					local vector3 = Vector3.new(cframe:ToOrientation())
					vector3 = Vector3.new(
						math.deg(vector3.X),
						math.deg(vector3.Y),
						math.deg(vector3.Z)
					)

					call:fail(ErrorSourceStrings.Keys.JointRotAtt_Rotated, {
						instPath = reportingInstance:GetFullName(),
						expectedOrientation = valueToString(vector3),
					})
				end

				local distance = (reportingInstanceCFrame.Position - Vector3.zero).Magnitude
				if distance > defineFastInt / 100 then
					call:fail(ErrorSourceStrings.Keys.JointRotAtt_Moved, {
						instPath = reportingInstance:GetFullName(),
						expectedPosition = valueToString(Vector3.zero),
					})
				end
			end
		end
	end
end

return JointRotationAttachmentsLimited