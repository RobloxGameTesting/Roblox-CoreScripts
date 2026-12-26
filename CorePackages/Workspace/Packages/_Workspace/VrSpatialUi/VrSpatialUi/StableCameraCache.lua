local VrSpatialUi = script:FindFirstAncestor("VrSpatialUi")
local parent = VrSpatialUi.Parent
local VRUtil = require(parent.VrCommon).VRUtil

local v = game:DefineFastInt("SpatialUIHeadLookDotNoMovementThreshold", 990) / 1000

local StableCameraCache = {}

StableCameraCache.__index = StableCameraCache

function StableCameraCache:getCurrentStableCameraCFrame()
	return self.lastCameraCFrame
end

function StableCameraCache:updateAndCheckCameraMoved(): boolean
	local userCFrameWorldSpace = VRUtil.GetUserCFrameWorldSpace(Enum.UserCFrame.Head)
	if not self.lastUserHeadCFrame then
		self.lastUserHeadCFrame = userCFrameWorldSpace
		self.lastCameraCFrame = workspace.CurrentCamera.CFrame
		return true
	end
	local isScriptable = workspace.CurrentCamera.CameraType == Enum.CameraType.Scriptable
	local lastUserHeadCFrame = self.lastUserHeadCFrame
	local dot = lastUserHeadCFrame.LookVector:Dot(userCFrameWorldSpace.LookVector)
	local flag = dot < v

	if not isScriptable or flag then
		self.lastUserHeadCFrame = userCFrameWorldSpace
		self.lastCameraCFrame = workspace.CurrentCamera.CFrame
		return true
	end
	return false
end

function StableCameraCache.new()
	local self = {
		lastUserHeadCFrame = nil,
		lastCameraCFrame = nil,
	}
	setmetatable(self, StableCameraCache)
	return self
end

return StableCameraCache