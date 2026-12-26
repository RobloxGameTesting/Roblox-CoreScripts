local success, result = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserShouldMuteUnfilteredMessage")
end)
local v = success and result

local success2, result2 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserRemoveMessageOnTextFilterFailures")
end)
local v2 = success2 and result2

local success3, result3 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserIsChatTranslationEnabled2")
end)
local v3 = success3 and result3

local ChatChannel = {}

local parent = script.Parent
local Chat = game:GetService("Chat")
local RunService = game:GetService("RunService")
local ClientChatModules = Chat:WaitForChild("ClientChatModules")
local ChatSettings = require(ClientChatModules:WaitForChild("ChatSettings"))

local ChatConstants = require(ClientChatModules:WaitForChild("ChatConstants"))
local Util = require(parent:WaitForChild("Util"))

local v4

pcall(function() v4 = require(game:GetService("Chat").ClientChatModules.ChatLocalization) end)
v4 = v4 or {}

if not v4.FormatMessageToSend or not v4.LocalizeFormattedMessage then
	function v4:FormatMessageToSend(_, p)
		return p
	end
end

local class = {}
class.__index = class

function class:SendSystemMessage(text, items)
	local internalCreateMessageObject = self:InternalCreateMessageObject(text, nil, true, items)

	local success, result = pcall(function() self.eMessagePosted:Fire(internalCreateMessageObject) end)
	if not success and result then
		print("Error posting message: " .. result)
	end

	self:InternalAddMessageToHistoryLog(internalCreateMessageObject)

	for _, speaker in pairs(self.Speakers) do
		speaker:InternalSendSystemMessage(internalCreateMessageObject, self.Name)
	end

	return internalCreateMessageObject
end

function class:SendSystemMessageToSpeaker(text, key, items)
	local speaker = self.Speakers[key]
	if speaker then
		local internalCreateMessageObject = self:InternalCreateMessageObject(text, nil, true, items)
		speaker:InternalSendSystemMessage(internalCreateMessageObject, self.Name)
	elseif RunService:IsStudio() then
		warn(string.format("Speaker '%s' is not in channel '%s' and cannot be sent a system message", key, self.Name))
	end
end

function class:SendMessageObjToFilters(message, p, p2)
	local message2 = p.Message
	p.Message = message
	self:InternalDoMessageFilter(p2.Name, p, self.Name)
	self.ChatService:InternalDoMessageFilter(p2.Name, p, self.Name)
	local message3 = p.Message
	p.Message = message2
	return message3
end

function class:CanCommunicateByUserId(userId, userId2)
	if RunService:IsStudio() then
		return true
	end

	if userId == 0 or userId2 == 0 then
		return true
	end
	local success, result = pcall(function()
		return Chat:CanUsersChatAsync(userId, userId2)
	end)
	return success and result
end

function class:CanCommunicate(object, speaker)
	local player = object:GetPlayer()
	local speakerPlayer = speaker:GetPlayer()
	if player and speakerPlayer then
		return self:CanCommunicateByUserId(player.UserId, speakerPlayer.UserId)
	end
	return true
end

function class:SendMessageToSpeaker(p, key, fromSpeaker, items)
	local speaker = self.Speakers[key]
	local chatServiceSpeaker = self.ChatService:GetSpeaker(fromSpeaker)
	if speaker and chatServiceSpeaker then
		local isSpeakerMuted = speaker:IsSpeakerMuted(fromSpeaker)
		if isSpeakerMuted then
			return
		end

		if not self:CanCommunicate(speaker, chatServiceSpeaker) then
			return
		end

		local internalCreateMessageObject = self:InternalCreateMessageObject(p, fromSpeaker, key == fromSpeaker, items)
		p = self:SendMessageObjToFilters(p, internalCreateMessageObject, fromSpeaker)
		speaker:InternalSendMessage(internalCreateMessageObject, self.Name)

		local chat = self.Private and Enum.TextFilterContext.PrivateChat or Enum.TextFilterContext.PublicChat
		local internalApplyRobloxFilterNewAPI, isFilterResult, filterResult = self.ChatService:InternalApplyRobloxFilterNewAPI(
			internalCreateMessageObject.FromSpeaker,
			p,
			chat
		)
		if internalApplyRobloxFilterNewAPI then
			internalCreateMessageObject.FilterResult = filterResult
			internalCreateMessageObject.IsFilterResult = isFilterResult
			internalCreateMessageObject.IsFiltered = true
			speaker:InternalSendFilteredMessageWithFilterResult(internalCreateMessageObject, self.Name)
		end
	elseif RunService:IsStudio() then
		warn(string.format("Speaker '%s' is not in channel '%s' and cannot be sent a message", key, self.Name))
	end
