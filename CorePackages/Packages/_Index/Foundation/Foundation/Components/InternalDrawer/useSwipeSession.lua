local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local React = require(parent.React)

local gestureInput = require(script.Parent.gestureInput)

local function useSwipeSession(current, callback, data, flag: boolean)
	local ref = React.useRef(current)
	ref.current = current
	local result = React.useState(function()
		return callback(ref)
	end)

	React.useEffect(function()
		if not flag then
			return
		end

		local fn = gestureInput.connectPointer({
			onBegan = function(input)
				return data.onInputBegan(result, input)
			end,
			onChanged = function(p)
				data.onInputChanged(result, p)
			end,
			onEnded = function(input)
				return data.onInputEnded(result, input)
			end,
		})

		return function()
			fn()
			data.reset(result)
		end
	end, { flag })
end

return useSwipeSession