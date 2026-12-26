local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)

return function(event)
	local state, setState = React.useState(event:getIsLarge())

	React.useEffect(function()
		local connection = event:connect(function()
			setState(event:getIsLarge())
		end)

		if state ~= event:getIsLarge() then
			setState(event:getIsLarge())
		end

		return function()
			connection:disconnect()
		end
	end, { event })

	return state
end