end

function class:KickSpeaker(p, p2)
	local speaker = self.ChatService:GetSpeaker(p)
	if not speaker then
		error('Speaker "' .. p .. '" does not exist!')
	end

	local text, text2
	local name = speaker:GetNameForDisplay()

	if p2 then
		text = string.format("You were kicked from '%s' for the following reason(s): %s", self.Name, p2)
		text2 = string.format("%s was kicked for the following reason(s): %s", name, p2)
	else
		text = string.format("You were kicked from '%s'", self.Name)
		text2 = string.format("%s was kicked", name)
	end

	self:SendSystemMessageToSpeaker(text, p)
	speaker:LeaveChannel(self.Name)
	self:SendSystemMessage(text2)
end

function class:MuteSpeaker(text, p, p2: number?)
	local speaker = self.ChatService:GetSpeaker(text)
	if not speaker then
		error('Speaker "' .. text .. '" does not exist!')
	end

	self.Mutes[text:lower()] = if p2 == 0 or p2 == nil then 0 else os.time() + p2

	if p then
		local name = speaker:GetNameForDisplay()

		self:SendSystemMessage(string.format("%s was muted for the following reason(s): %s", name, p))
	end

	local success, result = pcall(function() self.eSpeakerMuted:Fire(text, p, p2) end)
	if not success and result then
		print("Error mutting speaker: " .. result)
	end

	local chatServiceSpeaker = self.ChatService:GetSpeaker(text)
	if chatServiceSpeaker then
		local success4, result4 = pcall(function() chatServiceSpeaker.eMuted:Fire(self.Name, p, p2) end)
		if not success4 and result4 then
			print("Error mutting speaker: " .. result4)
		end
	end
end

function class:UnmuteSpeaker(name)
	local speaker = self.ChatService:GetSpeaker(name)
	if not speaker then
		error('Speaker "' .. name .. '" does not exist!')
	end

	self.Mutes[name:lower()] = nil

	local success, result = pcall(function() self.eSpeakerUnmuted:Fire(name) end)
	if not success and result then
		print("Error unmuting speaker: " .. result)
	end

	local chatServiceSpeaker = self.ChatService:GetSpeaker(name)
	if chatServiceSpeaker then
		local success4, result4 = pcall(function() chatServiceSpeaker.eUnmuted:Fire(self.Name) end)
		if not success4 and result4 then
			print("Error unmuting speaker: " .. result4)
		end
	end
end

function class:IsSpeakerMuted(text): boolean
	return self.Mutes[text:lower()] ~= nil
end

function class:GetSpeakerList()
	local names = {}
	for _, speaker in pairs(self.Speakers) do
		table.insert(names, speaker.Name)
	end
	return names
end

function class:RegisterFilterMessageFunction(p, p2, p3)
	if self.FilterMessageFunctions:HasFunction(p) then
		error(string.format("FilterMessageFunction '%s' already exists", p))
	end
	self.FilterMessageFunctions:AddFunction(p, p2, p3)
end

function class:FilterMessageFunctionExists(path)
	return self.FilterMessageFunctions:HasFunction(path)
end

function class:UnregisterFilterMessageFunction(p)
	if not self.FilterMessageFunctions:HasFunction(p) then
		error(string.format("FilterMessageFunction '%s' does not exists", p))
	end
	self.FilterMessageFunctions:RemoveFunction(p)
end

function class:RegisterProcessCommandsFunction(p, p2, p3)
	if self.ProcessCommandsFunctions:HasFunction(p) then
		error(string.format("ProcessCommandsFunction '%s' already exists", p))
	end
	self.ProcessCommandsFunctions:AddFunction(p, p2, p3)
end

function class:ProcessCommandsFunctionExists(path)
	return self.ProcessCommandsFunctions:HasFunction(path)
end

function class:UnregisterProcessCommandsFunction(p)
	if not self.ProcessCommandsFunctions:HasFunction(p) then
		error(string.format("ProcessCommandsFunction '%s' does not exist", p))
	end
	self.ProcessCommandsFunctions:RemoveFunction(p)
