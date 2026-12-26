local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)
local Chrome = require(CorePackages.Workspace.Packages.Chrome)

return function(p)
	if p and p.windowSize then
		local windowSize = p.windowSize

		local state, setState = React.useState(windowSize:get())

		React.useEffect(function()
			local connection = windowSize:connect(function()
				setState(windowSize:get())
			end)

			if state ~= windowSize:get() then
				setState(windowSize:get())
			end

			return function()
				connection:disconnect()
			end
		end, { p.id })

		return state
	end
	warn("windowSize object not found")
	return UDim2.new()
end