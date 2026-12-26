local ReplicatedStorage = game:GetService("ReplicatedStorage")
local script = script

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Chat = game:GetService("Chat")

local ChatService = require(script:WaitForChild("ChatService"))

local ClientChatModules = Chat:WaitForChild("ClientChatModules")
local ChatSettings = require(ClientChatModules:WaitForChild("ChatSettings"))

local v
pcall(function() v = require(Chat.ClientChatModules.ChatLocalization) end)
v = v or {}

local maxChannelNameCheckLength = ChatSettings.MaxChannelNameCheckLength or 50
local MaximumMessageLength = ChatSettings.MaximumMessageLength

if not v.FormatMessageToSend or not v.LocalizeFormattedMessage then
	function v:FormatMessageToSend(_, p)
		return p
	end
end

local ifDoesntExistsByName = {}

local defaultChatSystemChatEvents = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
if not defaultChatSystemChatEvents then
	defaultChatSystemChatEvents = Instance.new("Folder")
	defaultChatSystemChatEvents.Name = "DefaultChatSystemChatEvents"
	defaultChatSystemChatEvents.Archivable = false
	defaultChatSystemChatEvents.Parent = ReplicatedStorage
end

local function validateMessageLength(text): boolean
	if text:len() > MaximumMessageLength * 6 then
		return false
	end

	if utf8.len(text) == nil then
		return false
	end

	if utf8.len(utf8.nfcnormalize(text)) > MaximumMessageLength then
		return false
	end

	return true
end

local function validateChannelNameLength(text): boolean
	if text:len() > maxChannelNameCheckLength * 6 then
		return false
	end

	if utf8.len(text) == nil then
		return false
	end

	if utf8.len(utf8.nfcnormalize(text)) > maxChannelNameCheckLength then
		return false
	end

	return true
end

local function emptyFunction() end

local function GetObjectWithNameAndType(instance, name, className)
	for _, child in pairs(instance:GetChildren()) do
		if child:IsA(className) and child.Name == name then
			return child
		end
	end

	return nil
end

local function CreateIfDoesntExist(parent, name, className) -- 4 equivalent calls inferred from this helper
	local ifDoesntExist = GetObjectWithNameAndType(parent, name, className)
	if not ifDoesntExist then
		ifDoesntExist = Instance.new(className)
		ifDoesntExist.Name = name
		ifDoesntExist.Parent = parent
	end
	ifDoesntExistsByName[name] = ifDoesntExist

	return ifDoesntExist
end

local function CreateEventIfItDoesntExist(defaultChatSystemChatEvents, name) -- 11 equivalent calls inferred from this helper
	local ifDoesntExist = CreateIfDoesntExist(defaultChatSystemChatEvents, name, "RemoteEvent") -- inferred equivalent call
	ifDoesntExist.OnServerEvent:Connect(emptyFunction)
	return ifDoesntExist
end

CreateEventIfItDoesntExist(defaultChatSystemChatEvents, "OnNewMessage") -- inferred equivalent call
CreateEventIfItDoesntExist(defaultChatSystemChatEvents, "OnMessageDoneFiltering") -- inferred equivalent call
CreateEventIfItDoesntExist(defaultChatSystemChatEvents, "OnNewSystemMessage") -- inferred equivalent call
CreateEventIfItDoesntExist(defaultChatSystemChatEvents, "OnChannelJoined") -- inferred equivalent call
CreateEventIfItDoesntExist(defaultChatSystemChatEvents, "OnChannelLeft") -- inferred equivalent call
CreateEventIfItDoesntExist(defaultChatSystemChatEvents, "OnMuted") -- inferred equivalent call
CreateEventIfItDoesntExist(defaultChatSystemChatEvents, "OnUnmuted") -- inferred equivalent call
CreateEventIfItDoesntExist(defaultChatSystemChatEvents, "OnMainChannelSet") -- inferred equivalent call
CreateEventIfItDoesntExist(defaultChatSystemChatEvents, "ChannelNameColorUpdated") -- inferred equivalent call

CreateEventIfItDoesntExist(defaultChatSystemChatEvents, "SayMessageRequest") -- inferred equivalent call
CreateEventIfItDoesntExist(defaultChatSystemChatEvents, "SetBlockedUserIdsRequest") -- inferred equivalent call
CreateIfDoesntExist(defaultChatSystemChatEvents, "GetInitDataRequest", "RemoteFunction") -- inferred equivalent call
CreateIfDoesntExist(defaultChatSystemChatEvents, "MutePlayerRequest", "RemoteFunction") -- inferred equivalent call
CreateIfDoesntExist(defaultChatSystemChatEvents, "UnMutePlayerRequest", "RemoteFunction") -- inferred equivalent call

local ifDoesntExistsByName2 = ifDoesntExistsByName

