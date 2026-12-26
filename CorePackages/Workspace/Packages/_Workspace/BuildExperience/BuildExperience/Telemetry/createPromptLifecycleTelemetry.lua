local BuildExperience = script:FindFirstAncestor("BuildExperience")

local FFlagBuildExperiencePromptIsInExperienceTelemetry = require(BuildExperience.Flags.FFlagBuildExperiencePromptIsInExperienceTelemetry)
local FFlagBuildChatPromptAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatPromptAttachmentTelemetry)
local attachmentTelemetry = require(BuildExperience.Telemetry.attachmentTelemetry)
local getAttachmentEventParameters = require(BuildExperience.Telemetry.getAttachmentEventParameters)
local getPromptStartParameters = require(BuildExperience.Telemetry.getPromptStartParameters)
local chatConstants = require(BuildExperience.Chat.chatConstants)
local reportPromptFirstResponseLatency = require(BuildExperience.Telemetry.reportPromptFirstResponseLatency)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)

local _ = {
	FirstResponse = "first_response",
	MidTurn = "mid_turn",
}

local function createPromptLifecycleTelemetry(callback, options)
	local now
	local lastTime
	local firstResponseMs
	local stalled = false
	local isWaitingOnUser = false
	local flag = false
	local thread

	local function cancelStallTimer() -- 2 equivalent calls inferred from this helper
		if thread ~= nil then
			task.cancel(thread)
			thread = nil
		end
	end

	local function getMsSince(p: number?): number -- 3 equivalent calls inferred from this helper
		if p == nil then
			return 0
		end

		return math.max(0, math.round((os.clock() - p) * 1000))
	end

	local function getLifecycleParameters()
		local lifecycleParameters = {
			elapsedMs = tostring(getMsSince(now)), -- inferred equivalent call
			receivedResponse = tostring(firstResponseMs ~= nil),
			stalled = tostring(stalled),
		}

		if firstResponseMs ~= nil then
			lifecycleParameters.firstResponseMs = tostring(firstResponseMs)
		end

		return lifecycleParameters
	end

	local function reportStall(thresholdSeconds: number)
		stalled = true

		local lifecycleParameters = getLifecycleParameters()
		lifecycleParameters.stage = firstResponseMs ~= nil and "mid_turn" or "first_response"

		lifecycleParameters.idleMs = tostring(getMsSince(lastTime)) -- inferred equivalent call
		lifecycleParameters.thresholdSeconds = tostring(thresholdSeconds)
		if FFlagBuildExperiencePromptIsInExperienceTelemetry then
			lifecycleParameters.isInExperience = game.GameId == 0 and "false" or "true"
		end

		sendBuildExperienceEvent("SEND_PROMPT_STALLED", callback(), lifecycleParameters)
	end

	local function scheduleStallCheck(duration: number) -- 2 equivalent calls inferred from this helper
		thread = task.delay(duration, function()
			thread = nil

			if flag or isWaitingOnUser or lastTime == nil then
				return
			end

			local PROMPT_STALL_SECONDS = chatConstants.PROMPT_STALL_SECONDS
			local duration = PROMPT_STALL_SECONDS - (os.clock() - lastTime)
			if duration > 0 then
				scheduleStallCheck(duration)
				return
			end

			reportStall(PROMPT_STALL_SECONDS)
		end)
	end

	local function finish() -- 1 equivalent call inferred from this helper
		flag = true
		cancelStallTimer() -- inferred equivalent call
	end

	local function start()
		if now ~= nil or flag then
			return
		end

		now = os.clock()
		lastTime = now
		if FFlagBuildChatPromptAttachmentTelemetry then
			local result = callback()
			local options2 = options or {}
			sendBuildExperienceEvent("SEND_PROMPT_START", result, getPromptStartParameters(options2, true))
			attachmentTelemetry.get().logSent(result, options2)
		else
			local result = callback()
			local v

			if FFlagBuildExperiencePromptIsInExperienceTelemetry then
				v = { isInExperience = game.GameId == 0 and "false" or "true" }
			else
				v = nil
			end

			sendBuildExperienceEvent("SEND_PROMPT_START", result, v)
		end

		scheduleStallCheck(chatConstants.PROMPT_STALL_SECONDS) -- inferred equivalent call
	end

	local function markActivity(p)
		if now == nil or flag then
			return
		end

		lastTime = os.clock()
		isWaitingOnUser = p.isWaitingOnUser

		if p.hasResponse and firstResponseMs == nil then
			local msSince = getMsSince(now) -- inferred equivalent call
			firstResponseMs = msSince

			reportPromptFirstResponseLatency(msSince, stalled)
		end

		if isWaitingOnUser then
			cancelStallTimer() -- inferred equivalent call
		elseif thread == nil then
			scheduleStallCheck(chatConstants.PROMPT_STALL_SECONDS) -- inferred equivalent call
		end
	end

	local function reportUserStop()
		if now == nil or flag then
			return
		end

		local lifecycleParameters = getLifecycleParameters()
		if FFlagBuildExperiencePromptIsInExperienceTelemetry then
			lifecycleParameters.isInExperience = game.GameId == 0 and "false" or "true"
		end

		sendBuildExperienceEvent("SEND_PROMPT_STOPPED", callback(), lifecycleParameters)
		finish() -- inferred equivalent call
	end

	return {
		start = start,
		markActivity = markActivity,
		reportUserStop = reportUserStop,
		finish = finish,
		getLifecycleParameters = getLifecycleParameters,
	}
end

return createPromptLifecycleTelemetry