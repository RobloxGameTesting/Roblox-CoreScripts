local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local playerSet = {}

local defaultSoundEvents = ReplicatedStorage:FindFirstChild("DefaultSoundEvents")
if not defaultSoundEvents then
	defaultSoundEvents = Instance.new("Folder")
	defaultSoundEvents.Name = "DefaultSoundEvents"
	defaultSoundEvents.Archivable = false
	defaultSoundEvents.Parent = ReplicatedStorage
end

local function createEvent(name, className) -- 4 equivalent calls inferred from this helper
	local event = defaultSoundEvents:FindFirstChild(name)
	if not event then
		event = Instance.new(className)
		event.Name = name
		event.Parent = defaultSoundEvents
	end

	return event
end

local event = createEvent("DefaultServerSoundEvent", "RemoteEvent") -- inferred equivalent call
local event2 = createEvent("AddCharacterLoadedEvent", "RemoteEvent") -- inferred equivalent call
local event3 = createEvent("RemoveCharacterEvent", "RemoteEvent") -- inferred equivalent call

local function fireDefaultServerSoundEventToClient(player, p, p2, p3)
	if playerSet[player] then
		event:FireClient(player, p, p2, p3)
	end
end

local function addCharacterLoaded(player)
	playerSet[player] = true
end

local function removeCharacter(player)
	playerSet[player] = nil
end
local event4 = createEvent("SoundDispatcher", "BindableEvent") -- inferred equivalent call
event4.Event:Connect(fireDefaultServerSoundEventToClient)

event.OnServerEvent:Connect(function() end)
event2.OnServerEvent:Connect(addCharacterLoaded)
event3.OnServerEvent:Connect(removeCharacter)
Players.PlayerRemoving:Connect(removeCharacter)