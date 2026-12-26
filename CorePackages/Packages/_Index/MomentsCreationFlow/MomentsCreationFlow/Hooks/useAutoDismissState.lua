local MomentsCreationFlow = script:FindFirstAncestor("MomentsCreationFlow")
local parent = MomentsCreationFlow.Parent

local React = require(parent.React)

local useCallback = React.useCallback
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState

local function useAutoDismissState(flag: boolean?, value: number?)
	local ref = useRef(nil)
	local state, setState = useState(flag or true)

	local callback = useCallback(function()
		if ref.current then
			task.cancel(ref.current)
		end

		setState(true)
		ref.current = task.delay(value or 5, function()
			setState(false)
		end)
	end, { value, state })

	useEffect(function()
		callback()

		return function()
			if ref.current then
				task.cancel(ref.current)
				ref.current = nil
			end
		end
	end, { value })

	return state, callback
end

return useAutoDismissState