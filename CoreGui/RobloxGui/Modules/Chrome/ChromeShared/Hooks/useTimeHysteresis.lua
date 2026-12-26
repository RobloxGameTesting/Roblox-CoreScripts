local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)

return function(current: number, current2: number, current3: number?, value: boolean?, _: number?)
	if not current3 then
		current3 = current2
	end

	local state, setState = React.useState(value or false)
	local state2, setState2 = React.useState(false)
	local ref = React.useRef(value or 0)
	local ref2 = React.useRef(false)

	React.useEffect(function()
		local startTime = tick()
		local thread
		local flag = false

		local function fn(duration, p, current) -- 2 equivalent calls inferred from this helper
			if duration > 0 then
				thread = task.delay(duration, function()
					flag = true
					thread = nil
					ref.current = current
					setState2(p)
				end)
			elseif state2 ~= p then
				flag = true
				setState2(p)
			end
		end

		if state then
			fn(current2 - ref.current, true, current2) -- inferred equivalent call
		else
			fn(ref.current - current, false, current) -- inferred equivalent call
		end

		local state3 = state
		return function()
			if not flag then
				if thread then
					task.cancel(thread)
				end
				if not ref2.current then
					local elapsed = tick() - startTime
					if not state3 then
						elapsed *= -1
					end
					ref.current = math.clamp(ref.current + elapsed, 0, current3)
				end
			end
			ref2.current = false
		end
	end, { state, state2, current, current2, current3 })

	local callback = React.useCallback(function(flag: boolean, current: boolean?)
		ref2.current = current
		if current then
			if flag then
				ref.current = current3
			else
				ref.current = 0
			end
		end
		setState(flag)
	end, { setState })

	return state2, callback
end