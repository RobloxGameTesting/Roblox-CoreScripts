local Chat = game:GetService("Chat")
local RunService = game:GetService("RunService")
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

local disallowedWhiteSpace = { "\n", "\r", "\t", "\11", "\f" }

if ChatSettings.DisallowedWhiteSpace then
	disallowedWhiteSpace = ChatSettings.DisallowedWhiteSpace
end

local function isMessageValidServer(text): boolean
	if text:len() > ChatSettings.MaximumMessageLength * 6 then
		return false
	end

	if utf8.len(text) == nil then
		return false
	end

	if utf8.len(utf8.nfcnormalize(text)) > ChatSettings.MaximumMessageLength then
		return false
	end

	return true
end

local function CanUserChat(player) -- 1 equivalent call inferred from this helper
	if RunService:IsStudio() then
		return true
	end
	local success, result = pcall(function()
		return Chat:CanUserChatAsync(player.UserId)
	end)
	return success and result
end

local function Run(object)
	local function ValidateChatFunction(p, text, p2): boolean
		local speaker = object:GetSpeaker(p)
		local player = speaker:GetPlayer()
		if not speaker then return false end
		if not player then return false end

		if not RunService:IsStudio() and player.UserId < 1 then
			return true
		elseif not CanUserChat(player) then -- inferred equivalent call
			speaker:SendSystemMessage(ChatLocalization:FormatMessageToSend(
				"GameChat_ChatMessageValidator_SettingsError",
				"Your chat settings prevent you from sending messages."
			), p2)
			return true
		end

		if not isMessageValidServer(text) then
			local formattedMessage = ChatLocalization:FormatMessageToSend(
				"GameChat_ChatMessageValidator_MaxLengthError",
				"Your message exceeds the maximum message length."
			)
			speaker:SendSystemMessage(formattedMessage, p2)
			return true
		end

		for _, v in pairs(disallowedWhiteSpace) do
			if text:find(v) then
				speaker:SendSystemMessage(ChatLocalization:FormatMessageToSend(
					"GameChat_ChatMessageValidator_WhitespaceError",
					"Your message contains whitespace that is not allowed."
				), p2)
				return true
			end
		end

		return false
	end

	object:RegisterProcessCommandsFunction("message_validation", ValidateChatFunction, ChatConstants.VeryHighPriority)
end

return Run