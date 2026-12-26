local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local AssetCalculator = require(Package.util.AssetCalculator)
local canBeNormalized = require(Package.util.canBeNormalized)
local prettyPrintVector3 = require(Package.util.prettyPrintVector3)

local defineFastInt = game:DefineFastInt("UGCValidatePoseDegFromXYPlane", 20)

local defineFastInt2 = game:DefineFastInt("UGCValidatePoseArmMinDegFromXVectorOnXYPlane", -90)

local defineFastInt3 = game:DefineFastInt("UGCValidatePoseArmMaxDegFromXVectorOnXYPlane", 30)

local defineFastInt4 = game:DefineFastInt("UGCValidatePoseLegMinDegFromXVectorOnXYPlane", -93)

local defineFastInt5 = game:DefineFastInt("UGCValidatePoseLegMaxDegFromXVectorOnXYPlane", -60)

local PoseCorrect = {
	categories = { ValidationEnums.UploadCategory.TORSO_AND_LIMBS },

	requiredData = { ValidationEnums.SharedDataMember.rootInstance },

	expectedFailures = {},
}
local function validateAngleFromXYPlane(call, assetType, vector: Vector3, vector3: Vector3)
	local v = math.deg(math.acos(vector:Dot(vector3)))
	if v > defineFastInt then
		call:fail(ErrorSourceStrings.Keys.Pose_AngleFromXYPlane, {
			assetName = assetType.Name,
			angle = string.format("%d", v),
			limit = string.format("%d", defineFastInt),
		})
	end
end

local function validateAngleFromWorldXVectorOnXYPlane(
	call,
	assetType,
	vector: Vector3,
	vector3: Vector3,
	p: number,
	p2: number
)
	local v = math.deg(math.acos(vector:Dot(vector3)))
	if not (vector.Y > 0) then v = -v end

	if v < p or v > p2 then
		call:fail(ErrorSourceStrings.Keys.Pose_AngleOnXYPlane, {
			assetName = assetType.Name,
			angle = string.format("%d", v),
			xVector = prettyPrintVector3(vector3),
			minAngle = string.format("%d", p),
			maxAngle = string.format("%d", p2),
		})
	end
end

local function getAssetTypeFromUploadEnum(p) -- 1 equivalent call inferred from this helper
	if p.uploadEnum and p.uploadEnum.assetType then
		return p.uploadEnum.assetType
	end
	return nil
end

function PoseCorrect.run(call, p)
	local rootInstance = p.rootInstance
	local assetType = getAssetTypeFromUploadEnum(p) -- inferred equivalent call

	if not assetType then
		return
	end

	if
		assetType ~= Enum.AssetType.LeftArm
		and assetType ~= Enum.AssetType.RightArm
		and assetType ~= Enum.AssetType.LeftLeg
		and assetType ~= Enum.AssetType.RightLeg
	then
		return
	end

	local assetCFrame = AssetCalculator.calculateAssetCFrame(assetType, rootInstance)
	if not assetCFrame then
		call:fail(ErrorSourceStrings.Keys.Pose_CFrameCalculationFailed, {
			assetName = assetType.Name,
		})
		return
	end

	local difference = assetCFrame.YVector.Unit - Vector3.zAxis * assetCFrame.YVector.Unit:Dot(Vector3.zAxis)
	if not canBeNormalized(difference) then
		call:fail(ErrorSourceStrings.Keys.Pose_PointingAlongZVector, { assetName = assetType.Name })
		return
	end
	local vector = -difference.Unit
	validateAngleFromXYPlane(call, assetType, vector, -assetCFrame.YVector.Unit)

	local v
	if assetType == Enum.AssetType.RightArm or assetType == Enum.AssetType.RightLeg then
		v = Vector3.xAxis
	else
		v = -Vector3.xAxis
	end

	local v2, v3

	if assetType == Enum.AssetType.RightArm or assetType == Enum.AssetType.LeftArm then
		v2 = defineFastInt2
		v3 = defineFastInt3
	else
		v2 = defineFastInt4
		v3 = defineFastInt5
	end
	validateAngleFromWorldXVectorOnXYPlane(call, assetType, vector, v, v2, v3)
end

return PoseCorrect