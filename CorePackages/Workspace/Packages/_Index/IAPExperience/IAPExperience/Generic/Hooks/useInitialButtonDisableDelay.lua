local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent
local React = require(parent2.React)
local Foundation = require(parent2.Foundation)
local useTokens = Foundation.Hooks.useTokens

local function useInitialButtonDisableDelay(flag: boolean?, p: number?)
	local tokens = useTokens()

	local duration = p or tokens.Time.Time_300
	local state, setState = React.useState(true)

	React.useEffect(function()
		local flag = false

		task.delay(duration, function()
			if not flag then
				setState(false)
			end
		end)

		return function()
			flag = true
		end
	end, { duration })

	return flag or state
end

return useInitialButtonDisableDelay