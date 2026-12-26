local RobloxAppHooks = script:FindFirstAncestor("RobloxAppHooks")
local parent = RobloxAppHooks.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local function useSignalsEffect(callback, current, current2)
	local ref = React.useRef(current)
	ref.current = current
	local ref2 = React.useRef(current2)
	ref2.current = current2

	local ref3 = React.useRef(nil)

	React.useEffect(function()
		local function readChange(p)
			local result = callback(p)
			local current = ref3.current
			local refCurrent = ref2.current
			return
				result,
				current ~= nil and (if refCurrent then refCurrent(current.value, result) else current.value == result)
		end

		return Signals.createEffect(function(p)
			local success, result, v = xpcall(readChange, debug.traceback, p)
			if not success then
				task.spawn(error, result, 0)
				return
			end
			if v then
				return
			end
			ref3.current = { value = result }
			local current = ref.current
			task.spawn(function()
				current(result)
			end)
		end)
	end, { callback })
end

return useSignalsEffect