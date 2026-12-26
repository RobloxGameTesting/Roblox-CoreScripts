local CorePackages = game:GetService("CorePackages")
local VRService = game:GetService("VRService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local Players = game:GetService("Players")
local AvatarUtil = require(CorePackages.Workspace.Packages.CoreScriptsCommon).AvatarUtil
local FFlagVRAvatarUseExtractedModules = require(script.Parent.Parent.Flags.FFlagVRAvatarUseExtractedModules)
local VRHeadScale = require(script.Parent.VRHeadScale)

local class = {}
class.__index = class

function class.new()
	local self = setmetatable({}, class)

	self.avatarUtil = AvatarUtil.new()
	VRService:GetPropertyChangedSignal("AutomaticScaling"):Connect(function()
		self:onScalingChanged()
	end)
	UserGameSettings:GetPropertyChangedSignal("PlayerHeight"):Connect(function()
		self:onPlayerHeightChanged()
	end)
	VRService.UserCFrameChanged:Connect(function(userCFrame, _)
		if userCFrame == Enum.UserCFrame.Floor then
			self:onPlayerHeightChanged()
		end
	end)

	self:onScalingChanged()
	return self
end

function class:setHeadScale(headScale)
	if VRService.AutomaticScaling ~= Enum.VRScaling.World then
		return
	end

	local subjectHeight = self:GetSubjectHeight(headScale)
	if not subjectHeight or subjectHeight <= 0 then return end

	local v = -VRService:GetUserCFrame(Enum.UserCFrame.Floor).Position.Y

	local headScale2
	if FFlagVRAvatarUseExtractedModules then
		headScale2 = VRHeadScale.computeHeadScale(subjectHeight, v, UserGameSettings.PlayerHeight)
	elseif v < 0.8 * UserGameSettings.PlayerHeight then
		headScale2 = subjectHeight / UserGameSettings.PlayerHeight
	else
		headScale2 = subjectHeight / v
	end

	local currentCamera = workspace.CurrentCamera
	if not currentCamera then return end

	currentCamera.HeadScale = headScale2
end

function class:GetSubjectHeight(instance)
	if FFlagVRAvatarUseExtractedModules then
		return VRHeadScale.getSubjectHeight(instance)
	end

	local humanoid = instance:FindFirstChild("Humanoid")
	if humanoid and humanoid:GetState() == Enum.HumanoidStateType.Dead then return end

	local rootPart = humanoid and humanoid.RootPart or instance:FindFirstChild("HumanoidRootPart")
	if rootPart and humanoid then
		local hipHeight = humanoid.HipHeight

		if humanoid.RigType == Enum.HumanoidRigType.R6 then
			hipHeight = 2
		end

		if humanoid.AutomaticScalingEnabled then
			local y = rootPart.Size.Y / 2 + 0.5
			return rootPart.Size.Y / 2 + hipHeight + y + humanoid.CameraOffset.Y
		end
		return rootPart.Size.Y / 2 + hipHeight + 2 + humanoid.CameraOffset.Y
	end

	return nil
end

function class:onPlayerHeightChanged()
	if Players.LocalPlayer and Players.LocalPlayer.Character then
		self:setHeadScale(Players.LocalPlayer.Character)
	end
end

function class:onScalingChanged()
	if VRService.AutomaticScaling == Enum.VRScaling.World then
		if not self.characterChangedConnection then
			self.characterChangedConnection = self.avatarUtil:connectLocalCharacterChanges(function(headScale)
				self:setHeadScale(headScale)
			end)
		end
	elseif self.characterChangedConnection then
		self.characterChangedConnection:Disconnect()
		self.characterChangedConnection = nil
	end
end

return class.new()