local function CreatePlayerSpeakerObject(player)
	local speaker = ChatService:GetSpeaker(player.Name)
	if speaker then
		ChatService:RemoveSpeaker(player.Name)
	end

	local internalAddSpeakerWithPlayerObject = ChatService:InternalAddSpeakerWithPlayerObject(
		player.Name,
		player,
		false
	)

	for _, autoJoinChannel in pairs(ChatService:GetAutoJoinChannelList()) do
		internalAddSpeakerWithPlayerObject:JoinChannel(autoJoinChannel.Name)
	end

	internalAddSpeakerWithPlayerObject:InternalAssignEventFolder(ifDoesntExistsByName2)

	internalAddSpeakerWithPlayerObject.ChannelJoined:connect(function(p, p2)
		local historyLog
		local channelNameColor

		local channel = ChatService:GetChannel(p)
		if channel then
			historyLog = channel:GetHistoryLogForSpeaker(internalAddSpeakerWithPlayerObject)
			channelNameColor = channel.ChannelNameColor
		end
		ifDoesntExistsByName2.OnChannelJoined:FireClient(player, p, p2, historyLog, channelNameColor)
	end)

	internalAddSpeakerWithPlayerObject.Muted:connect(function(p, p2, p3)
		ifDoesntExistsByName2.OnMuted:FireClient(player, p, p2, p3)
	end)

	internalAddSpeakerWithPlayerObject.Unmuted:connect(function(p)
		ifDoesntExistsByName2.OnUnmuted:FireClient(player, p)
	end)

	ChatService:InternalFireSpeakerAdded(internalAddSpeakerWithPlayerObject.Name)
end

ifDoesntExistsByName2.SayMessageRequest.OnServerEvent:connect(function(player, value, value2)
	if type(value) ~= "string" then
		return
	elseif not validateMessageLength(value) then
		return
	end

	if type(value2) ~= "string" then
		return
	elseif not validateChannelNameLength(value2) then
		return
	end

	local speaker = ChatService:GetSpeaker(player.Name)
	if speaker then
		return speaker:SayMessage(value, value2)
	end

	return nil
end)

ifDoesntExistsByName2.MutePlayerRequest.OnServerInvoke = function(player, value)
	if type(value) ~= "string" then
		return
	end

	local speaker = ChatService:GetSpeaker(player.Name)
	if speaker then
		local chatServiceSpeaker = ChatService:GetSpeaker(value)
		if chatServiceSpeaker then
			speaker:AddMutedSpeaker(chatServiceSpeaker.Name)
			return true
		end
	end
	return false
end

ifDoesntExistsByName2.UnMutePlayerRequest.OnServerInvoke = function(player, value)
	if type(value) ~= "string" then
		return
	end

	local speaker = ChatService:GetSpeaker(player.Name)
	if speaker then
		local chatServiceSpeaker = ChatService:GetSpeaker(value)
		if chatServiceSpeaker then
			speaker:RemoveMutedSpeaker(chatServiceSpeaker.Name)
			return true
		end
	end
	return false
end

local byPlayer = {}

Players.PlayerAdded:connect(function(player)
	for k, userIds in pairs(byPlayer) do
		local speaker = ChatService:GetSpeaker(k.Name)
		if speaker then
			for i = 1, #userIds do
				local userId = userIds[i]
				if userId == player.UserId then
					speaker:AddMutedSpeaker(player.Name)
				end
			end
		end
	end
end)

Players.PlayerRemoving:connect(function(player)
	byPlayer[player] = nil
end)

