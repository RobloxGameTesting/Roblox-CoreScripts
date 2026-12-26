local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)

local function scheduleCancellableDelay(duration: number, callback) -- 2 equivalent calls inferred from this helper
	local flag = false
	local flag2 = false
	local thread = task.delay(duration, function()
		if not flag then
			flag2 = true
			callback()
		end
	end)

	return function()
		flag = true
		if not flag2 then
			task.cancel(thread)
		end
	end
end

local function useInExpConfigLoadingSkeleton(current: boolean, current2: boolean): boolean
	local state, setState = React.useState("idle")
	local ref = React.useRef(current)
	local ref2 = React.useRef(current2)
	ref.current = current
	ref2.current = current2

	React.useEffect(function()
		if not current then
			setState("idle")
		elseif current2 then
			if state == "idle" then
				setState("waiting")
			end
		elseif state == "waiting" or state == "visible" then
			setState("idle")
		end
	end, { current, current2, state })

	React.useEffect(function()
		if state == "waiting" then
			return scheduleCancellableDelay(0.35, function() -- inferred equivalent call
				if ref.current and ref2.current then
					setState("minimum")
				else
					setState("idle")
				end
			end)
		elseif state == "minimum" then
			return scheduleCancellableDelay(0.5, function() -- inferred equivalent call
				if ref.current and ref2.current then
					setState("visible")
				else
					setState("idle")
				end
			end)
		end

		return nil
	end, { state })

	return current and (state == "minimum" or state == "visible")
end

return {
	useInExpConfigLoadingSkeleton = useInExpConfigLoadingSkeleton,
	CONFIG_LOADING_DELAY_SECONDS = 0.35,
	CONFIG_LOADING_MINIMUM_DISPLAY_SECONDS = 0.5,
}