local Speaker = {}

local RunService = game:GetService("RunService")
local Chat = game:GetService("Chat")
local ClientChatModules = Chat:WaitForChild("ClientChatModules")
local ChatSettings = require(ClientChatModules:WaitForChild("ChatSettings"))

local parent = script.Parent

local success, result = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserRemoveMessageOnTextFilterFailures")
end)
local v = success and result

pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserIsChatTranslationEnabled2")
end)

local function ShallowCopy(items) -- 2 equivalent calls inferred from this helper
	local result = {}
	for k, item in pairs(items) do
		result[k] = item
	end
	return result
end

local class = {}

local set = {
	eDestroyed = true,
	eSaidMessage = true,
	eReceivedMessage = true,
	eReceivedUnfilteredMessage = true,
	eMessageDoneFiltering = true,
	eReceivedSystemMessage = true,
	eChannelJoined = true,
	eChannelLeft = true,
	eMuted = true,
	eUnmuted = true,
	eExtraDataUpdated = true,
	eMainChannelSet = true,
	eChannelNameColorUpdated = true,
}

local dict = {
	Destroyed = "eDestroyed",
	SaidMessage = "eSaidMessage",
	ReceivedMessage = "eReceivedMessage",
	ReceivedUnfilteredMessage = "eReceivedUnfilteredMessage",
	RecievedUnfilteredMessage = "eReceivedUnfilteredMessage",
	MessageDoneFiltering = "eMessageDoneFiltering",
	ReceivedSystemMessage = "eReceivedSystemMessage",
	ChannelJoined = "eChannelJoined",
	ChannelLeft = "eChannelLeft",
	Muted = "eMuted",
	Unmuted = "eUnmuted",
	ExtraDataUpdated = "eExtraDataUpdated",
	MainChannelSet = "eMainChannelSet",
	ChannelNameColorUpdated = "eChannelNameColorUpdated",
}

function class:__index(key)
	local result = rawget(class, key)
	if result then return result end

	if set[key] and not rawget(self, key) then
		rawset(self, key, Instance.new("BindableEvent"))
	end
	local entry = dict[key]
	if entry and not rawget(self, key) then
		local v = rawget(self, entry)
		if not v then
			v = Instance.new("BindableEvent")
			rawset(self, entry, v)
		end
		rawset(self, key, v.Event)
	end
	return rawget(self, key)
end

function class:LazyFire(b, ...)
	local result = rawget(self, b)
	if result then
		result:Fire(...)
	end
end

function class:SayMessage(p, text, p2)
	if self.ChatService:InternalDoProcessCommands(self.Name, p, text) then
		return
	end
	if not text then
		return
	end

	local channel = self.Channels[text:lower()]
	if not channel then
		return
	end

	local internalPostMessage = channel:InternalPostMessage(self, p, p2)
	if internalPostMessage then
		pcall(function()
			self:LazyFire("eSaidMessage", internalPostMessage, text)
		end)
	end

	return internalPostMessage
end

function class:JoinChannel(text)
	if self.Channels[text:lower()] then
		warn('Speaker is already in channel "' .. text .. '"')
		return
	end

	local channel = self.ChatService:GetChannel(text)
	if not channel then
		error('Channel "' .. text .. '" does not exist!')
	end

	self.Channels[text:lower()] = channel
	channel:InternalAddSpeaker(self)
	local success, result = pcall(function()
		self.eChannelJoined:Fire(channel.Name, channel:GetWelcomeMessageForSpeaker(self))
	end)
	if not success and result then
		print("Error joining channel: " .. result)
	end
end

function class:LeaveChannel(text)
	if not self.Channels[text:lower()] then
		warn('Speaker is not in channel "' .. text .. '"')
		return
	end

	local channel = self.Channels[text:lower()]

	self.Channels[text:lower()] = nil
	channel:InternalRemoveSpeaker(self)
	local success, result = pcall(function()
		self:LazyFire("eChannelLeft", channel.Name)
		if self.PlayerObj then
			self.EventFolder.OnChannelLeft:FireClient(self.PlayerObj, channel.Name)
		end
	end)
	if not success and result then
		print("Error leaving channel: " .. result)
	end
end

function class:IsInChannel(text): boolean
	return self.Channels[text:lower()] ~= nil
end

function class:GetChannelList()
	local names = {}
	for _, channel in pairs(self.Channels) do
		table.insert(names, channel.Name)
	end
	return names
end

function class:SendMessage(p, text, p2, p3)
	local channel = self.Channels[text:lower()]
	if channel then
		channel:SendMessageToSpeaker(p, self.Name, p2, p3)
	elseif RunService:IsStudio() then
		warn(string.format("Speaker '%s' is not in channel '%s' and cannot receive a message in it.", self.Name, text))
	end
end

function class:SendSystemMessage(p, text, p2)
	local channel = self.Channels[text:lower()]
	if channel then
		channel:SendSystemMessageToSpeaker(p, self.Name, p2)
	elseif RunService:IsStudio() then
		warn(string.format(
			"Speaker '%s' is not in channel '%s' and cannot receive a system message in it.",
			self.Name,
			text
		))
	end
end

function class:GetPlayer()
	return self.PlayerObj
end

function class:GetNameForDisplay()
	if ChatSettings.PlayerDisplayNamesEnabled then
		local player = self:GetPlayer()

		if player then
			return player.DisplayName
		end
		return self.Name
	end

	return self.Name
end

function class:SetExtraData(key, extraData)
	self.ExtraData[key] = extraData
	self:LazyFire("eExtraDataUpdated", key, extraData)
end

function class:GetExtraData(key)
	return self.ExtraData[key]
end

