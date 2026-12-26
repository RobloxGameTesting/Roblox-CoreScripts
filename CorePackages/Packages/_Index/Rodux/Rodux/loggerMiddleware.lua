-- 2 of 2 functions are the same as in rodux 4.0.0-rc.0 (Roblox/rodux, Apache-2.0) and take their names from there

local prettyPrint = require(script.Parent.prettyPrint)
local loggerMiddleware = { outputFunction = print }

function loggerMiddleware.middleware(nextDispatch, store)
	return function(action)
		local result = nextDispatch(action)

		loggerMiddleware.outputFunction(("Action dispatched: %s\nState changed to: %s"):format(
			prettyPrint(action),
			prettyPrint(store:getState())
		))

		return result
	end
end

return loggerMiddleware