end

local function ShallowCopy(items) -- 3 equivalent calls inferred from this helper
	local result = {}
	for k, item in pairs(items) do
		result[k] = item
	end
	return result
end

function class:GetHistoryLog()
	return ShallowCopy(self.ChatHistory) -- inferred equivalent call
end

function class:GetHistoryLogForSpeaker(object)
	local userId = -1
	local player = object:GetPlayer()
	if player then
		userId = player.UserId
	end
	local shallowCopies = {}

	for i = 1, #self.ChatHistory do
		local speakerUserId = self.ChatHistory[i].SpeakerUserId
		if self:CanCommunicateByUserId(userId, speakerUserId) then
			local shallowCopy = ShallowCopy(self.ChatHistory[i]) -- inferred equivalent call

			if
				shallowCopy.MessageType == ChatConstants.MessageTypeDefault
				or shallowCopy.MessageType == ChatConstants.MessageTypeMeCommand
			then
				local filterResult = shallowCopy.FilterResult
				if shallowCopy.IsFilterResult then
					if player then
						shallowCopy.Message = filterResult:GetChatForUserAsync(player.UserId)
					else
						shallowCopy.Message = filterResult:GetNonChatStringForBroadcastAsync()
					end
				else
					shallowCopy.Message = filterResult
				end
			end

			table.insert(shallowCopies, shallowCopy)
		end
	end
	return shallowCopies
end

function class:InternalDestroy()
	for _, speaker in pairs(self.Speakers) do
		speaker:LeaveChannel(self.Name)
	end

	self.eDestroyed:Fire()

	self.eDestroyed:Destroy()
	self.eMessagePosted:Destroy()
	self.eSpeakerJoined:Destroy()
	self.eSpeakerLeft:Destroy()
	self.eSpeakerMuted:Destroy()
	self.eSpeakerUnmuted:Destroy()
end

function class:InternalDoMessageFilter(name, p, name2)
	local iterator = self.FilterMessageFunctions:GetIterator()
	for k, fn, _ in iterator do
		local success, result = pcall(function()
			fn(name, p, name2)
		end)

		if not success then
			warn(string.format("DoMessageFilter Function '%s' failed for reason: %s", k, result))
		end
	end
end

