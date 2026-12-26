local CameraUtility = require(script.Parent.CameraUtility)
local CFrameUtility = require(script.Parent.CFrameUtility)
local CharacterUtility = require(script.Parent.CharacterUtility)
local MannequinUtility = require(script.Parent.MannequinUtility)

local defineFastInt = game:DefineFastInt("CameraPresetHeadshotExtentScaleHundredths", 130)

local CameraPresetsUtility = {}
CameraPresetsUtility.GOLDEN_RATIO = game:DefineFastInt("AvatarGoldenRatio", 618) / 1000
CameraPresetsUtility.UPVECTOR_ORENTATION_TRESHOLD = game:DefineFastInt("UpVectorOrentationThreshold1", -60) / 100
CameraPresetsUtility.AVATAR_ROTATION_DEGREE = game:DefineFastInt("LookAvatarRotationDegree1", 23)

local function getTorsoOrUpperTorso(instance): Instance? -- 2 equivalent calls inferred from this helper
	return instance:FindFirstChild("Torso") or instance:FindFirstChild("UpperTorso")
end

local function getMannequinBodyParts(instance, humanoid)
	local children = {}
	if humanoid.RigType == Enum.HumanoidRigType.R6 then
		for childName, _ in MannequinUtility.CharacterPartNames.R6 do
			if childName ~= "CharacterMesh" and childName ~= "HumanoidRootPart" then
				table.insert(children, (instance:FindFirstChild(childName)))
			end
		end
	elseif humanoid.RigType == Enum.HumanoidRigType.R15 then
		for childName, _ in MannequinUtility.CharacterPartNames.R15 do
			if childName ~= "HumanoidRootPart" then
				table.insert(children, (instance:FindFirstChild(childName)))
			end
		end
	end
	return children
end

function CameraPresetsUtility.GetCharacterTorsoCFrame(instance)
	return getTorsoOrUpperTorso(instance).CFrame -- inferred equivalent call
end

function CameraPresetsUtility.GetFullBodyCameraCFrame(
	instance,
	callback,
	flag: boolean?,
	value: number?,
	cframe: CFrame?
)
	local v = value or 56
	local v2 = cframe or CameraPresetsUtility.GetCharacterTorsoCFrame(instance)
	local lookVector = v2.LookVector
	if type(callback) == "function" then
		callback()
	end

	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	local mannequinBodyParts = getMannequinBodyParts(instance, humanoid)

	local cframe2 = getTorsoOrUpperTorso(instance).CFrame -- inferred equivalent call
	local upVector = cframe2.UpVector

	local rx, ry, rz = instance:FindFirstChild("Head").CFrame:ToEulerAnglesXYZ()

	if flag then
		instance:PivotTo(
			v2 * CFrame.Angles(0, math.rad(CameraPresetsUtility.AVATAR_ROTATION_DEGREE * -1), 0)
		)
	end

	local bodyPartsExtents, vector = CharacterUtility.CalculateBodyPartsExtents(cframe2, mannequinBodyParts)

	local v3 = math.tan(math.rad(v / 2))

	local lerpedBodyPartsExtents = bodyPartsExtents:Lerp(vector, CameraPresetsUtility.GOLDEN_RATIO)
	local lerpedBodyPartsExtents2 = bodyPartsExtents:Lerp(vector, 0.5)
	local vector3 = Vector3.new(lerpedBodyPartsExtents2.X, lerpedBodyPartsExtents.Y, lerpedBodyPartsExtents2.Z)

	local worldPoint = cframe2:PointToWorldSpace(vector3)

	local sum = cframe2 - cframe2.Position + worldPoint

	if not flag then
		local cframe3 = CFrame.fromEulerAnglesXYZ(rx, ry, rz)
		sum = cframe3 - cframe3.Position + worldPoint
	end

	local max = math.max(vector3.X - bodyPartsExtents.X, vector3.Y - bodyPartsExtents.Y)
	local max2 = math.max(vector.X - vector3.X, vector.Y - vector3.Y)

	local ratio = max * CameraUtility.DefaultBodyMarginScale / v3
	local ratio2 = max2 * CameraUtility.DefaultBodyMarginScale / v3

	local v4 = ratio

	local flag2 = upVector.Y < CameraPresetsUtility.UPVECTOR_ORENTATION_TRESHOLD
	local flag3 = upVector.X < CameraPresetsUtility.UPVECTOR_ORENTATION_TRESHOLD

	if flag2 or flag3 then
		v4 = math.max(ratio, ratio2)
	end

	local product = v4 * CameraUtility.DistanceScaleForFullBody

	local product2 = product * lookVector
	return CameraUtility.GetCameraCFrame(sum, product2)
end

CameraPresetsUtility.GetCameraCFrame_ForAvatarR15Action_LookAtGoldenRatioOfTheHumanoid = CameraPresetsUtility.GetFullBodyCameraCFrame

function CameraPresetsUtility.GetHeadshotCameraCFrame(instance, callback, flag: boolean?, value: number?)
	local optFieldOfView = value or 30
	if type(callback) == "function" then
		callback()
	end

	if flag then
		local characterTorsoCFrame = CameraPresetsUtility.GetCharacterTorsoCFrame(instance)
		instance:PivotTo(
			characterTorsoCFrame * CFrame.Angles(0, math.rad(CameraPresetsUtility.AVATAR_ROTATION_DEGREE * -1), 0)
		)
	end

	local head = instance:FindFirstChild("Head")
	if not head then
		error("Character is missing a Head, cannot apply upper body camera preset.")
	end

	local cframe = head.CFrame
	local faceFrontAttachment = head:FindFirstChild("FaceFrontAttachment")
	if faceFrontAttachment then
		cframe = faceFrontAttachment.WorldCFrame
	end

	local targetCFrame = CFrameUtility.CalculateTargetCFrame(cframe)

	local minExtent, maxExtent = CharacterUtility.CalculateHeadExtents(instance, targetCFrame)

	local thumbnailCamera = CameraUtility.CreateThumbnailCamera()
	local v = {
		extentScale = defineFastInt / 100,
		maxExtent = maxExtent,
		minExtent = minExtent,
		optCameraXRot = CameraUtility.XRotForCloseup,
		optFieldOfView = optFieldOfView,
		targetCFrame = targetCFrame,
	}
	CameraUtility.SetupCamera(thumbnailCamera, v)
end

return CameraPresetsUtility