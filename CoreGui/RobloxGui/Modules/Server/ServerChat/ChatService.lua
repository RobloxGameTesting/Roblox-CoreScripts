local list = { 0.05, 0.1, 0.2 }

local class = {}

local RunService = game:GetService("RunService")
local Chat = game:GetService("Chat")
local ClientChatModules = Chat:WaitForChild("ClientChatModules")

local parent = script.Parent
local clientChatModules = Chat:WaitForChild("ClientChatModules")
local ChatSettings = require(clientChatModules:WaitForChild("ChatSettings"))

local errorMessageTextColor = ChatSettings.ErrorMessageTextColor or Color3.fromRGB(245, 50, 50)
local v = { ChatColor = errorMessageTextColor }

local ChatConstants = require(clientChatModules:WaitForChild("ChatConstants"))

local ChatChannel = require(parent:WaitForChild("ChatChannel"))
local Speaker = require(parent:WaitForChild("Speaker"))
local Util = require(parent:WaitForChild("Util"))

local v2

pcall(function() v2 = require(game:GetService("Chat").ClientChatModules.ChatLocalization) end)
v2 = v2 or {}

if not v2.FormatMessageToSend or not v2.LocalizeFormattedMessage then
	function v2:FormatMessageToSend(_, p)
		return p
	end
end

local function allSpaces(text): boolean -- 3 equivalent calls inferred from this helper
	local text2 = string.gsub(text, " ", "")
	return string.len(text2) == 0
end

local class2 = {}
class2.__index = class2

function class2:AddChannel(text, autoJoin)
	if self.ChatChannels[text:lower()] then
		error(string.format("Channel %q alrady exists.", text))
	end

	local function DefaultChannelCommands(text2, text3): boolean
		if text3:lower() == "/leave" then
			local channel = self:GetChannel(text)
			local speaker = self:GetSpeaker(text2)
			if channel and speaker then
				if channel.Leavable then
					speaker:LeaveChannel(text)
					local formattedMessage = v2:FormatMessageToSend(
						"GameChat_ChatService_YouHaveLeftChannel",
						string.format("You have left channel '%s'", text),
						"RBX_NAME",
						text
					)
					speaker:SendSystemMessage(formattedMessage, "System")
				else
					speaker:SendSystemMessage(
						v2:FormatMessageToSend(
							"GameChat_ChatService_CannotLeaveChannel",
							"You cannot leave this channel."
						),
						text
					)
				end
			end

			return true
		end
		return false
	end

	local chatChannel = ChatChannel.new(self, text)
	self.ChatChannels[text:lower()] = chatChannel

	chatChannel:RegisterProcessCommandsFunction("default_commands", DefaultChannelCommands, ChatConstants.HighPriority)

	local success, result = pcall(function() self.eChannelAdded:Fire(text) end)
	if not success and result then
		print("Error addding channel: " .. result)
	end

	if autoJoin ~= nil then
		chatChannel.AutoJoin = autoJoin
		if autoJoin then
			for _, speaker in pairs(self.Speakers) do
				speaker:JoinChannel(text)
			end
		end
	end

	return chatChannel
end

function class2:RemoveChannel(text)
	if self.ChatChannels[text:lower()] then
		local name = self.ChatChannels[text:lower()].Name

		self.ChatChannels[text:lower()]:InternalDestroy()
		self.ChatChannels[text:lower()] = nil

		local success, result = pcall(function() self.eChannelRemoved:Fire(name) end)
		if not success and result then
			print("Error removing channel: " .. result)
		end
	else
		warn(string.format("Channel %q does not exist.", text))
	end
end

function class2:GetChannel(text)
	return self.ChatChannels[text:lower()]
end

function class2:AddSpeaker(text)
	if self.Speakers[text:lower()] then
		error('Speaker "' .. text .. '" already exists!')
	end

	local speaker = Speaker.new(self, text)
	self.Speakers[text:lower()] = speaker

	local success, result = pcall(function() self.eSpeakerAdded:Fire(text) end)
	if not success and result then
		print("Error adding speaker: " .. result)
	end

	return speaker
end

function class2:InternalUnmuteSpeaker(name)
	for _, chatChannel in pairs(self.ChatChannels) do
		if chatChannel:IsSpeakerMuted(name) then
			chatChannel:UnmuteSpeaker(name)
		end
	end
end

