local RunService = game:GetService("RunService")

local DictationCore = script:FindFirstAncestor("DictationCore")
local parent = DictationCore.Parent

local React = require(parent.React)

local function advanceClock(seconds: number, p: number, intervalSec: number) -- 1 equivalent call inferred from this helper
	seconds += p
	if intervalSec <= 0 then
		return 0, seconds
	end
	local rounded = math.floor(seconds / intervalSec)
	return rounded, seconds - rounded * intervalSec
end

local function useTickClock(data)
	local ref = React.useRef(data.onTick)
	ref.current = data.onTick

	local ref2 = React.useRef(data.onFrame)
	ref2.current = data.onFrame

	local intervalSec = data.intervalSec
	local enabled = data.enabled
	local testHeartbeat = data.testHeartbeat or RunService.Heartbeat

	React.useEffect(function()
		if not enabled then
			return
		end

		local v = 0
		local connection = testHeartbeat:Connect(function(p: number)
			local count, v2 = advanceClock(v, p, intervalSec) -- inferred equivalent call
			v = v2

			for _ = 1, count do
				ref.current()
			end

			local v3 = if intervalSec > 0 then v / intervalSec else 0
			ref2.current(v3)
		end)

		return function()
			connection:Disconnect()
		end
	end, { enabled, intervalSec, testHeartbeat })
end

return {
	useTickClock = useTickClock,
	advanceClock = advanceClock,
}