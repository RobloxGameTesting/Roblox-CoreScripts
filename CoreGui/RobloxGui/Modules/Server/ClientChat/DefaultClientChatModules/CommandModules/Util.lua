local parent = script.Parent.Parent
local ChatConstants = require(parent:WaitForChild("ChatConstants"))

local class = {}
local class2 = {}
class2.__index = class2

function class2:SendSystemMessageToSelf(message, object, extraData)
	local v = {
		ID = -1,
		FromSpeaker = nil,
		SpeakerUserId = 0,
		OriginalChannel = object.Name,
		IsFiltered = true,
		MessageLength = string.len(message),
		MessageLengthUtf8 = utf8.len(utf8.nfcnormalize(message)),
		Message = message,
		MessageType = ChatConstants.MessageTypeSystem,
		Time = os.time(),
		ExtraData = extraData,
	}

	object:AddMessageToChannel(v)
end

function class.new()
	local self = setmetatable({}, class2)

	self.COMMAND_MODULES_VERSION = 1

	self.KEY_COMMAND_PROCESSOR_TYPE = "ProcessorType"
	self.KEY_PROCESSOR_FUNCTION = "ProcessorFunction"

	self.IN_PROGRESS_MESSAGE_PROCESSOR = 0
	self.COMPLETED_MESSAGE_PROCESSOR = 1

	return self
end

return class.new()