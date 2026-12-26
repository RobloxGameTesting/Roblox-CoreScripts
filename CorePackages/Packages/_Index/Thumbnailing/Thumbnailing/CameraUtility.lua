local CameraUtility = {}

local CFrameUtility = require(script.Parent.CFrameUtility)
local VectorUtility = require(script.Parent.VectorUtility)
local CharacterUtility = require(script.Parent.CharacterUtility)

CameraUtility.DefaultHeadMarginScale = 1.1

CameraUtility.DefaultBodyMarginScale = 1.1

CameraUtility.DefaultBodyPartMarginScale = 1.2

CameraUtility.XRotForFullBody = 15
CameraUtility.XRotForCloseup = 0
CameraUtility.DistanceScaleForFullBody = 1

local cframe = CFrame.fromEulerAnglesYXZ(math.rad(-20), math.rad(20), 0)
local cframe2 = CFrame.fromEulerAnglesYXZ(math.rad(-20), math.rad(-20), 0)

local cframe3 = CFrame.Angles(math.rad(25), math.rad(25), 0)

local cframe4 = CFrame.Angles(0, math.rad(90), 0)

local cframe5 = CFrame.Angles(0, math.rad(-90), 0)

function CameraUtility.GetCameraCFrame(
	adjustTargetCFrameWithExtents: CFrame,
	vector3FromXYRotPlusDistance: Vector3
): CFrame
	return CFrame.lookAt(
		adjustTargetCFrameWithExtents * vector3FromXYRotPlusDistance,
		adjustTargetCFrameWithExtents.Position
	)
end

function CameraUtility.CreateThumbnailCamera()
	local thumbnailCamera = Instance.new("Camera")
	thumbnailCamera.Name = "ThumbnailCamera"
	thumbnailCamera.CameraType = Enum.CameraType.Scriptable
	thumbnailCamera.Parent = workspace:GetChildren()[1]
	return thumbnailCamera
end

function CameraUtility.CalculateBaseDistanceToCamera(
	p: number,
	minExtent: Vector3,
	maxExtent: Vector3,
	extentScale: number
): number
	local max = math.max((maxExtent.X - minExtent.X) / 2, (maxExtent.Y - minExtent.Y) / 2)
	local v = math.tan(p / 2)
	return max * extentScale / v
end

function CameraUtility.SetupCamera(state, data)
	if data.optFieldOfView then
		state.FieldOfView = data.optFieldOfView
	end

	local optFieldOfViewForDistanceScale = data.optFieldOfViewForDistanceScale or state.FieldOfView
	local baseDistanceToCamera = CameraUtility.CalculateBaseDistanceToCamera(
		math.rad(optFieldOfViewForDistanceScale),
		data.minExtent,
		data.maxExtent,
		data.extentScale
	)

	if data.optCameraDistanceScale then
		baseDistanceToCamera *= data.optCameraDistanceScale
	end

	local adjustTargetCFrameWithExtents = CFrameUtility.AdjustTargetCFrameWithExtents(
		data.targetCFrame,
		data.minExtent,
		data.maxExtent
	)

	local optCameraXRot = data.optCameraXRot or 0
	local optCameraYRot = data.optCameraYRot or 0

	local vector3FromXYRotPlusDistance = VectorUtility.Vector3FromXYRotPlusDistance(
		optCameraXRot,
		optCameraYRot,
		baseDistanceToCamera
	)
	state.CFrame = CameraUtility.GetCameraCFrame(adjustTargetCFrameWithExtents, vector3FromXYRotPlusDistance)
end

function CameraUtility.SetupBodyPartCamera(instance, flag: boolean, childNames, state)
	local children = {}
	if #childNames > 0 then
		for _, childName in pairs(childNames) do
			local child = instance:FindFirstChild(childName, true)
			if child then
				table.insert(children, child)
			end
		end
	end
	local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
	local cframe6 = humanoidRootPart.CFrame
	local cframe7 = if flag then cframe2 else cframe
	cframe6 = cframe7 * cframe6

	local minExtent, maxExtent = CharacterUtility.CalculateBodyPartsExtents(cframe6, children)

	local data = {
		optFieldOfView = 30,
		targetCFrame = cframe6,
		minExtent = minExtent,
		maxExtent = maxExtent,
		extentScale = CameraUtility.DefaultBodyPartMarginScale,
	}
	CameraUtility.SetupCamera(state, data)
end

function CameraUtility.SetupHeadCamera(instance, state)
	local head = instance:FindFirstChild("Head")

	local targetCFrame = CFrameUtility.CalculateTargetCFrame(head.CFrame)

	local cframe = CFrame.fromEulerAnglesYXZ(math.rad(15), math.rad(30), 0)
	targetCFrame = cframe * targetCFrame

	local minExtent, maxExtent = CharacterUtility.CalculateHeadExtents(instance, targetCFrame)

	local data = {
		optFieldOfView = 30,
		targetCFrame = targetCFrame,
		minExtent = minExtent,
		maxExtent = maxExtent,
		extentScale = 1.1,
	}
	CameraUtility.SetupCamera(state, data)
end

local function isLeftShoe(child): boolean -- 1 equivalent call inferred from this helper
	local meshPart = child:FindFirstChildWhichIsA("MeshPart")
	if not meshPart then
		return false
	end
	assert(meshPart, "Assert handle is not nil to silence type checker")
	return meshPart:FindFirstChild("LeftFootAttachment") ~= nil
end

local function isRightShoe(child): boolean -- 1 equivalent call inferred from this helper
	local meshPart = child:FindFirstChildWhichIsA("MeshPart")
	if not meshPart then
		return false
	end
	assert(meshPart, "Assert handle is not nil to silence type checker")
	return meshPart:FindFirstChild("RightFootAttachment") ~= nil
end

local function getAccessoryAngle(child): CFrame -- 1 equivalent call inferred from this helper
	if isLeftShoe(child) then -- inferred equivalent call
		return cframe4
	elseif isRightShoe(child) then -- inferred equivalent call
		return cframe5
	end
	return cframe3
end

function CameraUtility.SetupAccessoryCamera(instance, state)
	local children = instance:GetChildren()
	assert(#children == 1, "Assert SetupMeshPartAccessoryCamera accessoryModel only has accessory as a child.")
	local child = children[1]
	local handle = child:FindFirstChild("Handle")
	assert(handle, "Assert Accessory has handle for camera setup.")
	handle.CFrame = CFrame.new()
	local cframe = handle.CFrame * getAccessoryAngle(child) -- inferred equivalent call

	local minExtent, maxExtent = CharacterUtility.CalculateModelExtents(instance, cframe)

	local data = {
		optFieldOfView = 20,
		targetCFrame = cframe,
		minExtent = minExtent,
		maxExtent = maxExtent,
		extentScale = 1.1,
	}
	CameraUtility.SetupCamera(state, data)
end

return CameraUtility