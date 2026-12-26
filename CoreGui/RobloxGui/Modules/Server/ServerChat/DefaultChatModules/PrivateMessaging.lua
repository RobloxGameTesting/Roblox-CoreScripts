local Chat = game:GetService("Chat")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")
local ClientChatModules = Chat:WaitForChild("ClientChatModules")
local ChatModules = Chat:WaitForChild("ChatModules")
local ChatConstants = require(ClientChatModules:WaitForChild("ChatConstants"))
local ChatSettings = require(ClientChatModules:WaitForChild("ChatSettings"))
local DisplayNameHelpers = require(ChatModules.Utility.DisplayNameHelpers)

local ChatLocalization

pcall(function()
	ChatLocalization = require(game:GetService("Chat").ClientChatModules.ChatLocalization)
end)
if ChatLocalization == nil then ChatLocalization = {} end
if not ChatLocalization.FormatMessageToSend or not ChatLocalization.LocalizeFormattedMessage then
	function ChatLocalization:FormatMessageToSend(_, p)
		return p
	end
end

local errorMessageTextColor = ChatSettings.ErrorMessageTextColor or Color3.fromRGB(245, 50, 50)
local v = { ChatColor = errorMessageTextColor }

local v2 = false
local success, result = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserUseNewDirectChatAPI")
end)
if success then
	v2 = result
end

local function GetWhisperChannelPrefix() -- 1 equivalent call inferred from this helper
	if ChatConstants.WhisperChannelPrefix then
		return ChatConstants.WhisperChannelPrefix
	end
	return "To "
end

local function GetWhisperChannelId(p) -- 4 equivalent calls inferred from this helper
	return GetWhisperChannelPrefix() .. p -- inferred equivalent call
end

