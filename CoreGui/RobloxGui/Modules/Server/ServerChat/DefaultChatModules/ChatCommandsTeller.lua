local Chat = game:GetService("Chat")
local ClientChatModules = Chat:WaitForChild("ClientChatModules")
local ChatSettings = require(ClientChatModules:WaitForChild("ChatSettings"))
local ChatConstants = require(ClientChatModules:WaitForChild("ChatConstants"))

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

local function Run(object)
	local function ShowJoinAndLeaveCommands() -- 1 equivalent call inferred from this helper
		if ChatSettings.ShowJoinAndLeaveHelpText ~= nil then
			return ChatSettings.ShowJoinAndLeaveHelpText
		end
		return false
	end

	local function ProcessCommandsFunction(p, text, p2): boolean
		if text:lower() == "/?" or text:lower() == "/help" then
			local speaker = object:GetSpeaker(p)
			speaker:SendSystemMessage(
				ChatLocalization:FormatMessageToSend(
					"GameChat_ChatCommandsTeller_Desc",
					"These are the basic chat commands."
				),
				p2
			)
			if ChatSettings.AllowMeCommand then
				speaker:SendSystemMessage(
					ChatLocalization:FormatMessageToSend(
						"GameChat_ChatCommandsTeller_MeCommand",
						"/me <text> : roleplaying command for doing actions."
					),
					p2
				)
			end
			speaker:SendSystemMessage(
				ChatLocalization:FormatMessageToSend(
					"GameChat_ChatCommandsTeller_SwitchChannelCommand",
					"/c <channel> : switch channel menu tabs."
				),
				p2
			)
			if ShowJoinAndLeaveCommands() then -- inferred equivalent call
				speaker:SendSystemMessage(
					ChatLocalization:FormatMessageToSend(
						"GameChat_ChatCommandsTeller_JoinChannelCommand",
						"/join <channel> or /j <channel> : join channel."
					),
					p2
				)
				speaker:SendSystemMessage(
					ChatLocalization:FormatMessageToSend(
						"GameChat_ChatCommandsTeller_LeaveChannelCommand",
						"/leave <channel> or /l <channel> : leave channel. (leaves current if none specified)"
					),
					p2
				)
			end
			speaker:SendSystemMessage(
				ChatLocalization:FormatMessageToSend(
					"GameChat_ChatCommandsTeller_WhisperCommand",
					"/whisper <speaker> or /w <speaker> : open private message channel with speaker."
				),
				p2
			)
			speaker:SendSystemMessage(
				ChatLocalization:FormatMessageToSend(
					"GameChat_ChatCommandsTeller_MuteCommand",
					"/mute <speaker> : mute a speaker."
				),
				p2
			)
			speaker:SendSystemMessage(
				ChatLocalization:FormatMessageToSend(
					"GameChat_ChatCommandsTeller_UnMuteCommand",
					"/unmute <speaker> : unmute a speaker."
				),
				p2
			)

			local player = speaker:GetPlayer()
			if player and player.Team then
				speaker:SendSystemMessage(
					ChatLocalization:FormatMessageToSend(
						"GameChat_ChatCommandsTeller_TeamCommand",
						"/team <message> or /t <message> : send a team chat to players on your team."
					),
					p2
				)
			end

			return true
		end

		return false
	end

	object:RegisterProcessCommandsFunction(
		"chat_commands_inquiry",
		ProcessCommandsFunction,
		ChatConstants.StandardPriority
	)

	if ChatSettings.GeneralChannelName then
		local channel = object:GetChannel(ChatSettings.GeneralChannelName)
		if channel then
			channel.WelcomeMessage = ChatLocalization:FormatMessageToSend(
				"GameChat_ChatCommandsTeller_AllChannelWelcomeMessage",
				"Chat '/?' or '/help' for a list of chat commands."
			)
		end
	end
end

return Run