function class2:RemoveSpeaker(text)
	if self.Speakers[text:lower()] then
		local name = self.Speakers[text:lower()].Name

		self:InternalUnmuteSpeaker(name)

		self.Speakers[text:lower()]:InternalDestroy()
		self.Speakers[text:lower()] = nil

		local success, result = pcall(function() self.eSpeakerRemoved:Fire(name) end)
		if not success and result then
			print("Error removing speaker: " .. result)
		end
	else
		warn('Speaker "' .. text .. '" does not exist!')
	end
end

function class2:GetSpeaker(text)
	return self.Speakers[text:lower()]
end

function class2:GetSpeakerByUserOrDisplayName(text)
	local speaker = self.Speakers[text:lower()]

	if speaker then
		return speaker
	end

	for _, speaker2 in pairs(self.Speakers) do
		local player = speaker2:GetPlayer()

		if player and player.DisplayName:lower() == text:lower() then
			return speaker2
		end
	end
end

function class2:GetChannelList()
	local names = {}
	for _, chatChannel in pairs(self.ChatChannels) do
		if not chatChannel.Private then
			table.insert(names, chatChannel.Name)
		end
	end
	return names
end

function class2:GetAutoJoinChannelList()
	local chatChannels = {}
	for _, chatChannel in pairs(self.ChatChannels) do
		if chatChannel.AutoJoin then
			table.insert(chatChannels, chatChannel)
		end
	end
	return chatChannels
end

function class2:GetSpeakerList()
	local names = {}
	for _, speaker in pairs(self.Speakers) do
		table.insert(names, speaker.Name)
	end
	return names
end

function class2:SendGlobalSystemMessage(message)
	for _, speaker in pairs(self.Speakers) do
		speaker:SendSystemMessage(message, nil)
	end
end

function class2:RegisterFilterMessageFunction(p, p2, p3)
	if self.FilterMessageFunctions:HasFunction(p) then
		error(string.format("FilterMessageFunction '%s' already exists", p))
	end
	self.FilterMessageFunctions:AddFunction(p, p2, p3)
end

function class2:FilterMessageFunctionExists(path)
	return self.FilterMessageFunctions:HasFunction(path)
end

function class2:UnregisterFilterMessageFunction(p)
	if not self.FilterMessageFunctions:HasFunction(p) then
		error(string.format("FilterMessageFunction '%s' does not exists", p))
	end
	self.FilterMessageFunctions:RemoveFunction(p)
end

function class2:RegisterProcessCommandsFunction(p, p2, highPriority)
	if self.ProcessCommandsFunctions:HasFunction(p) then
		error(string.format("ProcessCommandsFunction '%s' already exists", p))
	end
	self.ProcessCommandsFunctions:AddFunction(p, p2, highPriority)
end

function class2:ProcessCommandsFunctionExists(path)
	return self.ProcessCommandsFunctions:HasFunction(path)
end

function class2:UnregisterProcessCommandsFunction(p)
	if not self.ProcessCommandsFunctions:HasFunction(p) then
		error(string.format("ProcessCommandsFunction '%s' does not exist", p))
	end
	self.ProcessCommandsFunctions:RemoveFunction(p)
end

local lastTime = 0
local lastTime2 = 0
local count = 0
function class2:InternalNotifyFilterIssue()
	if tick() - lastTime2 > 60 then
		count = 0
	end
	count += 1
	lastTime2 = tick()
	if count >= 3 and tick() - lastTime > 60 then
		lastTime = tick()
		local system = self:GetChannel("System")
		if system then
			system:SendSystemMessage(
				v2:FormatMessageToSend(
					"GameChat_ChatService_ChatFilterIssues",
					"The chat filter is currently experiencing issues and messages may be slow to appear."
				),
				v
			)
		end
	end
end

local set = {}