local function Run(object)
	local function CanCommunicate(speaker, speaker2)
		if RunService:IsStudio() then
			return true
		end
		local player = speaker:GetPlayer()
		local speakerPlayer = speaker2:GetPlayer()
		if player and speakerPlayer then
			if v2 then
				local success, result = pcall(function()
					return TextChatService:CanUsersDirectChatAsync(player.UserId, { speakerPlayer.UserId })
				end)
				return success and #result > 0
			end
			local success, result = pcall(function()
				return Chat:CanUsersChatAsync(player.UserId, speakerPlayer.UserId)
			end)
			return success and result
		end

		return false
	end

	local function DoWhisperCommand(p, text, p2)
		local speaker = object:GetSpeaker(p)
		local text2 = text
		local text3

		if string.sub(text, 1, 1) == '"' then
			local start = string.find(text, '"', 2)
			if start then
				text2 = string.sub(text, 2, start - 1)
				text3 = string.sub(text, start + 2)
			end
		else
			local result = string.match(text, "^[^%s]+")
			if result then
				text2 = result
				text3 = string.sub(text, string.len(text2) + 2)
			end
		end

		local userName, v3

		if ChatSettings.PlayerDisplayNamesEnabled and ChatSettings.WhisperByDisplayNameEnabled then
			userName, v3 = DisplayNameHelpers.getUserNameFromChattedName(text2, p, speaker:GetNameForDisplay())
		else
			userName, v3 = DisplayNameHelpers.getUserNameFromChattedName(text2, p, nil)
		end

		local speaker2 = object:GetSpeaker(userName)

		if v3 == DisplayNameHelpers.CommandErrorCodes.ChattingToSelf then
			speaker:SendSystemMessage(
				ChatLocalization:FormatMessageToSend(
					"GameChat_PrivateMessaging_CannotWhisperToSelf",
					"You cannot whisper to yourself."
				),
				p2,
				v
			)
		elseif v3 == DisplayNameHelpers.CommandErrorCodes.NoMatches then
			local formattedMessage = ChatLocalization:FormatMessageToSend(
				"GameChat_MuteSpeaker_SpeakerDoesNotExist",
				string.format("Speaker '%s' does not exist.", tostring(text2)),
				"RBX_NAME",
				tostring(userName)
			)
			speaker:SendSystemMessage(formattedMessage, p2, v)
		elseif v3 == DisplayNameHelpers.CommandErrorCodes.MultipleMatches then
			local users = DisplayNameHelpers.getUsersWithDisplayNameString(text2, p)
			speaker:SendSystemMessage(
				ChatLocalization:FormatMessageToSend(
					"InGame.Chat.Response.DisplayNameMultipleMatches",
					"Warning: The following users have this display name: "
				),
				p2,
				v
			)

			speaker:SendSystemMessage(users, p2, v)
		elseif speaker2 then
			local channel = object:GetChannel(GetWhisperChannelId(userName)) -- inferred equivalent call

			if channel then
				if not CanCommunicate(speaker, speaker2) then
					speaker:SendSystemMessage(
						ChatLocalization:FormatMessageToSend(
							"GameChat_PrivateMessaging_CannotChat",
							"You are not able to chat with this player."
						),
						p2,
						v
					)
					return
				end

				if not speaker:IsInChannel(channel.Name) then
					speaker:JoinChannel(channel.Name)
				end

				if text3 and string.len(text3) > 0 then
					speaker:SayMessage(text3, channel.Name)
				end

				speaker:SetMainChannel(channel.Name)
			else
				local formattedMessage = ChatLocalization:FormatMessageToSend(
					"GameChat_MuteSpeaker_SpeakerDoesNotExist",
					string.format("Speaker '%s' does not exist.", tostring(text2)),
					"RBX_NAME",
					tostring(userName)
				)
				speaker:SendSystemMessage(formattedMessage, p2, v)
			end
		end
	end

	local function WhisperCommandsFunction(p, text, p2)
		local flag = false

		if string.sub(text, 1, 3):lower() == "/w " then
			DoWhisperCommand(p, string.sub(text, 4), p2)
			flag = true
		elseif string.sub(text, 1, 9):lower() == "/whisper " then
			DoWhisperCommand(p, string.sub(text, 10), p2)
			flag = true
		end

		return flag
	end

	local function PrivateMessageReplicationFunction(p, p2, text): boolean
		local speaker = object:GetSpeaker(p)
		local extraData = speaker.ExtraData
		speaker:SendMessage(p2, text, p, extraData)

		local speaker2 = object:GetSpeaker(string.sub(text, 4))
		local whisperChannelId = GetWhisperChannelId(p) -- inferred equivalent call
		if speaker2 then
			if not speaker2:IsInChannel(whisperChannelId) then
				speaker2:JoinChannel(whisperChannelId)
			end
			speaker2:SendMessage(p2, whisperChannelId, p, extraData)
		end

		return true
	end

	local function PrivateMessageAddTypeFunction(_, p, _)
		if ChatConstants.MessageTypeWhisper then
			p.MessageType = ChatConstants.MessageTypeWhisper
		end
	end

	object:RegisterProcessCommandsFunction("whisper_commands", WhisperCommandsFunction, ChatConstants.StandardPriority)

	local function GetWhisperChanneNameColor() -- 1 equivalent call inferred from this helper
		if ChatSettings.WhisperChannelNameColor then
			return ChatSettings.WhisperChannelNameColor
		end
		return Color3.fromRGB(102, 14, 102)
	end

	object.SpeakerAdded:connect(function(p)
		local speaker = object:GetSpeaker(p)

		local v
		if ChatSettings.PlayerDisplayNamesEnabled and speaker:GetPlayer() then
			v = speaker:GetNameForDisplay() .. "(@" .. p .. ")"
		else
			v = p
		end

		local whisperChannelId = GetWhisperChannelId(p) -- inferred equivalent call
		if object:GetChannel(whisperChannelId) then
			object:RemoveChannel(whisperChannelId)
		end

		local channel = object:AddChannel(whisperChannelId)
		channel.Joinable = false
		channel.Leavable = true
		channel.AutoJoin = false
		channel.Private = true

		channel.WelcomeMessage = ChatLocalization:FormatMessageToSend(
			"GameChat_PrivateMessaging_NowChattingWith",
			"You are now privately chatting with " .. v .. ".",
			"RBX_NAME",
			tostring(v)
		)
		channel.ChannelNameColor = GetWhisperChanneNameColor() -- inferred equivalent call

		channel:RegisterProcessCommandsFunction(
			"replication_function",
			PrivateMessageReplicationFunction,
			ChatConstants.LowPriority
		)
		channel:RegisterFilterMessageFunction("message_type_function", PrivateMessageAddTypeFunction)
	end)

	object.SpeakerRemoved:connect(function(p)
		local whisperChannelId = GetWhisperChannelId(p) -- inferred equivalent call
		if object:GetChannel(whisperChannelId) then
			object:RemoveChannel(whisperChannelId)
		end
	end)
end

return Run