function class:InternalDoProcessCommands(name, message, name2): boolean
	local iterator = self.ProcessCommandsFunctions:GetIterator()
	for k, fn, _ in iterator do
		local success, result = pcall(function()
			local result = fn(name, message, name2)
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

function getLanguageCodeFromLocale(localeId)
	local result = string.gmatch(localeId, "[^-]+")()
	if result then
		return result
	end
	return "en"
end

function class:InternalPostMessage(object, message, items)
	if self:InternalDoProcessCommands(object.Name, message, self.Name) then return false end

	if self.Mutes[object.Name:lower()] ~= nil then
		local mute = self.Mutes[object.Name:lower()]
		if mute > 0 and mute < os.time() then
			self:UnmuteSpeaker(object.Name)
		else
			self:SendSystemMessageToSpeaker(
				v4:FormatMessageToSend(
					"GameChat_ChatChannel_MutedInChannel",
					"You are muted and cannot talk in this channel"
				),
				object.Name
			)
			return false
		end
	end

	local v5 = self:InternalCreateMessageObject(message, object.Name, false, items)

	v5.Message = message
	local result
	pcall(function()
		result = Chat:InvokeChatCallback(Enum.ChatCallbackType.OnServerReceivingMessage, v5)
	end)
	v5.Message = nil

	if result then
		if result.ShouldDeliver == false then
			return false
		end
		v5 = result
	end

	message = self:SendMessageObjToFilters(message, v5, object)

	local names = {}
	for _, speaker in pairs(self.Speakers) do
		local isSpeakerMuted = speaker:IsSpeakerMuted(object.Name)
		if not isSpeakerMuted and self:CanCommunicate(object, speaker) then
			table.insert(names, speaker.Name)
			if speaker.Name == object.Name then
				local shallowCopy = ShallowCopy(v5) -- inferred equivalent call
				if v then
					shallowCopy.Message = string.rep("_", v5.MessageLengthUtf8 or v5.MessageLength)
				else
					shallowCopy.Message = message
				end
				shallowCopy.IsFiltered = true

				speaker:InternalSendMessage(shallowCopy, self.Name)
			else
				speaker:InternalSendMessage(v5, self.Name)
			end
		end
	end

	local success, result4 = pcall(function() self.eMessagePosted:Fire(v5) end)
	if not success and result4 then
		print("Error posting message: " .. result4)
	end

	local chat = self.Private and Enum.TextFilterContext.PrivateChat or Enum.TextFilterContext.PublicChat
	local v6
	if v3 then
		local keys = {}
		local languageCodeSet = {}
		for _, speaker in pairs(self.Speakers) do
			local player = speaker:GetPlayer()
			if player ~= nil and player.LocaleId ~= nil then
				local languageCode = getLanguageCodeFromLocale(player.LocaleId)
				languageCodeSet[languageCode] = true
			end
		end
		for key, _ in languageCodeSet do
			table.insert(keys, key)
		end

		local internalApplyRobloxFilterAndTranslate, isFilterResult, filterResult = self.ChatService:InternalApplyRobloxFilterAndTranslate(
			v5.FromSpeaker,
			keys,
			message,
			chat
		)
		if internalApplyRobloxFilterAndTranslate then
			if isFilterResult then
				v5.FilterResult = filterResult.SourceText
			else
				v5.FilterResult = filterResult
			end
			v5.IsFilterResult = isFilterResult
			if isFilterResult then
				v6 = filterResult
			end
		elseif v2 then
			v5.IsFilterResult = false
			v5.FilterResult = ""
			v5.MessageLength = 0
		else
			return false
		end
	else
		local internalApplyRobloxFilterNewAPI, isFilterResult, filterResult = self.ChatService:InternalApplyRobloxFilterNewAPI(
			v5.FromSpeaker,
			message,
			chat
		)
		if internalApplyRobloxFilterNewAPI then
			v5.FilterResult = filterResult
			v5.IsFilterResult = isFilterResult
		elseif v2 then
			v5.IsFilterResult = false
			v5.FilterResult = ""
			v5.MessageLength = 0
		else
			return false
		end
	end

	v5.IsFiltered = true
	self:InternalAddMessageToHistoryLog(v5)

	for _, name in pairs(names) do
		local speaker = self.Speakers[name]
		if speaker then
			local v7 = v3
				and v6
				and object:GetPlayer() ~= nil
				and speaker:GetPlayer() ~= nil
				and object:GetPlayer().LocaleId ~= speaker:GetPlayer().LocaleId

			if v7 then
				speaker:InternalSendFilteredMessageWithTranslatedFilterResult(v5, self.Name, v6)
			else
				speaker:InternalSendFilteredMessageWithFilterResult(v5, self.Name)
			end
		end
	end

	local names2 = {}
	for _, speaker in pairs(self.Speakers) do
		local isSpeakerMuted = speaker:IsSpeakerMuted(object.Name)
		if not isSpeakerMuted and self:CanCommunicate(object, speaker) then
			local found = false
			for _, name in pairs(names) do
				if speaker.Name == name then
					found = true
					break
				end
			end
			if not found then
				table.insert(names2, speaker.Name)
			end
		end
	end

	for _, name in pairs(names2) do
		local speaker = self.Speakers[name]
		if speaker then
			speaker:InternalSendFilteredMessageWithFilterResult(v5, self.Name)
		end
	end

	return v5
end

function class:InternalAddSpeaker(speaker)
	if self.Speakers[speaker.Name] then
		warn('Speaker "' .. speaker.name .. '" is already in the channel!')
		return
	end

	self.Speakers[speaker.Name] = speaker
	local success, result = pcall(function() self.eSpeakerJoined:Fire(speaker.Name) end)
	if not success and result then
		print("Error removing channel: " .. result)
	end
end

function class:InternalRemoveSpeaker(p)
	if not self.Speakers[p.Name] then
		warn('Speaker "' .. p.name .. '" is not in the channel!')
		return
	end

	self.Speakers[p.Name] = nil
	local success, result = pcall(function() self.eSpeakerLeft:Fire(p.Name) end)
	if not success and result then
		print("Error removing speaker: " .. result)
	end
end

function class:InternalRemoveExcessMessagesFromLog()
	local remove = table.remove
	while #self.ChatHistory > self.MaxHistory do
		remove(self.ChatHistory, 1)
	end
end

function class:InternalAddMessageToHistoryLog(p)
	table.insert(self.ChatHistory, p)

	self:InternalRemoveExcessMessagesFromLog()
end

function class:GetMessageType(_, fromSpeaker)
	if fromSpeaker == nil then
		return ChatConstants.MessageTypeSystem
	end
	return ChatConstants.MessageTypeDefault
end

function class:InternalCreateMessageObject(text, fromSpeaker, isFiltered, extraData)
	local messageType = self:GetMessageType(text, fromSpeaker)

	local userId = -1
	local name
	local speaker

	if fromSpeaker then
		speaker = self.ChatService:GetSpeaker(fromSpeaker)
		if speaker then
			local player = speaker:GetPlayer()
			if player then
				userId = player.UserId

				if ChatSettings.PlayerDisplayNamesEnabled then
					name = speaker:GetNameForDisplay()
				end
			else
				userId = 0
			end
		end
	end

	local v = {
		ID = self.ChatService:InternalGetUniqueMessageId(),
		FromSpeaker = fromSpeaker,
		SpeakerDisplayName = name,
		SpeakerUserId = userId,
		OriginalChannel = self.Name,
		MessageLength = string.len(text),
		MessageLengthUtf8 = utf8.len(utf8.nfcnormalize(text)),
		MessageType = messageType,
		IsFiltered = isFiltered,
		Message = isFiltered and text or nil,

		Time = os.time(),
		ExtraData = {},
	}

	if speaker then
		for k, extraData2 in pairs(speaker.ExtraData) do
			v.ExtraData[k] = extraData2
		end
	end

	if extraData then
		for k, extraData2 in pairs(extraData) do
			v.ExtraData[k] = extraData2
		end
	end

	return v
end

function class:SetChannelNameColor(channelNameColor)
	self.ChannelNameColor = channelNameColor
	for _, speaker in pairs(self.Speakers) do
		speaker:UpdateChannelNameColor(self.Name, channelNameColor)
	end
end

function class:GetWelcomeMessageForSpeaker(p)
	if self.GetWelcomeMessageFunction then
		local welcomeMessageFunction = self.GetWelcomeMessageFunction(p)
		if welcomeMessageFunction then
			return welcomeMessageFunction
		end
	end
	return self.WelcomeMessage
end

function class:RegisterGetWelcomeMessageFunction(getWelcomeMessageFunction)
	if type(getWelcomeMessageFunction) ~= "function" then
		error("RegisterGetWelcomeMessageFunction must be called with a function.")
	end
	self.GetWelcomeMessageFunction = getWelcomeMessageFunction
end

function class:UnRegisterGetWelcomeMessageFunction()
	self.GetWelcomeMessageFunction = nil
end

function ChatChannel.new(chatService, name, welcomeMessage, channelNameColor)
	local self = setmetatable({}, class)

	self.ChatService = chatService

	self.Name = name
	self.WelcomeMessage = welcomeMessage or ""
	self.GetWelcomeMessageFunction = nil
	self.ChannelNameColor = channelNameColor

	self.Joinable = true
	self.Leavable = true
	self.AutoJoin = false
	self.Private = false

	self.Speakers = {}
	self.Mutes = {}

	self.MaxHistory = 200
	self.HistoryIndex = 0
	self.ChatHistory = {}

	self.FilterMessageFunctions = Util:NewSortedFunctionContainer()
	self.ProcessCommandsFunctions = Util:NewSortedFunctionContainer()

	self.eDestroyed = Instance.new("BindableEvent")
	self.eMessagePosted = Instance.new("BindableEvent")
	self.eSpeakerJoined = Instance.new("BindableEvent")
	self.eSpeakerLeft = Instance.new("BindableEvent")
	self.eSpeakerMuted = Instance.new("BindableEvent")
	self.eSpeakerUnmuted = Instance.new("BindableEvent")

	self.MessagePosted = self.eMessagePosted.Event
	self.SpeakerJoined = self.eSpeakerJoined.Event
	self.SpeakerLeft = self.eSpeakerLeft.Event
	self.SpeakerMuted = self.eSpeakerMuted.Event
	self.SpeakerUnmuted = self.eSpeakerUnmuted.Event
	self.Destroyed = self.eDestroyed.Event

	return self
end

return ChatChannel