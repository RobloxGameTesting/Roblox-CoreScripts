local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Signals = require(parent.Signals)

local function readWallClockMs()
	return DateTime.now().UnixTimestampMillis
end

local function useMessageClock(data)
	local ref = React.useRef(data.getNowMs or readWallClockMs)
	ref.current = data.getNowMs or readWallClockMs

	local result = React.useMemo(function()
		local signal, setNow = Signals.createSignal(ref.current())
		return { now = signal, setNow = setNow }
	end, {})

	local enabled = data.enabled ~= false
	local intervalSeconds = data.intervalSeconds or 30

	React.useEffect(function()
		if not enabled then
			return function() end
		end
		result.setNow(ref.current())
		local thread
		local function scheduleNext() -- 1 equivalent call inferred from this helper
			thread = task.delay(intervalSeconds, function()
				thread = nil
				result.setNow(ref.current())
				scheduleNext()
			end)
		end
		scheduleNext() -- inferred equivalent call
		return function()
			if thread ~= nil then
				task.cancel(thread)
				thread = nil
			end
		end
	end, { enabled, intervalSeconds })

	return result.now
end

return useMessageClock