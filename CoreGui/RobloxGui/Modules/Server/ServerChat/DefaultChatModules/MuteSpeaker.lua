local Chat = game:GetService("Chat")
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

local function Run(object)
	local function GetSpeakerNameFromMessage(text) -- 2 equivalent calls inferred from this helper
		local speakerName = text
		if string.sub(text, 1, 1) == '"' then
			local start = string.find(text, '"', 2)
			if start then
				speakerName = string.sub(text, 2, start - 1)
			end
		else
			local result = string.match(text, "^[^%s]+")
			if result then
				speakerName = result
			end
		end
		return speakerName
	end

	local function DoMuteCommand(p, text, p2)
		local speakerName = GetSpeakerNameFromMessage(text) -- inferred equivalent call
		local speaker = object:GetSpeaker(p)

		if speaker then
			local userName, v2

			if ChatSettings.PlayerDisplayNamesEnabled then
				userName, v2 = DisplayNameHelpers.getUserNameFromChattedName(
					speakerName,
					p,
					speaker:GetNameForDisplay()
				)
			else
				userName, v2 = DisplayNameHelpers.getUserNameFromChattedName(speakerName, p, nil)
			end

			local speaker2 = object:GetSpeaker(userName)

			if v2 == DisplayNameHelpers.CommandErrorCodes.ChattingToSelf then
				speaker:SendSystemMessage(
					ChatLocalization:FormatMessageToSend(
						"GameChat_DoMuteCommand_CannotMuteSelf",
						"You cannot mute yourself."
					),
					p2,
					v
				)
			elseif v2 == DisplayNameHelpers.CommandErrorCodes.NoMatches then
				local formattedMessage = ChatLocalization:FormatMessageToSend(
					"GameChat_MuteSpeaker_SpeakerDoesNotExist",
					string.format("Speaker '%s' does not exist.", tostring(speakerName)),
					"RBX_NAME",
					tostring(userName)
				)
				speaker:SendSystemMessage(formattedMessage, p2, v)
			elseif v2 == DisplayNameHelpers.CommandErrorCodes.MultipleMatches then
				local users = DisplayNameHelpers.getUsersWithDisplayNameString(speakerName, p)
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
				speaker:AddMutedSpeaker(speaker2.Name)

				local currentUserName = userName

				if ChatSettings.PlayerDisplayNamesEnabled then
					currentUserName = speaker2:GetNameForDisplay()
				end

				local formattedMessage = ChatLocalization:FormatMessageToSend(
					"GameChat_ChatMain_SpeakerHasBeenMuted",
					string.format("Speaker '%s' has been muted.", currentUserName),
					"RBX_NAME",
					currentUserName
				)
				speaker:SendSystemMessage(formattedMessage, p2)
			end
		end
	end

	local function DoUnmuteCommand(p, text, p2)
		local speakerName = GetSpeakerNameFromMessage(text) -- inferred equivalent call
		local speaker = object:GetSpeaker(p)

		if speaker then
			local userName, v2

			if ChatSettings.PlayerDisplayNamesEnabled then
				userName, v2 = DisplayNameHelpers.getUserNameFromChattedName(
					speakerName,
					p,
					speaker:GetNameForDisplay()
				)
			else
				userName, v2 = DisplayNameHelpers.getUserNameFromChattedName(speakerName, p, nil)
			end

			local speaker2 = object:GetSpeaker(userName)

			if v2 == DisplayNameHelpers.CommandErrorCodes.ChattingToSelf then
				speaker:SendSystemMessage(
					ChatLocalization:FormatMessageToSend(
						"GameChat_DoMuteCommand_CannotMuteSelf",
						"You cannot mute yourself."
					),
					p2,
					v
				)
				return
			end
			if v2 == DisplayNameHelpers.CommandErrorCodes.NoMatches then
				local formattedMessage = ChatLocalization:FormatMessageToSend(
					"GameChat_MuteSpeaker_SpeakerDoesNotExist",
					string.format("Speaker '%s' does not exist.", tostring(userName)),
					"RBX_NAME",
					tostring(userName)
				)
				speaker:SendSystemMessage(formattedMessage, p2, v)
				return
			end
			if v2 == DisplayNameHelpers.CommandErrorCodes.MultipleMatches then
				local users = DisplayNameHelpers.getUsersWithDisplayNameString(speakerName, p)
				speaker:SendSystemMessage(
					ChatLocalization:FormatMessageToSend(
						"InGame.Chat.Response.DisplayNameMultipleMatches",
						"Warning: The following users have this display name: "
					),
					p2,
					v
				)

				speaker:SendSystemMessage(users, p2, v)
				return
			end
			if speaker2 then
				speaker:RemoveMutedSpeaker(speaker2.Name)
				local currentUserName = userName

				if ChatSettings.PlayerDisplayNamesEnabled then
					currentUserName = speaker2:GetNameForDisplay()
				end

				local formattedMessage = ChatLocalization:FormatMessageToSend(
					"GameChat_ChatMain_SpeakerHasBeenUnMuted",
					string.format("Speaker '%s' has been unmuted.", currentUserName),
					"RBX_NAME",
					currentUserName
				)
				speaker:SendSystemMessage(formattedMessage, p2)
			end
		end
	end

	local function MuteCommandsFunction(p, text, p2)
		local flag = false

		if string.sub(text, 1, 6):lower() == "/mute " then
			DoMuteCommand(p, string.sub(text, 7), p2)
			flag = true
		elseif string.sub(text, 1, 8):lower() == "/unmute " then
			DoUnmuteCommand(p, string.sub(text, 9), p2)
			flag = true
		end
		return flag
	end

	object:RegisterProcessCommandsFunction("mute_commands", MuteCommandsFunction, ChatConstants.StandardPriority)
end

return Run