local VRService = game:GetService("VRService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")
local CorePackages = game:GetService("CorePackages")
local RobloxGui = game:GetService("CoreGui"):WaitForChild("RobloxGui")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local CoreScriptsCommon = require(CorePackages.Workspace.Packages.CoreScriptsCommon)
local ConnectionUtil = CoreScriptsCommon.ConnectionUtil
local AvatarUtil = CoreScriptsCommon.AvatarUtil
local FFlagVRAvatarUseExtractedModules = require(RobloxGui.Modules.Flags.FFlagVRAvatarUseExtractedModules)
local VRGesturesMath = require(script.Parent.VRGesturesMath)

local defineFastFlag = game:DefineFastFlag("DebugImmersionModeNonVR", false)

local defineFastFlag2 = game:DefineFastFlag("VRAvatarGesturesFixFirstPersonHeadScale", false)

local defineFastInt = game:DefineFastInt("VRAvatarGesturesAnalyticsThrottleHundrethsPercent", 0)

local function isVRFirstPerson(currentCamera) -- 3 equivalent calls inferred from this helper
	if FFlagVRAvatarUseExtractedModules then
		return VRGesturesMath.isVRFirstPerson(
			currentCamera.CFrame.Position,
			currentCamera.Focus.Position,
			currentCamera.HeadScale,
			defineFastFlag2
		)
	end
	local maxDistance = 5
	if defineFastFlag2 then
		maxDistance = 5 * currentCamera.HeadScale
	end
	return maxDistance >= (currentCamera.CFrame.Position - currentCamera.Focus.Position).Magnitude
end

local class = {}
class.__index = class

function class.new()
	local self = setmetatable({}, class)
	self.partCFrameMap = {}
	self.connections = ConnectionUtil.new()
	self.analyticsSendEnabled = true
	self.connections:connect(
		"AvatarGestures",
		VRService:GetPropertyChangedSignal("AvatarGestures"),
		function() self:onAvatarGesturesChanged() end
	)
	if VRService.AvatarGestures then self:onAvatarGesturesChanged() end
	return self
end

function class:onCharacterChanged(instance)
	local humanoid = instance:FindFirstChild("Humanoid")
	if not humanoid then
		return
	end

	local childNames = { "TrackedIKLeftHand", "TrackedIKRightHand", "TrackedIKHead" }
	for _, childName in pairs(childNames) do
		local child = humanoid:FindFirstChild(childName)

		if child then
			child.SmoothTime = 0
		end
	end

	local currentCamera = workspace.CurrentCamera
	if not currentCamera then
		return
	end

	local function updateSeated(flag)
		local isVehicleSeat = currentCamera.CameraSubject and currentCamera.CameraSubject:IsA("VehicleSeat")
		local vrFirstPerson = isVRFirstPerson(currentCamera) -- inferred equivalent call

		local trackedIKHead = humanoid:FindFirstChild("TrackedIKHead")
		if trackedIKHead then
			if flag and not isVehicleSeat and vrFirstPerson then
				trackedIKHead.Type = Enum.IKControlType.Transform
			else
				trackedIKHead.Type = Enum.IKControlType.Rotation
			end
		end
	end

	updateSeated(humanoid.Sit)
	self.connections:connect("Seated", humanoid.Seated, function(p)
		updateSeated(p)

		if p and isVRFirstPerson(currentCamera) then -- inferred equivalent call
			VRService:RecenterUserHeadCFrame()
		end
	end)
end

function class:onAvatarGesturesChanged()
	if VRService.AvatarGestures then
		if VRService.VREnabled or defineFastFlag then
			local avatarGesturesVRPlayer = RobloxReplicatedStorage:WaitForChild("AvatarGesturesVRPlayer", 5)
			if not avatarGesturesVRPlayer then
				warn("VRService.AvatarGestures failed to connect to server")
				return
			end
			avatarGesturesVRPlayer:FireServer(true)

			self:connectInputCFrames()

			if not self.avatarUtil then
				self.avatarUtil = AvatarUtil.new()
				self.avatarUtil:connectLocalCharacterChanges(function(instance)
					self:onCharacterChanged(instance)
				end)
			elseif Players.LocalPlayer and Players.LocalPlayer.Character then
				self:onCharacterChanged(Players.LocalPlayer.Character)
			end

			if self.analyticsSendEnabled then
				self.analyticsSendEnabled = nil

				RbxAnalyticsService:ReportInfluxSeries("VRAvatarGestures", {
					placeId = game.PlaceId,
					calledFrom = "ClientJoined",
				}, defineFastInt)
			end
		end
	else
		if VRService.VREnabled or defineFastFlag then
			local avatarGesturesVRPlayer = RobloxReplicatedStorage:FindFirstChild("AvatarGesturesVRPlayer")
			if avatarGesturesVRPlayer then
				avatarGesturesVRPlayer:FireServer(false)
			end
		end

		self.connections:disconnectAll()
		self.connections:connect(
			"AvatarGestures",
			VRService:GetPropertyChangedSignal("AvatarGestures"),
			function() self:onAvatarGesturesChanged() end
		)
	end