ifDoesntExistsByName2.SetBlockedUserIdsRequest.OnServerEvent:Connect(function(player, list)
	if type(list) ~= "table" then
		return
	end

	local list2 = {}
	local speaker = ChatService:GetSpeaker(player.Name)
	if speaker then
		for i = 1, math.min(#list, 50) do
			if type(list[i]) == "number" then
				table.insert(list2, list[i])

				local player2 = Players:GetPlayerByUserId(list[i])
				if player2 then
					speaker:AddMutedSpeaker(player2.Name)
				end
			end
		end

		byPlayer[player] = list2
	end
end)

ifDoesntExistsByName2.GetInitDataRequest.OnServerInvoke = function(player)
	local speaker = ChatService:GetSpeaker(player.Name)
	if not speaker or not speaker:GetPlayer() then
		CreatePlayerSpeakerObject(player)
		speaker = ChatService:GetSpeaker(player.Name)
	end

	local v = {
		Channels = {},
		SpeakerExtraData = {},
	}
	for _, channel in pairs(speaker:GetChannelList()) do
		local chatServiceChannel = ChatService:GetChannel(channel)
		if chatServiceChannel then
			local channel2 = {
				channel,
				chatServiceChannel:GetWelcomeMessageForSpeaker(speaker),
				chatServiceChannel:GetHistoryLogForSpeaker(speaker),
				chatServiceChannel.ChannelNameColor,
			}

			table.insert(v.Channels, channel2)
		end
	end

	for _, speaker2 in pairs(ChatService:GetSpeakerList()) do
		local chatServiceSpeaker = ChatService:GetSpeaker(speaker2)
		v.SpeakerExtraData[speaker2] = chatServiceSpeaker.ExtraData
	end

	return v
end

local function DoJoinCommand(p, text, p2)
	local speaker = ChatService:GetSpeaker(p)
	local channel = ChatService:GetChannel(text)

	if speaker then
		if channel then
			if channel.Joinable then
				if speaker:IsInChannel(channel.Name) then
					speaker:SetMainChannel(channel.Name)
					local formattedMessage = v:FormatMessageToSend(
						"GameChat_SwitchChannel_NowInChannel",
						string.format("You are now chatting in channel: '%s'", channel.Name),
						"RBX_NAME",
						channel.Name
					)
					speaker:SendSystemMessage(formattedMessage, channel.Name)
				else
					speaker:JoinChannel(channel.Name)
				end
			else
				local formattedMessage = v:FormatMessageToSend(
					"GameChat_ChatServiceRunner_YouCannotJoinChannel",
					"You cannot join channel '" .. text .. "'.",
					"RBX_NAME",
					text
				)
				speaker:SendSystemMessage(formattedMessage, p2)
			end
		else
			local formattedMessage = v:FormatMessageToSend(
				"GameChat_ChatServiceRunner_ChannelDoesNotExist",
				"Channel '" .. text .. "' does not exist.",
				"RBX_NAME",
				text
			)
			speaker:SendSystemMessage(formattedMessage, p2)
		end
	end
end

local function DoLeaveCommand(p, text, p2)
	local speaker = ChatService:GetSpeaker(p)
	local channel = ChatService:GetChannel(text)

	if speaker then
		if speaker:IsInChannel(text) then
			if channel.Leavable then
				speaker:LeaveChannel(channel.Name)
				local formattedMessage = v:FormatMessageToSend(
					"GameChat_ChatService_YouHaveLeftChannel",
					string.format("You have left channel '%s'", text),
					"RBX_NAME",
					channel.Name
				)
				speaker:SendSystemMessage(formattedMessage, "System")
			else
				local formattedMessage = v:FormatMessageToSend(
					"GameChat_ChatServiceRunner_YouCannotLeaveChannel",
					"You cannot leave channel '" .. text .. "'.",
					"RBX_NAME",
					text
				)
				speaker:SendSystemMessage(formattedMessage, p2)
			end
		else
			local formattedMessage = v:FormatMessageToSend(
				"GameChat_ChatServiceRunner_YouAreNotInChannel",
				"You are not in channel '" .. text .. "'.",
				"RBX_NAME",
				text
			)
			speaker:SendSystemMessage(formattedMessage, p2)
		end
	end
end

ChatService:RegisterProcessCommandsFunction("default_commands", function(p, text, p2): boolean
	if string.sub(text, 1, 6):lower() == "/join " then
		DoJoinCommand(p, string.sub(text, 7), p2)
		return true
	elseif string.sub(text, 1, 3):lower() == "/j " then
		DoJoinCommand(p, string.sub(text, 4), p2)
		return true
	elseif string.sub(text, 1, 7):lower() == "/leave " then
		DoLeaveCommand(p, string.sub(text, 8), p2)
		return true
	elseif string.sub(text, 1, 3):lower() == "/l " then
		DoLeaveCommand(p, string.sub(text, 4), p2)
		return true
	end

	return false
end)

if ChatSettings.GeneralChannelName and ChatSettings.GeneralChannelName ~= "" then
	local channel = ChatService:AddChannel(ChatSettings.GeneralChannelName)

	channel.Leavable = false
	channel.AutoJoin = true

	channel:RegisterGetWelcomeMessageFunction(function(object)
		if RunService:IsStudio() then
			return nil
		end
		local player = object:GetPlayer()
		if player then
			local success, result = pcall(function()
				return Chat:CanUserChatAsync(player.UserId)
			end)
			if success and not result then
				return ""
			end
		end
	end)
end

local channel = ChatService:AddChannel("System")
channel.Leavable = false
channel.AutoJoin = true
channel.WelcomeMessage = v:FormatMessageToSend(
	"GameChat_ChatServiceRunner_SystemChannelWelcomeMessage",
	"This channel is for system and game notifications."
)

channel.SpeakerJoined:connect(function(p)
	channel:MuteSpeaker(p)
end)

local function TryRunModule(moduleScript)
	if moduleScript:IsA("ModuleScript") then
		local module = require(moduleScript)
		if type(module) == "function" then
			module(ChatService)
		end
	end
end

local ChatModules = Chat:WaitForChild("ChatModules")
ChatModules.ChildAdded:connect(function(child)
	local success, result = pcall(TryRunModule, child)
	if not success and result then
		print("Error running module " .. child.Name .. ": " .. result)
	end
end)

for _, child in pairs(ChatModules:GetChildren()) do
	local success, result = pcall(TryRunModule, child)
	if not success and result then
		print("Error running module " .. child.Name .. ": " .. result)
	end
end

Players.PlayerRemoving:connect(function(player)
	if ChatService:GetSpeaker(player.Name) then
		ChatService:RemoveSpeaker(player.Name)
	end
end)