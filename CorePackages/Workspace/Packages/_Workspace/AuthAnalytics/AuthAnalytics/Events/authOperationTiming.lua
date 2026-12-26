local AuthAnalytics = script:FindFirstAncestor("AuthAnalytics")
local checkAndSendEvent = require(AuthAnalytics.Utils.checkAndSendEvent)

return function(p: string, elapsedTime: number, state: string)
	local v = {
		elapsedTime = elapsedTime,
		state = state,
	}

	checkAndSendEvent(p, "authOperationTiming", v)
end