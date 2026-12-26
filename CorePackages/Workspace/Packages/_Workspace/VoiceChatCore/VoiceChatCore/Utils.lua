local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local Constants = require(script.Parent.Constants)

local EventEmitter = {}

EventEmitter.__index = EventEmitter

function EventEmitter.new()
	return setmetatable({ listeners = {} }, EventEmitter)
end

function EventEmitter:addListener(key: string, callback)
	if not self.listeners[key] then
		self.listeners[key] = {}
	end
	table.insert(self.listeners[key], callback)
end

function EventEmitter:removeListener(key: string, callback)
	local listener = self.listeners[key]
	if not listener then
		return
	end

	local index = table.find(listener, callback)
	if index then
		table.remove(listener, index)
		if #listener == 0 then
			self.listeners[key] = nil
		end
	end
end

function EventEmitter:removeAllListeners()
	table.clear(self.listeners)
end

function EventEmitter:emit(key: string, ...)
	local listener = self.listeners[key]
	if not listener then
		return
	end

	local clone = table.clone(listener)
	for _, fn in clone do
		pcall(function(...)
			fn(...)
			return nil
		end, ...)
	end
end

local function jsonDecode(json)
	local success, result = pcall(function()
		return HttpService:JSONDecode(json)
	end)
	if success and result then
		return result
	end
	return {}
end

local function shorten(p): string
	return "..." .. string.sub(tostring(p), -4)
end

local function avoidEmitting(instance)
	local function prune(descendant) -- 1 equivalent call inferred from this helper
		if descendant:HasTag("RbxDefaultVoiceEmitter") then
			task.defer(function()
				descendant:Destroy()
			end)
		end
	end
	instance.DescendantAdded:Connect(prune)
	for _, descendant in instance:GetDescendants() do
		prune(descendant) -- inferred equivalent call
	end
end

local function destroyDefaultEmitter(instance)
	local localPlayer = Players.LocalPlayer
	if not localPlayer then
		return
	end
	local character = localPlayer.Character
	if not character then
		return
	end

	if instance:IsDescendantOf(character) then
		task.defer(function()
			instance:Destroy()
		end)
	end
end

local function canFindVoiceChatAudioDeviceInputByTag(input): boolean
	return input.EnableDefaultVoice == true
end

local function isVoiceChatAudioDeviceInput(audioDeviceInput): boolean -- 1 equivalent call inferred from this helper
	return audioDeviceInput:HasTag(Constants.VOICE_CHAT_AUDIO_DEVICE_INPUT_TAG)
end

local function findVoiceChatAudioDeviceInput(instance)
	for _, audioDeviceInput in instance:GetChildren() do
		if audioDeviceInput:IsA("AudioDeviceInput") and isVoiceChatAudioDeviceInput(audioDeviceInput) then -- inferred equivalent call
			return audioDeviceInput
		end
	end
	return nil
end

local function bind(dict, key)
	return function(...)
		return dict[key](dict, ...)
	end
end

return {
	jsonDecode = jsonDecode,
	EventEmitter = EventEmitter,
	shorten = shorten,
	avoidEmitting = avoidEmitting,
	destroyDefaultEmitter = destroyDefaultEmitter,
	canFindVoiceChatAudioDeviceInputByTag = canFindVoiceChatAudioDeviceInputByTag,
	isVoiceChatAudioDeviceInput = isVoiceChatAudioDeviceInput,
	findVoiceChatAudioDeviceInput = findVoiceChatAudioDeviceInput,
	bind = bind,
}