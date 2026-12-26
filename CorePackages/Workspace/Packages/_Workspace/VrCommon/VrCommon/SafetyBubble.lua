local VrCommon = script:FindFirstAncestor("VrCommon")
local parent = VrCommon.Parent

local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local Players = game:GetService("Players")
local VRService = game:GetService("VRService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local SafetyBubble = {}
SafetyBubble.__index = SafetyBubble

local Create = require(parent.AppCommonLib).Create
local FIntSafetyBubbleRadius = require(script.Parent.FIntSafetyBubbleRadius)
local v = require(script.Parent.FIntSafetyBubbleTransparencyPercent) * 0.01

function SafetyBubble.new()
	local self = setmetatable({}, SafetyBubble)

	self.subjects = {}

	self.mode = UserGameSettings.VRSafetyBubbleMode
	self.enabled = self.mode ~= Enum.VRSafetyBubbleMode.Anyone
	self.updateCadence = 0.2

	self.Toggled = Create("BindableEvent")({ Name = "SafetyBubbleToggled" })

	UserGameSettings:GetPropertyChangedSignal("VRSafetyBubbleMode"):Connect(function()
		self.mode = UserGameSettings.VRSafetyBubbleMode
		local enabled = self.mode ~= Enum.VRSafetyBubbleMode.Anyone
		if self.enabled ~= enabled then
			self.enabled = enabled
			self.Toggled:Fire()
			local text = enabled and "On" or "Off"
			RbxAnalyticsService:ReportCounter("VR-SafetyBubble-" .. text)
		end
	end)

	return self
end

function SafetyBubble:ToggleEnabled()
	UserGameSettings.VRSafetyBubbleMode = self.enabled and Enum.VRSafetyBubbleMode.Anyone
		or Enum.VRSafetyBubbleMode.NoOne
end

function SafetyBubble:HasToolAncestor(instance)
	if instance == nil or instance.Parent == nil then
		return false
	end
	return instance.Parent:IsA("Tool") or self:HasToolAncestor(instance.Parent)
end

function SafetyBubble:IsValidPartToModify(instance): boolean
	if instance:IsA("BasePart") or instance:IsA("Decal") then
		return not self:HasToolAncestor(instance)
	end
	return false
end

function SafetyBubble:CachePartsRecursive(character, subjectIndex)
	if character then
		if self:IsValidPartToModify(character) then
			self.subjects[subjectIndex].cachedParts[character] = true
			self.subjects[subjectIndex].transparencyDirty = true
		end
		for _, child in pairs(character:GetChildren()) do
			self:CachePartsRecursive(child, subjectIndex)
		end
	end
end

function SafetyBubble:TeardownTransparency(key)
	for k, _ in pairs(self.subjects[key].cachedParts) do
		k.LocalTransparencyModifier = 0
	end
	self.subjects[key].cachedParts = {}
	self.subjects[key].transparencyDirty = true
	self.subjects[key].lastTransparency = nil

	if self.subjects[key].descendantAddedConn then
		self.subjects[key].descendantAddedConn:disconnect()
		self.subjects[key].descendantAddedConn = nil
	end
	if self.subjects[key].descendantRemovingConn then
		self.subjects[key].descendantRemovingConn:disconnect()
		self.subjects[key].descendantRemovingConn = nil
	end
	for k, toolDescendantAddedConn in pairs(self.subjects[key].toolDescendantAddedConns) do
		toolDescendantAddedConn:Disconnect()
		self.subjects[key].toolDescendantAddedConns[k] = nil
	end
	for k, toolDescendantRemovingConn in pairs(self.subjects[key].toolDescendantRemovingConns) do
		toolDescendantRemovingConn:Disconnect()
		self.subjects[key].toolDescendantRemovingConns[k] = nil
	end
end

function SafetyBubble:GetSubjectIndex(character)
	local len = #self.subjects
	local i = 1
	while i <= len do
		if self.subjects[i].character == character then
			return i
		end
		i += 1
	end

	return 0
end

function SafetyBubble:SubjectExists(character): boolean
	local subjectIndex = self:GetSubjectIndex(character)
	return subjectIndex > 0
end

function SafetyBubble:SetupTransparency(character)
	local subjectIndex = self:GetSubjectIndex(character)
	if subjectIndex == 0 then
		return
	end

	if self.subjects[subjectIndex].descendantAddedConn then
		self.subjects[subjectIndex].descendantAddedConn:disconnect()
	end
	self.subjects[subjectIndex].descendantAddedConn = character.DescendantAdded:Connect(function(descendant)
		subjectIndex = self:GetSubjectIndex(character)
		if subjectIndex == 0 then
			return
		end

		if self:IsValidPartToModify(descendant) then
			self.subjects[subjectIndex].cachedParts[descendant] = true
			self.subjects[subjectIndex].transparencyDirty = true
		end
	end)
	if self.descendantRemovingConn then
		self.descendantRemovingConn:disconnect()
	end

	self.descendantRemovingConn = character.DescendantRemoving:connect(function(descendant)
		subjectIndex = self:GetSubjectIndex(character)
		if subjectIndex == 0 then
			return
		end

		if self.subjects[subjectIndex] and self.subjects[subjectIndex].cachedParts[descendant] then
			self.subjects[subjectIndex].cachedParts[descendant] = nil

			descendant.LocalTransparencyModifier = 0
		end
	end)

	self:CachePartsRecursive(character, subjectIndex)
end

function SafetyBubble:AddSubject(character)
	local len = #self.subjects
	local i = 1
	while i <= len do
		if self.subjects[i].character == character then
			return
		end
		i += 1
	end

	local subject = {
		transparencyDirty = false,
		lastTransparency = nil,
		descendantAddedConn = nil,
		descendantRemovingConn = nil,

		toolDescendantAddedConns = {},
		toolDescendantRemovingConns = {},
		cachedParts = {},
		character = nil,
	}
	table.insert(self.subjects, subject)

	self.subjects[i].character = character
	self:SetupTransparency(character)
end

function SafetyBubble:update(dt)
	local currentCamera = workspace.CurrentCamera
	if not currentCamera then
		return
	end

	if not self.enabled then
		if self.subjects and #self.subjects > 0 then
			for i = 1, #self.subjects do
				self:TeardownTransparency(i)
			end
			self.subjects = {}
		end

		return
	end

	local clamped = math.max(FIntSafetyBubbleRadius * currentCamera.HeadScale, 0.1)

	local character
	local maxDistance = clamped + 3
	local userCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
	local cframe = currentCamera.CFrame * userCFrame

	self.updateCadence -= dt
	if self.updateCadence <= 0 then
		self.updateCadence = 0.2

		for _, player in pairs(Players:GetPlayers()) do
			if player.Character and player ~= Players.LocalPlayer then
				if
					self.mode == Enum.VRSafetyBubbleMode.OnlyFriends
					and Players.LocalPlayer:IsFriendsWithAsync(player.UserId)
				then
					local subjectIndex = self:GetSubjectIndex(player.Character)
					if subjectIndex > 0 then
						self:TeardownTransparency(subjectIndex)
						table.remove(self.subjects, subjectIndex)
					end
				elseif not self:SubjectExists(player.Character) and player.Character then
					local cframe2, size = player.Character:GetBoundingBox()
					local distance = (cframe2.Position - cframe.Position).Magnitude

					distance -= size.Z

					if distance < maxDistance then
						maxDistance = distance
						character = player.Character
					end
				end
			end
		end

		if character then
			self:AddSubject(character)
		end
	end

	if not self.subjects or #self.subjects == 0 then
		return
	end

	local count = #self.subjects
	while count > 0 do
		local character2 = self.subjects[count].character
		local cframe2, size = character2:GetBoundingBox()
		local distance = (cframe2.Position - cframe.Position).Magnitude

		distance -= size.Z

		if distance > clamped * 2 then
			self:TeardownTransparency(count)
			table.remove(self.subjects, count)
		end

		count -= 1
	end

	local len = #self.subjects
	local i = 1
	while i <= len do
		local lastTransparency = 0

		local character2 = self.subjects[i].character
		local v2

		if character2.PrimaryPart then
			local vector3 = Vector3.new(
				character2:GetPrimaryPartCFrame().p.x,
				cframe.Position.Y,
				character2:GetPrimaryPartCFrame().p.z
			)

			v2 = (vector3 - cframe.Position).Magnitude
		else
			local cframe2, size = character2:GetBoundingBox()
			local distance = (cframe2.Position - cframe.Position).Magnitude

			v2 = distance - size.Z
		end

		if v2 < clamped then
			if len > 3 then
				lastTransparency = 1
			else
				local v3 = clamped * 0.75
				if v2 < v3 then
					lastTransparency = v
				else
					local remaining = 1 - (v2 - v3) / (clamped - v3)
					lastTransparency = remaining * v
				end
			end
		end

		if not self.subjects[i].lastTransparency then
			self.subjects[i].transparencyDirty = true
		end

		lastTransparency = math.clamp(lastTransparency, 0, 1)

		if self.subjects[i].transparencyDirty or self.subjects[i].lastTransparency ~= lastTransparency then
			for k, _ in pairs(self.subjects[i].cachedParts) do
				k.LocalTransparencyModifier = lastTransparency
			end
			self.subjects[i].transparencyDirty = false
			self.subjects[i].lastTransparency = lastTransparency
		end

		local tool = character2:FindFirstChildOfClass("Tool")
		if tool then
			for _, part in pairs(tool:GetChildren()) do
				if part:IsA("BasePart") then
					part.LocalTransparencyModifier = lastTransparency
				end
			end
		end

		i += 1
	end
end

return SafetyBubble