function class:SetMainChannel(mainChannel)
	local success, result = pcall(function()
		self:LazyFire("eMainChannelSet", mainChannel)
		if self.PlayerObj then
			self.EventFolder.OnMainChannelSet:FireClient(self.PlayerObj, mainChannel)
		end
	end)
	if not success and result then
		print("Error setting main channel: " .. result)
	end
end

function class:AddMutedSpeaker(text)
	self.MutedSpeakers[text:lower()] = true
end

function class:RemoveMutedSpeaker(text)
	self.MutedSpeakers[text:lower()] = false
end

function class:IsSpeakerMuted(text)
	return self.MutedSpeakers[text:lower()]
end

function class:InternalDestroy()
	for _, channel in pairs(self.Channels) do
		channel:InternalRemoveSpeaker(self)
	end

	self.eDestroyed:Fire()

	self.EventFolder = nil
	self.eDestroyed:Destroy()
	self.eSaidMessage:Destroy()
	self.eReceivedMessage:Destroy()
	self.eReceivedUnfilteredMessage:Destroy()
	self.eMessageDoneFiltering:Destroy()
	self.eReceivedSystemMessage:Destroy()
	self.eChannelJoined:Destroy()
	self.eChannelLeft:Destroy()
	self.eMuted:Destroy()
	self.eUnmuted:Destroy()
	self.eExtraDataUpdated:Destroy()
	self.eMainChannelSet:Destroy()
	self.eChannelNameColorUpdated:Destroy()
end

function class:InternalAssignPlayerObject(playerObj)
	self.PlayerObj = playerObj
end

function class:InternalAssignEventFolder(eventFolder)
	self.EventFolder = eventFolder
end

function class:InternalSendMessage(p, p2)
	local success, result = pcall(function()
		self:LazyFire("eReceivedUnfilteredMessage", p, p2)
		if self.PlayerObj then
			self.EventFolder.OnNewMessage:FireClient(self.PlayerObj, p, p2)
		end
	end)
	if not success and result then
		print("Error sending internal message: " .. result)
	end
end

function class:InternalSendFilteredMessage(shallowCopy, p)
	local success, result = pcall(function()
		self:LazyFire("eReceivedMessage", shallowCopy, p)
		self:LazyFire("eMessageDoneFiltering", shallowCopy, p)
		if self.PlayerObj then
			self.EventFolder.OnMessageDoneFiltering:FireClient(self.PlayerObj, shallowCopy, p)
		end
	end)
	if not success and result then
		print("Error sending internal filtered message: " .. result)
	end
end

function class:InternalSendFilteredMessageWithTranslatedFilterResult(items, p, object)
	local shallowCopy = ShallowCopy(items) -- inferred equivalent call
	local filterResult = shallowCopy.FilterResult
	local player = self:GetPlayer()

	local translation = if player ~= nil then object:GetTranslationForLocale(player.LocaleId) else nil

	local message = ""
	local translatedMessage
	pcall(function()
		if shallowCopy.IsFilterResult then
			if player then
				message = filterResult:GetChatForUserAsync(player.UserId)
				if translation then
					translatedMessage = translation:GetChatForUserAsync(player.UserId)
				end
			else
				message = filterResult:GetNonChatStringForBroadcastAsync()
				if translation then
					translatedMessage = translation:GetNonChatStringForBroadcastAsync()
				end
			end
		else
			message = filterResult
		end
	end)

	if v then
		shallowCopy.Message = message
		if translatedMessage then shallowCopy.TranslatedMessage = translatedMessage end
		shallowCopy.FilterResult = nil
		self:InternalSendFilteredMessage(shallowCopy, p)
	elseif #message > 0 then
		shallowCopy.Message = message
		if translatedMessage then shallowCopy.TranslatedMessage = translatedMessage end
		shallowCopy.FilterResult = nil
		self:InternalSendFilteredMessage(shallowCopy, p)
	end
end

function class:InternalSendFilteredMessageWithFilterResult(items, p)
	local shallowCopy = ShallowCopy(items) -- inferred equivalent call
	local filterResult = shallowCopy.FilterResult
	local player = self:GetPlayer()

	local message = ""
	pcall(function()
		if shallowCopy.IsFilterResult then
			if player then
				message = filterResult:GetChatForUserAsync(player.UserId)
			else
				message = filterResult:GetNonChatStringForBroadcastAsync()
			end
		else
			message = filterResult
		end
	end)

	if v then
		shallowCopy.Message = message
		shallowCopy.FilterResult = nil
		self:InternalSendFilteredMessage(shallowCopy, p)
	elseif #message > 0 then
		shallowCopy.Message = message
		shallowCopy.FilterResult = nil
		self:InternalSendFilteredMessage(shallowCopy, p)
	end
end

function class:InternalSendSystemMessage(p, p2)
	local success, result = pcall(function()
		self:LazyFire("eReceivedSystemMessage", p, p2)
		if self.PlayerObj then
			self.EventFolder.OnNewSystemMessage:FireClient(self.PlayerObj, p, p2)
		end
	end)
	if not success and result then
		print("Error sending internal system message: " .. result)
	end
end

function class:UpdateChannelNameColor(p, p2)
	self:LazyFire("eChannelNameColorUpdated", p, p2)
	if self.PlayerObj then
		self.EventFolder.ChannelNameColorUpdated:FireClient(self.PlayerObj, p, p2)
	end
end

function Speaker.new(chatService, name)
	local self = setmetatable({}, class)

	self.ChatService = chatService

	self.PlayerObj = nil

	self.Name = name
	self.ExtraData = {}

	self.Channels = {}
	self.MutedSpeakers = {}
	self.EventFolder = nil

	return self
end

return Speaker