local ChromeShared = script:FindFirstAncestor("ChromeShared")

local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)
local ChromeUtils = require(ChromeShared.Service.ChromeUtils)

return function(event, callback)
	if not event then
		warn("observableValue undefined")
		return React.useBinding(nil)
	end

	local fn = callback or function(p)
		return p
	end

	local state, setState = React.useBinding(fn(event:get()))

	React.useEffect(function()
		local connection = event:connect(function()
			setState(fn(event:get()))
		end)

		setState(fn(event:get()))

		return function()
			connection:disconnect()
		end
	end, { event })

	return state
end