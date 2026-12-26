local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local getAllInstancesIsA = require(Package.util.getAllInstancesIsA)
local Vector3Utils = require(Package.util.Vector3Utils)
local valueToString = require(Package.util.valueToString)
local CFrameUtils = require(Package.util.CFrameUtils)
local getDiffBetweenOrientations = require(Package.util.getDiffBetweenOrientations)

local TposeAdjustmentSensible = {
	categories = { ValidationEnums.UploadCategory.TORSO_AND_LIMBS, ValidationEnums.UploadCategory.DYNAMIC_HEAD },
	requiredData = {
		ValidationEnums.SharedDataMember.rootInstance,
		ValidationEnums.SharedDataMember.renderMeshesData,
	},
	fflag = require(Package.flags.getEngineFeatureEngineUGCValidateTPoseAdjustment),
}
local UGCValidationService = game:GetService("UGCValidationService")
local defineFastInt = game:DefineFastInt("UGCValidationTposeShoulderDegreeOffsetThreshold", 30)
local defineFastInt2 = game:DefineFastInt("UGCValidationTposeElbowDegreeOffsetThreshold", 30)
local defineFastInt3 = game:DefineFastInt("UGCValidationTposeWristDegreeOffsetThreshold", 30)
local defineFastInt4 = game:DefineFastInt("UGCValidationTposeClavicleDegreeOffsetThreshold", 30)
local defineFastInt5 = game:DefineFastInt("UGCValidationTposeFingerDegreeOffsetThreshold", 30)
local defineFastInt6 = game:DefineFastInt("UGCValidationTposeGeneralDegreeOffsetThreshold", 30)
local v = game:DefineFastInt("UGCValidationTposePositionOffsetPercentThreshold", 40) / 100

local defineFastInts = {
	[Enum.RigLabel.LeftShoulder] = defineFastInt,
	[Enum.RigLabel.RightShoulder] = defineFastInt,
	[Enum.RigLabel.LeftElbow] = defineFastInt2,
	[Enum.RigLabel.RightElbow] = defineFastInt2,
	[Enum.RigLabel.LeftWrist] = defineFastInt3,
	[Enum.RigLabel.RightWrist] = defineFastInt3,
	[Enum.RigLabel.LeftClavicle] = defineFastInt4,
	[Enum.RigLabel.RightClavicle] = defineFastInt4,
}

local function checkJointTposeAdjustment(
	call,
	jointLabel,
	tposeAdjustment: CFrame,
	rootInstance,
	vector3: Vector3,
	degLimit: number
)
	local expectedTposeRotation = UGCValidationService:GetExpectedTposeRotation(jointLabel, rootInstance)

	local diffBetweenOrientations = getDiffBetweenOrientations(tposeAdjustment.Rotation, expectedTposeRotation)
	if diffBetweenOrientations > degLimit then
		call:fail(ErrorSourceStrings.Keys.HrdTposeRotation, {
			jointName = jointLabel.Name,
			degLimit = degLimit,
			expectedOrientation = CFrameUtils.getRotationString(expectedTposeRotation),
		})
	end

	if not Vector3Utils.isInRange(tposeAdjustment.Position, vector3 * -1, vector3) then
		call:fail(ErrorSourceStrings.Keys.HrdTposePosition, {
			jointName = jointLabel.Name,
			offsetLimit = valueToString(vector3),
		})
	end
end

function TposeAdjustmentSensible.run(object, p)
	local rootInstance = p.rootInstance
	for _, reportingInstance in getAllInstancesIsA(rootInstance, "MeshPart") do
		local humanoidRigDescription = reportingInstance:FindFirstChildWhichIsA("HumanoidRigDescription")
		if humanoidRigDescription == nil then
			continue
		end

		object:setReportingInstance(reportingInstance)

		local entry = p.renderMeshesData[reportingInstance.Name]
		local product = entry.originalSize * entry.scale * v
		local containedJointLabels = humanoidRigDescription:GetContainedJointLabels(reportingInstance.Name)
		for _, containedJointLabel in containedJointLabels do
			if humanoidRigDescription:GetJoint(containedJointLabel) then
				checkJointTposeAdjustment(
					object,
					containedJointLabel,
					humanoidRigDescription:GetTposeAdjustment(containedJointLabel),
					rootInstance,
					product,
					defineFastInts[containedJointLabel] or defineFastInt6
				)
			end
		end

		local digitsRigDescription = reportingInstance:FindFirstChildWhichIsA("DigitsRigDescription")
		if digitsRigDescription ~= nil then
			for _, jointLabel in digitsRigDescription:GetJointLabels() do
				if digitsRigDescription:GetJoint(jointLabel) then
					checkJointTposeAdjustment(
						object,
						jointLabel,
						digitsRigDescription:GetTposeAdjustment(jointLabel),
						rootInstance,
						product,
						defineFastInts[jointLabel] or defineFastInt5
					)
				end
			end
		end
	end
end
return TposeAdjustmentSensible