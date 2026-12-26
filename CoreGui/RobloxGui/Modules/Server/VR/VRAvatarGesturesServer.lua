local CorePackages = game:GetService("CorePackages")
local RobloxGui = game:GetService("CoreGui"):WaitForChild("RobloxGui")
local Players = game:GetService("Players")
local VRService = game:GetService("VRService")
local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local AvatarUtil = require(CorePackages.Workspace.Packages.CoreScriptsCommon).AvatarUtil
local ConnectionUtil = require(CorePackages.Workspace.Packages.CoreScriptsCommon).ConnectionUtil

local defineFastInt = game:DefineFastInt("VRAvatarGesturesAnalyticsThrottleHundrethsPercent", 0)

local defineFastFlag = game:DefineFastFlag("VRAvatarGesturesUseNilForHandChainRootRebuild", false)

local defineFastFlag2 = game:DefineFastFlag("VRAvatarGesturesFixJointLimits", false)

local list = { "UpperArm", "LowerArm", "Hand" }
local list2 = { "Left", "Right" }

local VRAvatarGesturesServer = {}
VRAvatarGesturesServer.__index = VRAvatarGesturesServer

local function isRagdollBallSocket(ballSocketConstraint): boolean -- 1 equivalent call inferred from this helper
	return ballSocketConstraint:IsA("BallSocketConstraint")
		and string.sub(ballSocketConstraint.Name, -10) == "BallSocket"
end

local function forEachArmRagdollBallSocket(instance, p: string, callback)
	for _, item in ipairs(list) do
		local child = instance:FindFirstChild(p .. item)
		if child then
			for _, child2 in ipairs(child:GetChildren()) do
				if isRagdollBallSocket(child2) then -- inferred equivalent call
					callback(child2)
				end
			end
		end
	end
end

local function suppressArmRagdollLimits(character, p: string) -- 1 equivalent call inferred from this helper
	forEachArmRagdollBallSocket(character, p, function(instance)
		if instance:GetAttribute("VRAvatarGesturesPriorLimitsEnabled") == nil then
			instance:SetAttribute("VRAvatarGesturesPriorLimitsEnabled", instance.LimitsEnabled)
			instance:SetAttribute("VRAvatarGesturesPriorTwistLimitsEnabled", instance.TwistLimitsEnabled)
		end
		instance.LimitsEnabled = false
		instance.TwistLimitsEnabled = false
	end)
end

local function restoreArmRagdollLimits(character, item: string) -- 1 equivalent call inferred from this helper
	forEachArmRagdollBallSocket(character, item, function(instance)
		local vrAvatarGesturesPriorLimitsEnabled = instance:GetAttribute("VRAvatarGesturesPriorLimitsEnabled")
		if vrAvatarGesturesPriorLimitsEnabled ~= nil then
			instance.LimitsEnabled = vrAvatarGesturesPriorLimitsEnabled
			instance.TwistLimitsEnabled = instance:GetAttribute("VRAvatarGesturesPriorTwistLimitsEnabled")
			instance:SetAttribute("VRAvatarGesturesPriorLimitsEnabled", nil)
			instance:SetAttribute("VRAvatarGesturesPriorTwistLimitsEnabled", nil)
		end
	end)
end

function VRAvatarGesturesServer.new()
	local self = setmetatable({}, VRAvatarGesturesServer)

	self.connections = ConnectionUtil.new()

	self.VRPlayers = {}

	self.connections:connect(
		"AvatarGestures",
		VRService:GetPropertyChangedSignal("AvatarGestures"),
		function() self:onAvatarGesturesChanged() end
	)
	if VRService.AvatarGestures then self:onAvatarGesturesChanged() end

	return self
end

function cleanCharacter(player)
	if player.Character then
		if defineFastFlag2 then
			for _, item in ipairs(list2) do
				restoreArmRagdollLimits(player.Character, item) -- inferred equivalent call
			end
		end

		local humanoid = player.Character:FindFirstChild("Humanoid")
		if humanoid then
			local childNames = { "TrackedIKLeftHand", "TrackedIKRightHand", "TrackedIKHead" }
			for _, childName in pairs(childNames) do
				local child = humanoid:FindFirstChild(childName)

				if child then
					child:Destroy()
				end
			end
		end

		local childNames = { "TrackedLeftHand", "TrackedRightHand", "TrackedHead" }
		for _, childName in pairs(childNames) do
			local child = player.Character:FindFirstChild(childName)

			if child then
				child:Destroy()
			end
		end
	end
end

function VRAvatarGesturesServer:onPlayerChanged(player, p)
	self.VRPlayers[player] = p or nil

	if p then
		if not self.avatarUtil then
			self.avatarUtil = AvatarUtil.new()
		end

		self.avatarUtil:connectPlayerCharacterChanges(player, function(character)
			self:onCharacterChanged(character)
		end)
	else
		cleanCharacter(player)
	end
end

function VRAvatarGesturesServer:onPlayerAdded(player)
	if next(self.VRPlayers) ~= nil then
		RbxAnalyticsService:ReportInfluxSeries("VRAvatarGestures", {
			placeId = game.PlaceId,
			calledFrom = "ServerPlayerAddedWithVRPlayer",
			playerUserID = player.UserId,
		}, defineFastInt)
	end
end

