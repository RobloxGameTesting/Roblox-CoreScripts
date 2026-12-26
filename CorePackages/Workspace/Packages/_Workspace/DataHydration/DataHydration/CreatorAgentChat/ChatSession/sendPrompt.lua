local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local SharedFlags = require(parent.SharedFlags)
local Signals = require(parent.Signals)

local types = require(script.Parent.Parent.types)
local sendConfiguration = require(script.Parent.Parent.sendConfiguration)

local FFlagDataHydrationAccountReset = SharedFlags.FFlagDataHydrationAccountReset
local FFlagBuildExperiencePromptFailureTelemetry = SharedFlags.FFlagBuildExperiencePromptFailureTelemetry
local FFlagBuildExperienceLibrary = SharedFlags.FFlagBuildExperienceLibrary
local FFlagBuildExperienceChatOpenId = SharedFlags.FFlagBuildExperienceChatOpenId

local function createSendPrompt(data)
	local function sendPrompt(data2)
		local sendChatOpenId =
			if FFlagBuildExperienceChatOpenId and data.getSendChatOpenId ~= nil then data.getSendChatOpenId() else nil

		local capture = if FFlagDataHydrationAccountReset and data2.sendConfiguration ~= nil
			then sendConfiguration.capture(data2.sendConfiguration.tier, data2.sendConfiguration.experiment)
			else nil

		local model = if capture ~= nil
			then capture.tier
			elseif FFlagDataHydrationAccountReset then data2.model
			else nil

		if FFlagDataHydrationAccountReset then
			assert(capture == nil or data2.model == nil or data2.model == model, "conflicting model tiers")
			local robloxModel = data2.promptMeta and data2.promptMeta._roblox and data2.promptMeta._roblox.model
			assert(model == nil or robloxModel == nil or robloxModel == model, "conflicting model tiers")
			local experiment = data2.promptMeta and data2.promptMeta._roblox and data2.promptMeta._roblox.experiment
			assert(
				capture == nil or experiment == nil or sendConfiguration.sameExperiment(experiment, capture.experiment),
				"conflicting experiments"
			)
		end

		local result = data.incrementAssistantTurnSequence()

		local signal, fn = Signals.createSignal(nil)
		local signal2, fn2 = Signals.createSignal(nil)

		local done = false
		local done2 = false
		local flag = false
		local flag2 = false
		local flag3 = false
		local currentSessionPrompt
		local fn3
		local effect

		local function fireCompleted(p)
			if done2 then
				return
			end
			if result ~= data.getAssistantTurnSequence() then
				return
			end
			done2 = true
			data.setActiveStop(nil)
			if effect ~= nil then
				effect()
				effect = nil
			end
			if fn3 ~= nil then
				fn3()
				fn3 = nil
			end
			if currentSessionPrompt ~= nil then
				data.noteTurnSequenceIds(currentSessionPrompt)
			end
			if data2.onCompleted ~= nil then
				data2.onCompleted(p)
			end
		end

		local function start()
			if done then
				return
			end
			done = true

			task.spawn(function()
				if flag3 or FFlagDataHydrationAccountReset and data2.isCancelled ~= nil and data2.isCancelled() then
					fireCompleted(nil)
					return
				end

				if not FFlagDataHydrationAccountReset then
					local initialized, errorCode, v = data.ensureInitialized()
					if not initialized then
						fn2({
							stage = "initialize",
							errorCode = errorCode,
							requestFailure = if FFlagBuildExperiencePromptFailureTelemetry then v else nil,
						})

						fireCompleted(nil)
						return
					end
				end

				local casSession, v

				if FFlagDataHydrationAccountReset then
					casSession, v = data.ensureCasSession(
						model,
						data2.isCancelled,
						capture,
						true,
						if FFlagBuildExperienceChatOpenId then sendChatOpenId else nil
					)
				else
					casSession, v = data.ensureCasSession(
						model,
						nil,
						nil,
						nil,
						if FFlagBuildExperienceChatOpenId then sendChatOpenId else nil
					)
				end
				if casSession == nil then
					if not FFlagDataHydrationAccountReset or v ~= nil then
						fn2(v or { stage = "session_new" })
					end
					fireCompleted(nil)
					return
				end

				if
					flag3
					or FFlagDataHydrationAccountReset
						and (
							data2.isCancelled ~= nil and data2.isCancelled()
							or data2.expectedSessionId ~= nil and data2.expectedSessionId ~= casSession
						)
				then
					fireCompleted(nil)
					return
				end

				local sessionPrompt, fn4 = data.sessionPrompt({
					sessionId = casSession,
					prompt = data2.prompt,
					model = model,
					_meta = data2.promptMeta,
				}, capture)
				currentSessionPrompt = sessionPrompt
				fn(sessionPrompt)
				if flag3 then
					sessionPrompt.cancel()
				end

				fn3 = data.startPollingTurnFromHistory(casSession, sessionPrompt, {
					rtnIdleFallbackSeconds = data2.rtnIdleFallbackSeconds,
					rtnSequenceGapFallbackSeconds = data2.rtnSequenceGapFallbackSeconds,
					pollMinIntervalSeconds = data2.pollMinIntervalSeconds,
					pollMaxIntervalSeconds = data2.pollMaxIntervalSeconds,
					afterSequenceId = data.getLatestObservedHistorySequenceId(),
					onDroppedChatMessage = data2.onDroppedChatMessage,
				})

				effect = Signals.createEffect(function(p)
					local state = sessionPrompt.state(p)
					if
						FFlagDataHydrationAccountReset
						and fn4 ~= nil
						and (
							state.status == "streaming"
							or state.status == "succeeded"
							or FFlagBuildExperienceLibrary and sessionPrompt.isAccepted(p) and not state.isDone
						)
					then
						fn4()
						fn4 = nil
					end

					if FFlagBuildExperienceLibrary and data2.onAccepted ~= nil and not flag2 then
						local isStreaming = state.status == "streaming" or state.status == "succeeded"
						local v = sessionPrompt.isAccepted(p) and not state.isDone
						if isStreaming or v then
							flag2 = true
							data2.onAccepted()
						end
					end

					if
						data2.onReceived ~= nil
						and not flag
						and (state.status == "streaming" or state.status == "succeeded")
					then
						flag = true
						data2.onReceived(sessionPrompt.getTurnId())
					end
					if state.isDone then
						fireCompleted(sessionPrompt.state(false))
					end
				end)
			end)
		end

		local function stop()
			if done2 then
				return
			end
			flag3 = true
			if currentSessionPrompt ~= nil then
				currentSessionPrompt.cancel()
			else
				if effect ~= nil then
					effect()
					effect = nil
				end
				if fn3 ~= nil then
					fn3()
					fn3 = nil
				end
				fireCompleted(nil)
			end
		end

		data.setActiveStop(stop)

		return {
			getTurnHandle = signal,
			getSetupError = signal2,
			start = start,
			stop = stop,
		}
	end

	return { sendPrompt = sendPrompt }
end

return { createSendPrompt = createSendPrompt }