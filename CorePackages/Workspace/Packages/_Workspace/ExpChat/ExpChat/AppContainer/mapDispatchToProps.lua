local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")

local ExpChat = script:FindFirstAncestor("ExpChat")
local GetTransparencyStore = require(ExpChat.Stores.GetTransparencyStore)
local GetMessagesStore = require(ExpChat.Stores.GetMessagesStore)
local runGlobalChatCommand = require(ExpChat.runGlobalChatCommand)
local runVirtualChatCommand = require(ExpChat.runVirtualChatCommand)

local parent = ExpChat.Parent
local Promise = require(parent.Promise)
local List = require(parent.llama).List
local ExpChatShared = require(parent.ExpChatShared)

local Analytics = ExpChatShared.Analytics
local Logger = require(script.Parent.Logger)
local Config = require(ExpChat.Config)
local DictationAnalytics = require(ExpChat.ChatInput.UI.ChatInputBar.Dictation.DictationAnalytics)
local computeEditDistance = require(ExpChat.ChatInput.UI.ChatInputBar.Dictation.computeEditDistance)

local function truncateToCharLimit(text: string): (string, boolean) -- 2 equivalent calls inferred from this helper
	if #text > Config.MessageCharacterLimit then
		return string.sub(text, 1, Config.MessageCharacterLimit), true
	end
	return text, false
end
local Commands = ExpChatShared.Commands
local GlobalCommands = ExpChatShared.GlobalCommands
local autoCastCommand = ExpChatShared.Commands.autoCastCommand
local RBXWhisperCommand = ExpChatShared.Commands.Whisper.RBXWhisperCommand

local ChatInputBarResetTargetChannel = ExpChatShared.Actions.ChatInputBarResetTargetChannel

local SharedFlags = require(parent.SharedFlags)
local FFlagExpChatFixBackspaceNilTargetChannel = ExpChatShared.Flags.FFlagExpChatFixBackspaceNilTargetChannel
local FFlagExpChatDictatedSpeechEnabled = require(ExpChat.Flags.FFlagExpChatDictatedSpeechEnabled)
local defineFastFlag = game:DefineFastFlag("ExpChatUseVirtualCommandRunner", false)
local getFFlagExpChatProtectedChatInternalAPIs = SharedFlags.getFFlagExpChatProtectedChatInternalAPIs
local FFlagExpChatDictation = SharedFlags.FFlagExpChatDictation
local FFlagExpChatDictationGrafanaMetrics = require(ExpChat.Flags.FFlagExpChatDictationGrafanaMetrics)

