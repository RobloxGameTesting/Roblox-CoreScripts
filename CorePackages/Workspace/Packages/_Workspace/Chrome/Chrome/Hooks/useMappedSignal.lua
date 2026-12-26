local Chrome = script:FindFirstAncestor("Chrome")

local parent = Chrome.Parent
local React = require(parent.React)
local Types = require(Chrome.Common.Types)

return function(event)
	local v = if event ~= nil then event:get() else nil
	local state, setState = React.useState(v)
	React.useEffect(function()
		if event == nil then
			return
		end

		local connection = event:connect(function(p)
			setState(p)
		end)

		if state ~= event:get() then
			setState(event:get())
		end

		return function()
			connection:disconnect()
		end
	end, { event })

	return state
end