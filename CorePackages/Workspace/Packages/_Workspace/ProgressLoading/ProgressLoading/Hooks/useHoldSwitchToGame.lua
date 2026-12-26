local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local PregameSwitchBlockers = require(ProgressLoading.Stores.PregameSwitchBlockers)
local PregameSwitchHoldTelemetry = require(ProgressLoading.PregameSwitchHoldTelemetry)

local function useHoldSwitchToGame(flag: boolean, p)
	local signalState = SignalsReact.useSignalState(PregameSwitchBlockers.getIsBlocked)

	local ref = React.useRef(false)
	ref.current = not flag or signalState
	local v = flag and signalState and p ~= nil

	React.useEffect(function()
		if not v then
			return
		end
		local v2 = p
		v2:SetSwitchToGameHeld(true)
		local startTime = os.clock()
		PregameSwitchHoldTelemetry.logHoldStarted()

		return function()
			v2:SetSwitchToGameHeld(false)
			PregameSwitchHoldTelemetry.logHoldEnded(
				ref.current and "screen_hidden" or "released",
				math.floor((os.clock() - startTime) * 1000)
			)
		end
	end, { v, p })

	React.useEffect(function()
		if not flag then
			return
		end
		return PregameSwitchBlockers.clear
	end, { flag })
end

return useHoldSwitchToGame