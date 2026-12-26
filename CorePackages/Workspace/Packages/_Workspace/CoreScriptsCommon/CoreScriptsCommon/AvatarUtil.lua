local Players = game:GetService("Players")

local class = {}
class.__index = class

function class.new(player)
	local self = setmetatable({}, class)

	self.player = player

	self.characterChangedEvent = Instance.new("BindableEvent")
	self.eventQueued = false

	self.connections = {}

	self.connections.characterAddedConnection = player.CharacterAdded:Connect(function(character)
		self:onCharacterChanged(character)
	end)

	self.connections.characterAppearanceChangedConnection = player.CharacterAppearanceLoaded:Connect(function(character)
		self:onCharacterChanged(character)
	end)

	if self.player.Character then
		self:onCharacterChanged(self.player.Character)
	end

	return self
end

function class:removeConnection(key)
	if self.connections[key] then
		self.connections[key]:Disconnect()
		self.connections[key] = nil
	end
end

function class:onCharacterChanged(character)
	self:removeConnection("descendantAddedConnection")
	self.connections.descendantAddedConnection = character.DescendantAdded:Connect(function(descendant)
		self:onDescendantAdded(descendant)
	end)

	self:removeConnection("descendantRemovedConnection")
	self.connections.descendantRemovedConnection = character.DescendantRemoving:Connect(function(descendant)
		self:onDescendantRemoving(descendant)
	end)

	for _, descendant in pairs(character:GetDescendants()) do
		self:onDescendantAdded(descendant)
	end

	self:fireCharacterChanged()
end

function class:onDescendantAdded(numberValue)
	if numberValue:IsA("NumberValue") then
		local text = numberValue.Name .. "Connection"
		self:removeConnection(text)
		self.connections[text] = numberValue.Changed:Connect(function()
			self:fireCharacterChanged()
		end)
	end

	self:fireCharacterChanged()
end

function class:onDescendantRemoving(numberValue)
	if numberValue:IsA("NumberValue") then
		self:removeConnection(numberValue.Name .. "Connection")
	end

	self:fireCharacterChanged()
end

function class:fireCharacterChanged()
	if self.eventQueued then
		return
	end

	self.eventQueued = true
	task.delay(0.1, function()
		self.eventQueued = false

		local character = self.player.Character
		if character then
			self.characterChangedEvent:Fire(character)
		end
	end)
end

local AvatarUtil = {}
AvatarUtil.__index = AvatarUtil

function AvatarUtil.new()
	local self = setmetatable({}, AvatarUtil)

	self.playerConnections = {}

	return self
end

function AvatarUtil:connectLocalCharacterChanges(onEvent)
	local localPlayer = Players.LocalPlayer

	while not localPlayer do
		Players.Changed:Wait()
		localPlayer = Players.LocalPlayer
	end

	self:connectPlayerCharacterChanges(localPlayer, onEvent)
end

function AvatarUtil:connectPlayerCharacterChanges(localPlayer, onEvent)
	if not self.playerConnections[localPlayer] then
		self.playerConnections[localPlayer] = class.new(localPlayer)
	end

	self.playerConnections[localPlayer].characterChangedEvent.Event:Connect(onEvent)

	self.playerConnections[localPlayer]:fireCharacterChanged()
end

return AvatarUtil