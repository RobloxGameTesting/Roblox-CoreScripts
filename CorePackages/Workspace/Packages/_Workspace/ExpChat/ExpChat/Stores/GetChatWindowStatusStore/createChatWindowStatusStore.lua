local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Signals = require(parent.Signals)
local createSignal = Signals.createSignal

local FFlagExpChatWindowStatusEventFixes = require(ExpChat.Flags.FFlagExpChatWindowStatusEventFixes)

return function()
	local signal, setBackgroundTimerStarted = createSignal(0)
	local signal2, setTextTimerStarted = createSignal(0)
	local signal3, setOpenTimerStarted = createSignal(0)
	local signal4, setClosedTimerStarted = createSignal(0)
	local signal5, setPreviousChatWindowStateTimerExpired = createSignal(0)

	local signal6, setCurrentChatWindowState = createSignal("unknown")
	local signal7, setPreviousChatWindowState = createSignal("unknown")
	local v = 0
	local v2 = 0
	local v3 = 0
	local v4 = 0

	local signal8, setDurationUpdates = createSignal({
		openDuration = 0,
		closedDuration = 0,
		textIdleDuration = 0,
		backgroundIdleDuration = 0,
	})
	local v5

	local function getStateStartTime(kind: string) -- 1 equivalent call inferred from this helper
		if kind == "open" then
			return signal3(false)
		elseif kind == "closed" then
			return signal4(false)
		elseif kind == "textIdle" then
			return signal2(false)
		elseif kind == "backgroundIdle" then
			return signal(false)
		end
		return 0
	end

	local function addDurationDelta(kind: string, p: number) -- 2 equivalent calls inferred from this helper
		if kind == "unknown" then
			return
		end
		local difference = p - getStateStartTime(kind) -- inferred equivalent call
		if difference <= 0 then
			return
		end

		setDurationUpdates(function(data)
			if kind == "open" then
				return {
					openDuration = data.openDuration + difference,
					closedDuration = data.closedDuration,
					textIdleDuration = data.textIdleDuration,
					backgroundIdleDuration = data.backgroundIdleDuration,
				}
			elseif kind == "closed" then
				return {
					openDuration = data.openDuration,
					closedDuration = data.closedDuration + difference,
					textIdleDuration = data.textIdleDuration,
					backgroundIdleDuration = data.backgroundIdleDuration,
				}
			elseif kind == "textIdle" then
				return {
					openDuration = data.openDuration,
					closedDuration = data.closedDuration,
					textIdleDuration = data.textIdleDuration + difference,
					backgroundIdleDuration = data.backgroundIdleDuration,
				}
			elseif kind == "backgroundIdle" then
				return {
					openDuration = data.openDuration,
					closedDuration = data.closedDuration,
					textIdleDuration = data.textIdleDuration,
					backgroundIdleDuration = data.backgroundIdleDuration + difference,
				}
			end
			return data
		end)
	end

	local effect = Signals.createEffect(function(p)
		local result = signal(p)
		local result2 = signal2(p)
		local result3 = signal3(p)
		local result4 = signal4(p)
		setPreviousChatWindowState(signal6(false))

		if result3 > result4 and result2 < result3 and result < result3 then
			setCurrentChatWindowState("open")
			setPreviousChatWindowStateTimerExpired(result3)
		elseif result2 < result4 and result < result4 then
			setCurrentChatWindowState("closed")
			setPreviousChatWindowStateTimerExpired(result4)
		elseif result < result2 then
			setCurrentChatWindowState("textIdle")
			setPreviousChatWindowStateTimerExpired(result2)
		elseif result > 0 then
			setCurrentChatWindowState("backgroundIdle")
			setPreviousChatWindowStateTimerExpired(result)
		else
			setCurrentChatWindowState("unknown")
		end
	end)

	local effect2 = Signals.createEffect(function(p)
		local result = signal7(p)
		local result2 = signal5(p)
		if FFlagExpChatWindowStatusEventFixes then
			addDurationDelta(result, result2) -- inferred equivalent call
			return
		end

		if result == "open" then
			v = result2 - signal3(p)
		elseif result == "closed" then
			v2 = result2 - signal4(p)
		elseif result == "textIdle" then
			v3 = result2 - signal2(p)
		elseif result == "backgroundIdle" then
			v4 = result2 - signal(p)
		end
		setDurationUpdates(function(data)
			return {
				openDuration = data.openDuration + v,
				closedDuration = data.closedDuration + v2,
				textIdleDuration = data.textIdleDuration + v3,
				backgroundIdleDuration = data.backgroundIdleDuration + v4,
			}
		end)
	end)

	local function flushFinalDuration(seconds: number?)
		if v5 then
			return v5, false
		end

		local result = signal6(false)
		if result == "unknown" then
			return signal8(false), false
		end

		addDurationDelta(result, seconds or os.clock()) -- inferred equivalent call

		local result2 = signal8(false)
		v5 = result2
		return result2, true
	end

	return {
		getBackgroundTimerStarted = signal,
		getTextTimerStarted = signal2,
		getOpenTimerStarted = signal3,
		getClosedTimerStarted = signal4,
		getPreviousChatWindowStateTimerExpired = signal5,
		getCurrentChatWindowState = signal6,
		getPreviousChatWindowState = signal7,
		getDurationUpdates = signal8,
		setBackgroundTimerStarted = setBackgroundTimerStarted,
		setTextTimerStarted = setTextTimerStarted,
		setOpenTimerStarted = setOpenTimerStarted,
		setClosedTimerStarted = setClosedTimerStarted,
		setPreviousChatWindowStateTimerExpired = setPreviousChatWindowStateTimerExpired,
		setCurrentChatWindowState = setCurrentChatWindowState,
		setPreviousChatWindowState = setPreviousChatWindowState,
		setDurationUpdates = setDurationUpdates,
		flushFinalDuration = flushFinalDuration,
		newStateEffect = effect,
		changingWindowStateEffect = effect2,
	}
end