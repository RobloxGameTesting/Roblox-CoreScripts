local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)

local function createControllableThrowingMock()
	local state = { mode = nil, renderCount = 0 }

	local function reset()
		state.mode = nil
		state.renderCount = 0
	end

	local function setMode(mode: string?)
		state.mode = mode
	end

	local function wrap(callback)
		return function(p)
			state.renderCount += 1
			local renderCount = state.renderCount

			local _, setState = React.useState(0)
			React.useEffect(function()
				if state.mode == "afterFirst" and renderCount == 1 then
					setState(1)
				end
			end, { renderCount })

			if state.mode == "always" then
				error("simulated render error (pre-handle)")
			elseif state.mode == "afterFirst" and renderCount > 1 then
				error("simulated render error (post-handle)")
			end

			return callback(p)
		end
	end

	return {
		reset = reset,
		setMode = setMode,
		wrap = wrap,
	}
end

return createControllableThrowingMock