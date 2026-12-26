local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Signals = require(parent.Signals)
local SocialCommon = require(parent.SocialCommon)
local createSessionScopedSignal = require(parent.SignalsUtils).createSessionScopedSignal

local FFlagAppChatPerfTracking = require(AppChat.Flags.FFlagAppChatPerfTracking)
local trackChatLanding = require(AppChat.Telemetry.trackChatLanding)

local function createLastEntryPointStore()
	local sessionScopedSignal, fn = createSessionScopedSignal("NotSet")

	local function enteredChatFromEntryPoint(value)
		if FFlagAppChatPerfTracking then
			trackChatLanding(value)
		end

		fn(value or "NotSet")
	end

	local function reset()
		fn("NotSet")
	end

	return {
		getLastEntryPoint = sessionScopedSignal,
		enteredChatFromEntryPoint = enteredChatFromEntryPoint,
		reset = reset,
	}
end

return createLastEntryPointStore