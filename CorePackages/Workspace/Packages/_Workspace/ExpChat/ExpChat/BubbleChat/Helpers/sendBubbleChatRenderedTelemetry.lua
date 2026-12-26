local ExpChat = script:FindFirstAncestor("ExpChat")
local TextChatService = game:GetService("TextChatService")

local MessageEffect = require(ExpChat.MessageEffects.MessageEffect)

local shouldSendHighFrequencyTelemetry = require(ExpChat.shouldSendHighFrequencyTelemetry)
local getFFlagExpChatUseUpdatedMessageRendered = require(ExpChat.Flags.getFFlagExpChatUseUpdatedMessageRendered)

local fIntExpChatMessageRenderUserThrottlePermyriad = require(ExpChat.Flags.getFIntExpChatMessageRenderUserThrottlePermyriad)()

local EngineFeatureExpChatGlobalChatEngineTelemetryEnabled = require(ExpChat.Flags.EngineFeatureExpChatGlobalChatEngineTelemetryEnabled)

local EngineFeatureTextChatReportEmojiTelemetryEnabled = require(ExpChat.Flags.EngineFeatureTextChatReportEmojiTelemetryEnabled)

local function sendBubbleChatRenderedTelemetry(p, p2)
	if
		not getFFlagExpChatUseUpdatedMessageRendered()
		or not shouldSendHighFrequencyTelemetry(fIntExpChatMessageRenderUserThrottlePermyriad)
	then
		return
	end

	if EngineFeatureExpChatGlobalChatEngineTelemetryEnabled then
		if EngineFeatureTextChatReportEmojiTelemetryEnabled then
			TextChatService:SendExpChatMessageClientRendered(
				p,
				"bubble_chat",
				-1,
				"",
				p2
			)
		else
			TextChatService:SendExpChatMessageClientRendered(p, "bubble_chat", -1)
		end
	else
		TextChatService:SendExpChatMessageClientRendered(p, "bubble_chat")
	end
end

return sendBubbleChatRenderedTelemetry