local ChromeShared = script:FindFirstAncestor("ChromeShared")

local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)
local ChromeUtils = require(ChromeShared.Service.ChromeUtils)

return function(event)
	if not event then
		warn("observableValue undefined")
		return nil
	end

	local state, setState = React.useState(event:get())
	React.useEffect(function()
		local connection = event:connect(function()
			setState(event:get())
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