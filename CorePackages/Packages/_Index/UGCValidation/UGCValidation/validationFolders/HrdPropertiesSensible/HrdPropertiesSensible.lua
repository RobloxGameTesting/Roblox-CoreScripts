local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local ValidationRulesUtil = require(Package.util.ValidationRulesUtil)

local getAllInstancesIsA = require(Package.util.getAllInstancesIsA)
local R15plusUtils = require(Package.util.R15plusUtils)
local Vector3Utils = require(Package.util.Vector3Utils)
local valueToString = require(Package.util.valueToString)
local CFrameUtils = require(Package.util.CFrameUtils)
local HrdPropertiesSensible = {
	categories = { ValidationEnums.UploadCategory.TORSO_AND_LIMBS, ValidationEnums.UploadCategory.DYNAMIC_HEAD },
	requiredData = { ValidationEnums.SharedDataMember.rootInstance },
	fflag = R15plusUtils.checkFlagEnabledForAllowHrd,
}
local v = game:DefineFastInt("UGCValidationHrdJointSizeHundredthsLimit", 150) / 100
local defineFastInt = game:DefineFastInt("UGCValidationHrdJointRangeMinXHundredths", 0)
local defineFastInt2 = game:DefineFastInt("UGCValidationHrdJointRangeMaxXHundredths", 0)
local defineFastInt3 = game:DefineFastInt("UGCValidationHrdJointRangeMinYHundredths", 0)
local defineFastInt4 = game:DefineFastInt("UGCValidationHrdJointRangeMaxYHundredths", 0)
local defineFastInt5 = game:DefineFastInt("UGCValidationHrdJointRangeMinZHundredths", 0)
local defineFastInt6 = game:DefineFastInt("UGCValidationHrdJointRangeMaxZHundredths", 0)
local defineFastInt7 = game:DefineFastInt("UGCValidationHrdOriginOffsetMinYHundredths", -500)
local defineFastInt8 = game:DefineFastInt("UGCValidationHrdOriginOffsetMaxYHundredths", 500)
local vector3 = Vector3.new(defineFastInt / 100, defineFastInt3 / 100, defineFastInt5 / 100)
local vector3_2 = Vector3.new(defineFastInt2 / 100, defineFastInt4 / 100, defineFastInt6 / 100)
local vector3_3 = Vector3.new(0, defineFastInt7 / 100, 0)
local vector3_4 = Vector3.new(0, defineFastInt8 / 100, 0)

local v2 = game:DefineFastInt("UGCValidationDrdJointSizeHundredthsLimit", 150) / 100
local defineFastInt9 = game:DefineFastInt("UGCValidationDrdJointRangeMinXHundredths", 0)
local defineFastInt10 = game:DefineFastInt("UGCValidationDrdJointRangeMaxXHundredths", 0)
local defineFastInt11 = game:DefineFastInt("UGCValidationDrdJointRangeMinYHundredths", 0)
local defineFastInt12 = game:DefineFastInt("UGCValidationDrdJointRangeMaxYHundredths", 0)
local defineFastInt13 = game:DefineFastInt("UGCValidationDrdJointRangeMinZHundredths", 0)
local defineFastInt14 = game:DefineFastInt("UGCValidationDrdJointRangeMaxZHundredths", 0)
local vector3_5 = Vector3.new(defineFastInt9 / 100, defineFastInt11 / 100, defineFastInt13 / 100)
local vector3_6 = Vector3.new(defineFastInt10 / 100, defineFastInt12 / 100, defineFastInt14 / 100)

local function checkVectorRange(
	call,
	jointName: string,
	propertyName: string,
	vector3: Vector3,
	vector3_7: Vector3,
	vector3_8: Vector3
)
	if not Vector3Utils.isInRange(vector3, vector3_7, vector3_8) then
		call:fail(ErrorSourceStrings.Keys.HrdProperties_PropertyOutOfRange, {
			jointName = jointName,
			propertyName = propertyName,
			currentValue = valueToString(vector3),
			valueMin = valueToString(vector3_7),
			valueMax = valueToString(vector3_8),
		})
	end
end

local function checkSize(call, jointName: string, propertyName: string, size: number, p: number)
	if size < 0 or size > p then
		call:fail(ErrorSourceStrings.Keys.HrdProperties_PropertyOutOfRange, {
			jointName = jointName,
			propertyName = propertyName,
			currentValue = valueToString(size),
			valueMin = "0",
			valueMax = valueToString(p),
		})
	end
end

