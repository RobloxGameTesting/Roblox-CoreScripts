local forwardErrorToScriptContext = require(script.Parent.forwardErrorToScriptContext)

local function reportMilestoneError(message)
	forwardErrorToScriptContext(debug.traceback(tostring(message), 2))
end

local function tryMilestoneOperation(callback)
	local success = xpcall(callback, reportMilestoneError)
	return success
end

return tryMilestoneOperation