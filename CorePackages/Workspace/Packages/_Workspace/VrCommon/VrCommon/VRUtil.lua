local VrCommon = script:FindFirstAncestor("VrCommon")
local parent = VrCommon.Parent

local MockableProxyServices = require(parent.MockableProxyServices)

local enableVRUpdate3 = game:GetEngineFeature("EnableVRUpdate3")

local VRService = MockableProxyServices.VRService

local VRUtil = {}

function VRUtil.RayPlaneIntersection(data, vector, p)
	vector = vector.unit
	data = data.Unit

	local dot = vector:Dot(data.Direction)
	if dot == 0 then
		return nil
	end

	local vectorDot = vector:Dot(p - data.Origin)
	local ratio = vectorDot / dot
	if ratio < 0 then
		return nil
	end

	return data.Origin + data.Direction * ratio
end

function VRUtil.GetUserCFrameWorldSpace(world)
	local userCFrame = VRService:GetUserCFrame(world)

	if not workspace.CurrentCamera.HeadLocked then
		local vrServiceUserCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
		userCFrame = vrServiceUserCFrame:Inverse() * userCFrame
	end

	return workspace.CurrentCamera.CFrame
		* (CFrame.new(userCFrame.p * workspace.CurrentCamera.HeadScale) * (userCFrame - userCFrame.p))
end

function VRUtil.getCurrentControllerType(): string
	local vrDeviceName = enableVRUpdate3 and VRService.VRDeviceName or nil

	local match = vrDeviceName:match("Oculus")
		or vrDeviceName:match("Meta")
		or vrDeviceName:match("OpenXr")
		or vrDeviceName:match("OpenXR")

	if vrDeviceName:match("Vive") then
		return "Vive"
	elseif vrDeviceName:match("Rift") then
		return "Rift"
	elseif vrDeviceName:match("Index") then
		return "Index"
	elseif match then
		return "Touch"
	end
	return "Rift"
end

return VRUtil