function HrdPropertiesSensible.run(call, p)
	local rootInstance = p.rootInstance
	for _, instance in getAllInstancesIsA(rootInstance, "MeshPart") do
		local humanoidRigDescription = instance:FindFirstChildWhichIsA("HumanoidRigDescription")
		local rigAttachmentToParent = ValidationRulesUtil.rigAttachmentToParentMap[instance.Name]
		if humanoidRigDescription == nil then
			continue
		end

		call:setReportingInstance(humanoidRigDescription)

		local originOffset = humanoidRigDescription.OriginOffset
		if instance.Name == "LowerTorso" then
			if
				not CFrameUtils.fuzzyEq(originOffset.Rotation, CFrame.identity)
				or not Vector3Utils.isInRange(originOffset.Position, vector3_3, vector3_4)
			then
				call:fail(ErrorSourceStrings.Keys.HrdProperties_OriginOutsideBounds, {
					valueMin = valueToString(vector3_3),
					valueMax = valueToString(vector3_4),
				})
			end
		elseif not CFrameUtils.fuzzyEq(originOffset, CFrame.identity) then
			call:fail(ErrorSourceStrings.Keys.HrdProperties_UncontainedJoint, {
				jointName = "originOffset",
				foundMeshName = instance.Name,
			})
		end

		local containedJointLabels = humanoidRigDescription:GetContainedJointLabels(instance.Name)
		for _, hrdJointLabel in R15plusUtils.getHrdJointLabels() do
			local flag = `{hrdJointLabel.Name}RigAttachment` == rigAttachmentToParent
			local joint = humanoidRigDescription:GetJoint(hrdJointLabel)

			if flag and (not joint or joint.Name ~= rigAttachmentToParent or joint.ClassName ~= "Attachment") then
				call:fail(ErrorSourceStrings.Keys.HrdMissingStandardJoint, {
					jointName = hrdJointLabel.Name,
				})
			end

			if joint then
				if not table.find(containedJointLabels, hrdJointLabel) then
					call:fail(ErrorSourceStrings.Keys.HrdProperties_UncontainedJoint, {
						jointName = hrdJointLabel.Name,
						foundMeshName = instance.Name,
					})
				else
					if not flag and (joint.Name ~= hrdJointLabel.Name or joint.ClassName ~= "Bone") then
						call:fail(ErrorSourceStrings.Keys.HrdImproperJointMapping, {
							jointName = hrdJointLabel.Name,
							boneName = hrdJointLabel.Name,
						})
					end

					local jointSize = humanoidRigDescription:GetJointSize(hrdJointLabel)
					local jointRangeMin = humanoidRigDescription:GetJointRangeMin(hrdJointLabel)
					local jointRangeMax = humanoidRigDescription:GetJointRangeMax(hrdJointLabel)

					checkSize(call, hrdJointLabel.Name, "size", jointSize, v)
					checkVectorRange(
						call,
						hrdJointLabel.Name,
						"rangeMin",
						jointRangeMin,
						vector3,
						vector3_2
					)
					checkVectorRange(
						call,
						hrdJointLabel.Name,
						"rangeMax",
						jointRangeMax,
						vector3,
						vector3_2
					)

					if not Vector3Utils.isFirstLessOrEqual(jointRangeMin, jointRangeMax) then
						call:fail(ErrorSourceStrings.Keys.HrdProperties_MinAboveMax, {
							jointName = hrdJointLabel.Name,
						})
					end
				end
			end
		end
		local digitsRigDescription = instance:FindFirstChildWhichIsA("DigitsRigDescription")
		if digitsRigDescription == nil then
			continue
		end

		call:setReportingInstance(digitsRigDescription)

		if
			(instance.Name ~= "LeftHand" or digitsRigDescription.Side ~= Enum.DigitsRigDescriptionSide.Left)
			and (instance.Name ~= "RightHand" or digitsRigDescription.Side ~= Enum.DigitsRigDescriptionSide.Right)
		then
			local expectedSide = "None"
			if instance.Name == "LeftHand" then
				expectedSide = "Left"
			elseif instance.Name == "RightHand" then
				expectedSide = "Right"
			end

			call:fail(ErrorSourceStrings.Keys.HrdCheck_DrdInvalidSide, {
				partName = instance.Name,
				expectedSide = expectedSide,
				foundSide = digitsRigDescription.Side.Name,
			})
		end

		checkSize(call, "Index", "size", digitsRigDescription.IndexSize, v2)
		checkSize(call, "Thumb", "size", digitsRigDescription.ThumbSize, v2)
		checkSize(call, "Middle", "size", digitsRigDescription.MiddleSize, v2)
		checkSize(call, "Pinky", "size", digitsRigDescription.PinkySize, v2)
		checkSize(call, "Ring", "size", digitsRigDescription.RingSize, v2)
		checkVectorRange(call, "Index", "range", digitsRigDescription.IndexRange, vector3_5, vector3_6)
		checkVectorRange(call, "Thumb", "range", digitsRigDescription.ThumbRange, vector3_5, vector3_6)
		checkVectorRange(call, "Pinky", "range", digitsRigDescription.PinkyRange, vector3_5, vector3_6)
		checkVectorRange(call, "Ring", "range", digitsRigDescription.RingRange, vector3_5, vector3_6)
		checkVectorRange(call, "Middle", "range", digitsRigDescription.MiddleRange, vector3_5, vector3_6)
	end
end

return HrdPropertiesSensible