local MessageLabelCreator = {}

local Chat = game:GetService("Chat")
local ClientChatModules = Chat:WaitForChild("ClientChatModules")
local MessageCreatorModules = ClientChatModules:WaitForChild("MessageCreatorModules")
local Util = require(MessageCreatorModules:WaitForChild("Util"))
local parent = script.Parent
require(ClientChatModules:WaitForChild("ChatSettings"))
local ObjectPool = require(parent:WaitForChild("ObjectPool"))
require(parent:WaitForChild("MessageSender"))

local class = {}
class.__index = class

function mergeProps(items, extraData)
	if not items then return end
	for k, item in pairs(items) do
		extraData[k] = item
	end
end

function ReturnToObjectPoolRecursive(baseFrame, objectPool)
	local children = baseFrame:GetChildren()
	for i = 1, #children do
		ReturnToObjectPoolRecursive(children[i], objectPool)
	end
	baseFrame.Parent = nil
	objectPool:ReturnInstance(baseFrame)
end

function GetMessageCreators()
	local messageCreators = {}
	local children = MessageCreatorModules:GetChildren()
	for i = 1, #children do
		if children[i]:IsA("ModuleScript") and children[i].Name ~= "Util" then
			local module = require(children[i])
			messageCreators[module[Util.KEY_MESSAGE_TYPE]] = module[Util.KEY_CREATOR_FUNCTION]
		end
	end

	return messageCreators
end

function class:WrapIntoMessageObject(state, baseFrames)
	local baseFrame = baseFrames[Util.KEY_BASE_FRAME]
	local baseMessage
	if Util.KEY_BASE_MESSAGE then
		baseMessage = baseFrames[Util.KEY_BASE_MESSAGE]
	end
	local updateTextFunction = baseFrames[Util.KEY_UPDATE_TEXT_FUNC]
	local getHeightFunction = baseFrames[Util.KEY_GET_HEIGHT]
	local fadeInFunction = baseFrames[Util.KEY_FADE_IN]
	local fadeOutFunction = baseFrames[Util.KEY_FADE_OUT]
	local updateAnimFunction = baseFrames[Util.KEY_UPDATE_ANIMATION]

	local v = {}

	v.ID = state.ID
	v.BaseFrame = baseFrame
	v.BaseMessage = baseMessage
	v.UpdateTextFunction = updateTextFunction or function() warn("NO MESSAGE RESIZE FUNCTION") end
	v.GetHeightFunction = getHeightFunction
	v.FadeInFunction = fadeInFunction
	v.FadeOutFunction = fadeOutFunction
	v.UpdateAnimFunction = updateAnimFunction
	v.ObjectPool = self.ObjectPool
	v.Destroyed = false

	function v:Destroy()
		ReturnToObjectPoolRecursive(self.BaseFrame, self.ObjectPool)
		self.Destroyed = true
	end

	return v
end

function class:CreateMessageLabel_Chat(state, channel, p)
	state.Channel = channel
	local items
	pcall(function()
		items = Chat:InvokeChatCallback(Enum.ChatCallbackType.OnClientFormattingMessage, state)
	end)
	state.ExtraData = state.ExtraData or {}
	mergeProps(items, state.ExtraData)

	local messageType = state.MessageType
	if self.MessageCreators[messageType] then
		local result = self.MessageCreators[messageType](state, channel, p)
		if result then
			return self:WrapIntoMessageObject(state, result)
		end
	elseif self.DefaultCreatorType then
		local result = self.MessageCreators[self.DefaultCreatorType](state, channel, p)
		if result then
			return self:WrapIntoMessageObject(state, result)
		end
	else
		error("No message creator available for message type: " .. messageType)
	end
end

function class:CreateMessageLabel(state, channel)
	state.Channel = channel
	local items
	pcall(function()
		items = Chat:InvokeChatCallback(Enum.ChatCallbackType.OnClientFormattingMessage, state)
	end)
	state.ExtraData = state.ExtraData or {}
	mergeProps(items, state.ExtraData)

	local messageType = state.MessageType
	if self.MessageCreators[messageType] then
		local result = self.MessageCreators[messageType](state, channel)
		if result then
			return self:WrapIntoMessageObject(state, result)
		end
	elseif self.DefaultCreatorType then
		local result = self.MessageCreators[self.DefaultCreatorType](state, channel)
		if result then
			return self:WrapIntoMessageObject(state, result)
		end
	else
		error("No message creator available for message type: " .. messageType)
	end
end

function MessageLabelCreator.new()
	local self = setmetatable({}, class)

	self.ObjectPool = ObjectPool.new(50)
	self.MessageCreators = GetMessageCreators()
	self.DefaultCreatorType = Util.DEFAULT_MESSAGE_CREATOR

	Util:RegisterObjectPool(self.ObjectPool)

	return self
end

function MessageLabelCreator:GetStringTextBounds(p, p2, p3, p4)
	return Util:GetStringTextBounds(p, p2, p3, p4)
end

return MessageLabelCreator