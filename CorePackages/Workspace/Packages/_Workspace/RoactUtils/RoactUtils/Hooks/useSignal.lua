local RoactUtils = script:FindFirstAncestor("RoactUtils")
local parent = RoactUtils.Parent
local React = require(parent.React)

local AppCommonLib = require(parent.AppCommonLib)

local function useSignal(event, callback)
	React.useEffect(function()
		if not event then
			return
		end
		assert(event ~= nil, "signal is not nil")

		local connection = event:connect(callback)
		return function()
			connection:disconnect()
		end
	end, { event, callback })
end

return useSignal