function VRAvatarGesturesServer:onAvatarGesturesChanged()
	if VRService.AvatarGestures then
		local avatarGesturesVRPlayer = RobloxReplicatedStorage:FindFirstChild("AvatarGesturesVRPlayer")
		if not avatarGesturesVRPlayer then
			avatarGesturesVRPlayer = Instance.new("RemoteEvent")
			avatarGesturesVRPlayer.Name = "AvatarGesturesVRPlayer"
			avatarGesturesVRPlayer.Parent = RobloxReplicatedStorage
		end

		self.connections:connect(
			"VRPlayerOnServerEvent",
			avatarGesturesVRPlayer.OnServerEvent,
			function(player, p) self:onPlayerChanged(player, p) end
		)

		self.connections:connect("PlayerAdded", Players.PlayerAdded, function(p)
			self:onPlayerAdded(p)
		end)

		self.connections:connect(
			"PlayerRemoving",
			Players.PlayerRemoving,
			function(player) self:onPlayerChanged(player, false) end
		)
	else
		for k in pairs(self.VRPlayers) do
			self:onPlayerChanged(k, false)
		end

		self.connections:disconnectAll()
		self.connections:connect("AvatarGestures", VRService:GetPropertyChangedSignal("AvatarGestures"), function()
			self:onAvatarGesturesChanged()
		end)
	end
end

function VRAvatarGesturesServer:findOrCreateColliders(childName, parent)
	local player = Players:GetPlayerFromCharacter(parent)

	local name = "Tracked" .. childName
	local part = parent:FindFirstChild(name)
	if not part then
		part = Instance.new("Part")
		part.Name = name
		part.Transparency = 1
		part.CanCollide = false
		part.Parent = parent
		part:SetNetworkOwner(player)
	end

	local attachment = part:FindFirstChild(name .. "Attachment")
	if not attachment then
		attachment = Instance.new("Attachment")
		attachment.Name = name .. "Attachment"

		attachment.Parent = part
	end

	local alignPosition = part:FindFirstChild(name .. "AlignPosition")
	if not alignPosition then
		alignPosition = Instance.new("AlignPosition")
		alignPosition.Name = name .. "AlignPosition"
		alignPosition.Mode = Enum.PositionAlignmentMode.OneAttachment
		alignPosition.Attachment0 = attachment
		alignPosition.RigidityEnabled = true
		alignPosition.Parent = part
	end

	local alignOrientation = part:FindFirstChild(name .. "AlignOrientation")
	if not alignOrientation then
		alignOrientation = Instance.new("AlignOrientation")
		alignOrientation.Name = name .. "AlignOrientation"
		alignOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
		alignOrientation.Attachment0 = attachment
		alignOrientation.RigidityEnabled = true
		alignOrientation.Parent = part
	end

	local child = parent:FindFirstChild(childName)
	if child then
		part.Size = child.Size
		part.CFrame = child.CFrame
		alignPosition.Position = child.Position
		alignOrientation.CFrame = child.CFrame
	else
		part.Size = Vector3.one
		part.CFrame = parent.WorldPivot
		alignPosition.Position = parent.WorldPivot.Position
		alignOrientation.CFrame = parent.WorldPivot
	end

	local humanoid = parent:FindFirstChild("Humanoid")
	if humanoid then
		local name2 = "TrackedIK" .. childName
		local ikControl = humanoid:FindFirstChild(name2)

		if not ikControl then
			ikControl = Instance.new("IKControl")
			ikControl.Name = name2
		end

		ikControl.SmoothTime = 0.1
		ikControl.Parent = humanoid
		ikControl.Target = part
	end
end

function VRAvatarGesturesServer:createHandCollider(p, character)
	self:findOrCreateColliders(p .. "Hand", character)
	local child = character:FindFirstChild(p .. "Hand")

	local humanoid = character:FindFirstChild("Humanoid")
	if humanoid then
		local humanoidChild = humanoid:FindFirstChild("TrackedIK" .. p .. "Hand")

		if humanoidChild then
			humanoidChild.Type = Enum.IKControlType.Transform

			local characterChild = character:FindFirstChild(p .. "UpperArm")
			if characterChild then
				if defineFastFlag then
					humanoidChild.ChainRoot = nil
				else
					humanoidChild.ChainRoot = child
				end
				coroutine.wrap(function()
					task.wait(0.1)
					humanoidChild.ChainRoot = characterChild
				end)()
			end

			if child then
				humanoidChild.EndEffector = child
			end
			humanoidChild.Priority = 1
		end
	end

	if defineFastFlag2 then
		suppressArmRagdollLimits(character, p) -- inferred equivalent call
	elseif child then
		local ragdollBallSocket = child:FindFirstChild("RagdollBallSocket")
		if ragdollBallSocket then
			ragdollBallSocket.LimitsEnabled = false
		end
	end
end

function VRAvatarGesturesServer:createHeadCollider(character)
	self:findOrCreateColliders("Head", character)
	local head = character:FindFirstChild("Head")

	local humanoid = character:FindFirstChild("Humanoid")
	if humanoid then
		local trackedIKHead = humanoid:FindFirstChild("TrackedIKHead")

		if trackedIKHead then
			trackedIKHead.Type = Enum.IKControlType.Rotation

			local upperTorso = character:FindFirstChild("UpperTorso")
			if upperTorso then
				trackedIKHead.ChainRoot = upperTorso
			end

			if head then
				trackedIKHead.EndEffector = head
			end
		end
	end
end

function VRAvatarGesturesServer:onCharacterChanged(character)
	local player = Players:GetPlayerFromCharacter(character)
	if self.VRPlayers[player] and VRService.AvatarGestures then
		self:createHandCollider("Left", character)
		self:createHandCollider("Right", character)
		self:createHeadCollider(character)
	end
end

VRAvatarGesturesServer._suppressArmRagdollLimits = suppressArmRagdollLimits
VRAvatarGesturesServer._restoreArmRagdollLimits = restoreArmRagdollLimits

return VRAvatarGesturesServer