function class2:InternalApplyRobloxFilter(text, text2, text3)
	if RunService:IsServer() and not RunService:IsStudio() then
		local speaker = self:GetSpeaker(text)
		local speaker2 = text3 and self:GetSpeaker(text3)

		if speaker == nil then
			return nil
		end

		local player = speaker:GetPlayer()
		local speakerPlayer = speaker2 and speaker2:GetPlayer()

		if player == nil then
			return text2
		elseif allSpaces(text2) then -- inferred equivalent call
			return text2
		end

		local startTime = tick()
		local count = 0
		while true do
			local success, result = pcall(function()
				if speakerPlayer then
					return Chat:FilterStringAsync(text2, player, speakerPlayer)
				end
				return Chat:FilterStringForBroadcast(text2, player)
			end)

			if success then
				return result
			end
			warn("Error filtering message:", result)

			count += 1
			if count > 3 or tick() - startTime > 60 then
				self:InternalNotifyFilterIssue()
				return nil
			end
			local item = list[math.min(#list, count)]

			local sum = item + (math.random() * 2 - 1) * item
			wait(sum)
		end
	end

	if not set[text2] then
		set[text2] = true
		wait()
	end
	return text2
end

function class2:InternalApplyRobloxFilterAndTranslate(text, p, text2, p2)
	if RunService:IsServer() and not RunService:IsStudio() then
		local speaker = self:GetSpeaker(text)
		if speaker == nil then
			return false, nil, nil
		end

		local player = speaker:GetPlayer()
		if player == nil then
			return true, false, text2
		elseif allSpaces(text2) then -- inferred equivalent call
			return true, false, text2
		end

		local success, result = pcall(function()
			local TextService = game:GetService("TextService")
			local filtered = TextService:FilterAndTranslateStringAsync(text2, player.UserId, p, p2)
			return filtered
		end)
		if success then
			return true, true, result
		end
		warn("Error filtering and translating message", text2, result)
		self:InternalNotifyFilterIssue()
		return false, nil, nil
	end

	wait()
	return true, false, text2
end

function class2:InternalApplyRobloxFilterNewAPI(text, text2, p)
	if RunService:IsServer() and not RunService:IsStudio() then
		local speaker = self:GetSpeaker(text)
		if speaker == nil then
			return false, nil, nil
		end

		local player = speaker:GetPlayer()
		if player == nil then
			return true, false, text2
		elseif allSpaces(text2) then -- inferred equivalent call
			return true, false, text2
		end

		local success, result = pcall(function()
			local TextService = game:GetService("TextService")
			local filteredString = TextService:FilterStringAsync(text2, player.UserId, p)
			return filteredString
		end)
		if success then
			return true, true, result
		end
		warn("Error filtering message:", text2, result)
		self:InternalNotifyFilterIssue()
		return false, nil, nil
	end

	wait()
	return true, false, text2
end

function class2:InternalDoMessageFilter(p, p2, p3)
	local iterator = self.FilterMessageFunctions:GetIterator()

	for k, fn, _ in iterator do
		local success, result = pcall(function()
			fn(p, p2, p3)
		end)

		if not success then
			warn(string.format("DoMessageFilter Function '%s' failed for reason: %s", k, result))
		end
	end
end

function class2:InternalDoProcessCommands(p, p2, p3): boolean
	local iterator = self.ProcessCommandsFunctions:GetIterator()

	for k, fn, _ in iterator do
		local success, result = pcall(function()
			local result = fn(p, p2, p3)
			if type(result) ~= "boolean" then
				error("Process command functions must return a bool")
			end
			return result
		end)

		if not success then
			warn(string.format("DoProcessCommands Function '%s' failed for reason: %s", k, result))
		elseif result then
			return true
		end
	end

	return false
end

function class2:InternalGetUniqueMessageId()
	local messageIdCounter = self.MessageIdCounter
	self.MessageIdCounter = messageIdCounter + 1
	return messageIdCounter
end

function class2:InternalAddSpeakerWithPlayerObject(text, p, flag)
	if self.Speakers[text:lower()] then
		error('Speaker "' .. text .. '" already exists!')
	end

	local speaker = Speaker.new(self, text)
	speaker:InternalAssignPlayerObject(p)
	self.Speakers[text:lower()] = speaker

	if flag then
		local success, result = pcall(function() self.eSpeakerAdded:Fire(text) end)
		if not success and result then
			print("Error adding speaker: " .. result)
		end
	end

	return speaker
end

function class2:InternalFireSpeakerAdded(player)
	local success, result = pcall(function() self.eSpeakerAdded:Fire(player) end)
	if not success and result then
		print("Error firing speaker added: " .. result)
	end
end

function class.new()
	local self = setmetatable({}, class2)

	self.MessageIdCounter = 0

	self.ChatChannels = {}
	self.Speakers = {}

	self.FilterMessageFunctions = Util:NewSortedFunctionContainer()
	self.ProcessCommandsFunctions = Util:NewSortedFunctionContainer()

	self.eChannelAdded = Instance.new("BindableEvent")
	self.eChannelRemoved = Instance.new("BindableEvent")
	self.eSpeakerAdded = Instance.new("BindableEvent")
	self.eSpeakerRemoved = Instance.new("BindableEvent")

	self.ChannelAdded = self.eChannelAdded.Event
	self.ChannelRemoved = self.eChannelRemoved.Event
	self.SpeakerAdded = self.eSpeakerAdded.Event
	self.SpeakerRemoved = self.eSpeakerRemoved.Event

	self.ChatServiceMajorVersion = 0
	self.ChatServiceMinorVersion = 5

	return self
end

return class.new()