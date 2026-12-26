local ChromeShared = script:FindFirstAncestor("ChromeShared")

local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)
local ChromeUtils = require(ChromeShared.Service.ChromeUtils)

return function(event, callback)
	if not event then
		warn("observableValue undefined")
		return nil
	end

	local state, setState = React.useState(callback(event:get()))
	React.useEffect(function()
		local connection = event:connect(function()
			setState(callback(event:get()))
		end)

		local result = callback(event:get())
		if state ~= result then
			setState(result)
		end

		return function()
			connection:disconnect()
		end
	end, { event })

	return state
end