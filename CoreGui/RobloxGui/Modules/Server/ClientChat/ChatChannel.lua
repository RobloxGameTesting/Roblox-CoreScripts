local success, result = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserFlagRemoveMessageFromMessageLog")
end)
local v = success and result

local success2, result2 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserIsChatTranslationEnabled2")
end)
local v2 = success2 and result2

local ChatChannel = {}

local Chat = game:GetService("Chat")
local ClientChatModules = Chat:WaitForChild("ClientChatModules")
local parent = script.Parent

local ChatSettings = require(ClientChatModules:WaitForChild("ChatSettings"))

local v3
if v2 then
	v3 = parent:FindFirstChild("ChatTranslationEnabled")
	if v3 == nil then
		local childAddedConnection
		childAddedConnection = parent.ChildAdded:Connect(function(child)
			if child.Name == "ChatTranslationEnabled" then
				v3 = child

				childAddedConnection:Disconnect()
			end
		end)
	end
end

local class = {}
class.__index = class

function class:Destroy()
	self.Destroyed = true
end

function class:SetActive(active)
	if active == self.Active then
		return
	end
	if active == false then
		self.MessageLogDisplay:Clear()
	else
		self.MessageLogDisplay:SetCurrentChannelName(self.Name)
		for i = 1, #self.MessageLog do
			self.MessageLogDisplay:AddMessage(self.MessageLog[i])
		end
	end
	self.Active = active
end

function class:UpdateMessageFiltered(data)
	local i = 1
	local messageLog = self.MessageLog
	local found
	while i <= #messageLog do
		local entry = messageLog[i]

		if entry.ID == data.ID then
			found = entry
			break
		end

		i += 1
	end

	if found then
		found.Message = data.Message
		found.IsFiltered = true
		if v2 and v3 ~= nil and v3.Value then
			found.TranslatedMessage = data.TranslatedMessage
			found.ShowTranslated = true
		end
		if self.Active then
			if v and found.Message == "" then
				table.remove(self.MessageLog, i)
			end

			self.MessageLogDisplay:UpdateMessageFiltered(found)
		end
	else
		self:AddMessageToChannelByTimeStamp(data)
	end
end

function class:AddMessageToChannel(data)
	table.insert(self.MessageLog, data)
	if self.Active then
		self.MessageLogDisplay:AddMessage(data)
	end
	if #self.MessageLog > ChatSettings.MessageHistoryLengthPerChannel then
		self:RemoveLastMessageFromChannel()
	end
end

function class:InternalAddMessageAtTimeStamp(item)
	for i = 1, #self.MessageLog do
		if item.Time < self.MessageLog[i].Time then
			table.insert(self.MessageLog, i, item)
			return
		end
	end
	table.insert(self.MessageLog, item)
end

function class:AddMessagesToChannelByTimeStamp(list, start)
	for i = start, #list do
		self:InternalAddMessageAtTimeStamp(list[i])
	end
	while #self.MessageLog > ChatSettings.MessageHistoryLengthPerChannel do
		table.remove(self.MessageLog, 1)
	end
	if self.Active then
		self.MessageLogDisplay:Clear()
		for i = 1, #self.MessageLog do
			self.MessageLogDisplay:AddMessage(self.MessageLog[i])
		end
	end
end

function class:AddMessageToChannelByTimeStamp(data)
	if #self.MessageLog >= 1 then
		if self.MessageLog[1].Time > data.Time then
			return
		elseif data.Time >= self.MessageLog[#self.MessageLog].Time then
			self:AddMessageToChannel(data)
			return
		end

		for i = 1, #self.MessageLog do
			if data.Time < self.MessageLog[i].Time then
				table.insert(self.MessageLog, i, data)

				if #self.MessageLog > ChatSettings.MessageHistoryLengthPerChannel then
					self:RemoveLastMessageFromChannel()
				end

				if self.Active then
					self.MessageLogDisplay:AddMessageAtIndex(data, i)
				end

				return
			end
		end
	else
		self:AddMessageToChannel(data)
	end
end

function class:RemoveLastMessageFromChannel()
	table.remove(self.MessageLog, 1)

	if self.Active then
		self.MessageLogDisplay:RemoveLastMessage()
	end
end

function class:ClearMessageLog()
	self.MessageLog = {}

	if self.Active then
		self.MessageLogDisplay:Clear()
	end
end

function class:RegisterChannelTab(channelTab)
	self.ChannelTab = channelTab
end

function ChatChannel.new(name, messageLogDisplay)
	local self = setmetatable({}, class)
	self.Destroyed = false
	self.Active = false

	self.MessageLog = {}
	self.MessageLogDisplay = messageLogDisplay
	self.ChannelTab = nil
	self.Name = name

	return self
end

return ChatChannel