local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local MomentsCommon = require(parent.MomentsCommon)

local FeedTypes = require(script.Parent.FeedTypes)
local swipeLatencyMachine = require(script.Parent.swipeLatencyMachine)

local Analytics = MomentsCommon.Analytics

local captureTypes = {
	video = "video",
	screenshot = "screenshot",
	unknown = "unknown",
}

local defineFastInt = game:DefineFastInt("MomentsSwipeLatencyCapMs", 15000)

local function fireSwipeLatency(mediaWaitMs: number, totalLatencyMs: number, p)
	Analytics.fireAnalyticsEvent(Analytics.EventNames.MomentsSwipeLatency, {
		mediaWaitMs = tostring(mediaWaitMs),
		totalLatencyMs = tostring(totalLatencyMs),
		captureType = captureTypes[p.captureType] or "unknown",
	})
end

local function useSwipeLatency(data)
	local getIsSettled = data.getIsSettled
	local getHasPresentedFrame = data.getHasPresentedFrame
	local getTargetHasPresentedFrame = data.getTargetHasPresentedFrame
	local getCaptureType = data.getCaptureType

	local ref = React.useRef(data.onMeasurement or fireSwipeLatency)
	ref.current = data.onMeasurement or fireSwipeLatency

	local result = React.useMemo(function()
		local now = data.now or function(): number
			return os.clock() * 1000
		end
		return swipeLatencyMachine({
			now = now,
			capMs = data.capMs or defineFastInt,
			onMeasurement = function(p, p2, p3)
				ref.current(p, p2, p3)
			end,
		})
	end, {})

	local callback = React.useCallback(function(_: number, _: number, p)
		result.start(getIsSettled(false), getTargetHasPresentedFrame(p), {
			captureType = getCaptureType(p),
		})
	end, { result, getIsSettled, getTargetHasPresentedFrame, getCaptureType })

	React.useEffect(
		function()
			local effect = Signals.createEffect(function(p)
				result.update(getIsSettled(p), getHasPresentedFrame(p))
			end)
			return effect
		end,
		{
			getIsSettled,
			getHasPresentedFrame,
			result,
		}
	)

	return callback
end

return useSwipeLatency