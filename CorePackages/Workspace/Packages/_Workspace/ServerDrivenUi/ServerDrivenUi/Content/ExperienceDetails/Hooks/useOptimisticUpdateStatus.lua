local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local function useOptimisticUpdateStatus(callback, callback2)
	local ref = React.useRef(nil)

	React.useEffect(function()
		return function()
			if ref.current then
				ref.current()
			end
		end
	end, {})

	return React.useCallback(function(...)
		if ref.current then
			ref.current()
			ref.current = nil
		end

		local fn = callback(...)

		if fn then
			ref.current = Signals.createEffect(function(p)
				local result = fn(p)
				if result ~= nil then
					callback2(result)
				end
			end)
		end
	end, { callback, callback2 })
end

return useOptimisticUpdateStatus