end

function class:updateCFrames(childName, partCFrame)
	local localPlayer = Players.LocalPlayer
	if not Players.LocalPlayer then
		return
	end

	local character = localPlayer.Character
	if not localPlayer.Character then
		return
	end

	local child = character:FindFirstChild(childName)
	if not child then
		return
	end

	local currentCamera = workspace.CurrentCamera
	if not currentCamera then
		return
	end

	local child2 = child:FindFirstChild(childName .. "Attachment")
	if not child2 then
		return
	end

	local child3 = child:FindFirstChild(childName .. "AlignPosition")
	if not child3 then
		return
	end

	local child4 = child:FindFirstChild(childName .. "AlignOrientation")
	if not child4 then
		return
	end

	if VRService.VREnabled then
		partCFrame = partCFrame.Rotation + partCFrame.Position * currentCamera.HeadScale
		local cframe = currentCamera.CFrame * partCFrame

		local head = character:FindFirstChild("Head")
		if not isVRFirstPerson(currentCamera) and head then -- inferred equivalent call
			local userCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
			userCFrame = userCFrame.Rotation + userCFrame.Position * currentCamera.HeadScale
			local cframe2 = currentCamera.CFrame * userCFrame * CFrame.new(0, 0, 0.5)

			if childName ~= "TrackedHead" then
				local worldCFrame = head.CFrame:ToWorldSpace(cframe2:ToObjectSpace(cframe))
				child3.Position = worldCFrame.Position
				child4.CFrame = worldCFrame * CFrame.Angles(math.rad(90), 0, 0)
			else
				local primaryPartCFrame = character.PrimaryPart.CFrame
				if FFlagVRAvatarUseExtractedModules then
					child3.Position = VRGesturesMath.getThirdPersonHeadTargetPosition(primaryPartCFrame)
				else
					child3.Position = (
						primaryPartCFrame
						* CFrame.new(0, primaryPartCFrame.Position.Y * 0.25, -primaryPartCFrame.Position.Y * 0.125)
					).Position
				end

				child4.CFrame = primaryPartCFrame * partCFrame
			end
		else
			child3.Position = cframe.Position

			if childName ~= "TrackedHead" then
				child4.CFrame = cframe * CFrame.Angles(math.rad(90), 0, 0)
			else
				child4.CFrame = cframe
			end
		end
	else
		local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

		local cframe
		if childName ~= "TrackedHead" then
			cframe = humanoidRootPart.CFrame
				* partCFrame
				* CFrame.Angles(0, 0, math.rad(time() * 30))
				* CFrame.new(1, 0, -0.5)
		else
			cframe = humanoidRootPart.CFrame * partCFrame
		end

		if humanoidRootPart then
			child3.Position = cframe.Position
			child4.CFrame = cframe
		end
	end

	child.CFrame = CFrame.new(child3.Position) * child4.CFrame.Rotation
end

function class:steppedCframes()
	for k, partCFrame in pairs(self.partCFrameMap) do
		self:updateCFrames(k, partCFrame)
	end
end

function class:connectInputCFrames()
	if VRService.VREnabled then
		self.connections:connect("UserCFrameChanged", VRService.UserCFrameChanged, function(userCFrame, p)
			if userCFrame == Enum.UserCFrame.LeftHand then
				self.partCFrameMap.TrackedLeftHand = p
			elseif userCFrame == Enum.UserCFrame.RightHand then
				self.partCFrameMap.TrackedRightHand = p
			elseif userCFrame == Enum.UserCFrame.Head then
				self.partCFrameMap.TrackedHead = p
			end
		end)
	elseif defineFastFlag then
		self.connections:connect("NonVRSimulateInput", RunService.RenderStepped, function(_)
			self.partCFrameMap.TrackedLeftHand = CFrame.new(-0.5, 0, -0.5)
			self.partCFrameMap.TrackedRightHand = CFrame.new(0.5, 0, -0.5)
			self.partCFrameMap.TrackedHead = CFrame.new(0, 1, 0)
		end)
	end

	if VRService.VREnabled or defineFastFlag then
		self.connections:connect("RenderStepped", RunService.RenderStepped, function(_)
			self:steppedCframes()
		end)
	end
end

return class.new()