local RoactUtils = script:FindFirstAncestor("RoactUtils")
local parent = RoactUtils.Parent

local React = require(parent.React)
local Promise = require(parent.Promise)

local function useThrottledCallback(current, current2: number)
	local ref = React.useRef(current)
	local ref2 = React.useRef(current2)
	ref.current = current
	ref2.current = current2

	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(0)

	local callback = React.useCallback(function()
		if ref3.current then
			return
		end

		local current = ref2.current or 0
		local sum = ref4.current + current
		local timeLeft = sum - tick()

		local function runCallback() -- 1 equivalent call inferred from this helper
			local current = ref.current
			current()
			ref4.current = tick()
			ref3.current = nil
		end

		if timeLeft > 0 then
			ref3.current = Promise.delay(timeLeft):andThen(runCallback)
		else
			runCallback() -- inferred equivalent call
		end
	end)

	React.useEffect(function()
		return function()
			local current = ref3.current
			if current then
				current:cancel()

				local refCurrent = ref.current
				refCurrent()
			end
		end
	end, {})

	return callback
end

return useThrottledCallback