return function(callback)
	return {
		activateWhisperMode = function(userId: number)
			local player = Players:GetPlayerByUserId(userId)
			local localPlayer = Players.LocalPlayer
			if not player then
				return
			end
			if player == localPlayer then
				return
			end

			assert(localPlayer, "Players.LocalPlayer should be non-nil")

			local name = player.Name
			local list = {
				autoCastCommand(RBXWhisperCommand, localPlayer.UserId, "/w @" .. name),
			}
			Promise.any(list):catch(function(err)
				Logger:debug("Could not send autoCastCommand. Error: {}", err)
			end)
		end,

		onToggleTranslation = function(flag: boolean)
			local messagesStore = GetMessagesStore(false)
			messagesStore.toggleGlobalTranslation(flag)
		end,

		onToggleIndividualTranslation = function(useTranslation: boolean, p: string)
			local v = {
				useTranslation = useTranslation,
				senderUserId = if Players.LocalPlayer then Players.LocalPlayer.UserId else nil,
				localeId = if Players.LocalPlayer then Players.LocalPlayer.LocaleId else nil,
			}

			Analytics.FireClientAnalyticsWithEventName("MessageTranslationToggled", v)

			local messagesStore = GetMessagesStore(false)
			messagesStore.toggleMessageTranslation(useTranslation, p)
		end,

		resetTargetChannel = function(flag: boolean?)
			callback(
				ChatInputBarResetTargetChannel(
					if FFlagExpChatFixBackspaceNilTargetChannel then flag else nil
				)
			)
		end,

		onHovered = function()
			GetTransparencyStore(false).resetAllTransparency()
		end,

		onUnhovered = function()
			GetTransparencyStore(false).resetAllTransparency()
		end,

		onSendChat = function(text: string, data, flag: boolean?, p)
			if string.sub(text, 1, 1) == "/" and runVirtualChatCommand(
				text,
				Players.LocalPlayer and Players.LocalPlayer.UserId or 0,
				Commands.getVirtualLocalEnabledCommands(),
				"RBXGeneral"
			) then
				return
			end

			local chatInputBarConfiguration = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
			local instance = p
			if instance == nil and chatInputBarConfiguration then
				instance = chatInputBarConfiguration.TargetTextChannel
			end

			Logger:debug("onSendChat: {} to {}", text, if instance then instance.Name else "nil")
			if instance then
				Promise.try(function()
					if FFlagExpChatDictatedSpeechEnabled and flag then
						instance:SendDictatedSpeechAsync(text)
					elseif getFFlagExpChatProtectedChatInternalAPIs() then
						instance:SendInternalAsync(text)
					else
						instance:SendAsync(text)
					end

					local count = List.count(instance:GetChildren(), function(textSource)
						return textSource:IsA("TextSource")
					end)

					local dict = {
						channelName = instance.Name,
						senderUserId = if Players.LocalPlayer then Players.LocalPlayer.UserId else nil,
						numParticipants = count,
						isDefaultChannel = Config[instance.Name] and "true" or "false",
					}
					if FFlagExpChatDictation and data then
						dict[DictationAnalytics.Properties.SttMode] = data.mode
						dict[DictationAnalytics.Properties.SttOutcome] = data.outcome
					end

					Analytics.FireClientAnalyticsWithEventName("LuaMessageSent", dict)

					if FFlagExpChatDictation and data then
						local textStt = data.textStt or ""
						local textSent = data.textSent or text
						local v, v2 = truncateToCharLimit(textStt) -- inferred equivalent call
						local v3, v4 = truncateToCharLimit(textSent) -- inferred equivalent call
						DictationAnalytics.fire(DictationAnalytics.Events.MessageSent, {
							[DictationAnalytics.Properties.SttMode] = data.mode,
							[DictationAnalytics.Properties.SttOutcome] = data.outcome,
							[DictationAnalytics.Properties.FinalCharCount] = #textSent,
							[DictationAnalytics.Properties.WasEdited] = textStt ~= textSent,
							[DictationAnalytics.Properties.EditDistance] = computeEditDistance(textStt, textSent),
							[DictationAnalytics.Properties.TextStt] = v,
							[DictationAnalytics.Properties.TextSent] = v3,
							[DictationAnalytics.Properties.TextSttTruncated] = v2,
							[DictationAnalytics.Properties.TextSentTruncated] = v4,
						})
						if FFlagExpChatDictationGrafanaMetrics then
							DictationAnalytics.reportMessageSentCounter(data.mode)
						end
					end
				end):catch(function(err)
					warn(err.error)
				end)
			else
				Logger:warning("TargetTextChannel was nil!")
			end
		end,

		onSendGlobalChat = function(text: string, _, flag: boolean?)
			if string.sub(text, 1, 1) == "/" then
				local userId = Players.LocalPlayer and Players.LocalPlayer.UserId or 0

				local v
				if defineFastFlag then
					v = runVirtualChatCommand(
						text,
						userId,
						GlobalCommands.getGlobalEnabledCommands(),
						"RBXGlobal"
					)
				else
					v = runGlobalChatCommand(text, userId)
				end

				if v then
					return
				end
			end
			Promise.try(function()
				if FFlagExpChatDictatedSpeechEnabled and flag then
					TextChatService:SendDictatedSpeechUniverseChatAsync(text)
				else
					TextChatService:SendUniverseChatMessageAsync(text, "")
				end
			end):catch(function(err)
				warn(err.error)
			end)
		end,
	}
end