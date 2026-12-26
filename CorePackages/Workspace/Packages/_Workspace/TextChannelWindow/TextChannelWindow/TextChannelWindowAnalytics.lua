local TextChatService = game:GetService("TextChatService")

local TextChannelWindow = script:FindFirstAncestor("TextChannelWindow")
local parent = TextChannelWindow.Parent

local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local LoggingProtocol = require(parent.LoggingProtocol)

local TextChannelWindowAnalytics = {}

function TextChannelWindowAnalytics.getChannelCategory(text: string?): string
	if not text or text == "" then
		return "none"
	end
	if text:match("^RBXGeneral") then
		return "general"
	elseif text:match("^RBXTeam") then
		return "team"
	elseif text:match("^RBXWhisper") then
		return "whisper"
	elseif text:match("^RBXSystem") then
		return "system"
	end
	return "custom"
end

function TextChannelWindowAnalytics.getEnableProtectedChat()
	if game:GetEngineFeature("TextChatServiceProtectedChatEnabled") then
		return TextChatService:IsProtectedChatEnabled()
	end
	return false
end

local emitter = SocialLuaAnalytics.Telemetry.createEmitter({
	shouldUseTelemetryService = true,
	telemetryImpl = LoggingProtocol.default,
	defaultTelemetryConfig = {
		throttlingThousandths = 10000,
		links = "https://roblox.atlassian.net/wiki/spaces/SOCIAL/pages/4918804707",
	},
	getSharedInfo = function()
		return { enableProtectedChat = TextChannelWindowAnalytics.getEnableProtectedChat() }
	end,
})

local function passthroughCounterBackend() -- 3 equivalent calls inferred from this helper
	return {
		type = "RobloxTelemetryCounter",
		format = function(value, p)
			local clone = table.clone(value)
			clone.enable_protected_chat = tostring(p.enableProtectedChat)
			return clone
		end,
	}
end

local telemetry = SocialLuaAnalytics.Telemetry.new({
	name = "TextChannelWindowMount",
	description = "Mount outcome per occurrence. result = success | failed | deferred.",
	lastUpdated = { 26, 7, 7 },
	backendsList = { passthroughCounterBackend() }, -- inferred equivalent call
	throttlingThousandths = game:DefineFastInt("TCWMountCountThrottlePerMyriad", 10000),
})

local telemetry2 = SocialLuaAnalytics.Telemetry.new({
	name = "TextChannelWindowSend",
	description = "Send outcome per occurrence. result = success | failure.",
	lastUpdated = { 26, 7, 7 },
	backendsList = { passthroughCounterBackend() }, -- inferred equivalent call
	throttlingThousandths = game:DefineFastInt("TCWSendCountThrottlePerMyriad", 10000),
})

local telemetry3 = SocialLuaAnalytics.Telemetry.new({
	name = "TextChannelWindowMessageReceived",
	description = "Receive outcome by TextChatMessage.Status.",
	lastUpdated = { 26, 7, 7 },
	backendsList = { passthroughCounterBackend() }, -- inferred equivalent call
	throttlingThousandths = game:DefineFastInt("TCWMessageReceivedCountThrottlePerMyriad", 1000),
})

TextChannelWindowAnalytics.Counters = {
	Mount = telemetry,
	Send = telemetry2,
	MessageReceived = telemetry3,
}

function TextChannelWindowAnalytics.emit(a, b)
	emitter.emit(a, b)
end

local defineFastFlag = game:DefineFastFlag("TextChannelWindowEventStreamEnabled", false)

local defineFastFlag2 = game:DefineFastFlag("TextChannelWindowMessageRenderedEnabled", false)
local defineFastInt = game:DefineFastInt("TextChannelWindowMessageRenderedPermyriad", 0)

function TextChannelWindowAnalytics.getFFlagExpChatTelemetryEnabled()
	return defineFastFlag and game:GetEngineFeature("ExpChatTelemetryEventTrigger")
end

function TextChannelWindowAnalytics.getFFlagExpChatUseUpdatedMessageRendered()
	return defineFastFlag2 and game:GetEngineFeature("ExpChatAddMessageRenderedSurfaceFields")
end

function TextChannelWindowAnalytics.shouldSendMessageRenderedTelemetry(): boolean
	local localPlayer = game:GetService("Players").LocalPlayer
	if not localPlayer then
		return false
	end
	return localPlayer.UserId % 10000 < defineFastInt
end

TextChannelWindowAnalytics.FIntTextChannelWindowScrollThrottleMs = game:DefineFastInt("TextChannelWindowScrollThrottleMs", 400)

local function throttle(callback, callback2) -- 1 equivalent call inferred from this helper
	local thread
	return function()
		if thread then
			return
		end
		callback()
		thread = task.delay(callback2() / 1000, function()
			thread = nil
		end)
	end
end

function TextChannelWindowAnalytics.createOnScrollCallback(value: string?)
	if not TextChannelWindowAnalytics.getFFlagExpChatTelemetryEnabled() then
		return nil
	end
	return throttle(function() -- inferred equivalent call
		TextChatService:SendExpChatWindowScroll("text_channel_window", value or "")
	end, function()
		return TextChannelWindowAnalytics.FIntTextChannelWindowScrollThrottleMs
	end)
end

return TextChannelWindowAnalytics