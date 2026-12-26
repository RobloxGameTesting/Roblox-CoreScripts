local ProfileQRCode = script:FindFirstAncestor("ProfileQRCode")
local parent = ProfileQRCode.Parent
local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)

local DiagActionList = require(script.Parent.DiagActionList)
local fireEventStream = SocialLuaAnalytics.Analytics.FireEvent.fireEventStream
local fireDiagCounter = SocialLuaAnalytics.Analytics.FireEvent.fireDiagCounter
local EventStreamActionList = require(script.Parent.EventStreamActionList)

return function(p)
	local fn = fireEventStream({
		eventStreamImpl = p.analytics.EventStream,
		eventList = EventStreamActionList,
		infoForAllEvents = p.infoForAllEvents,
	})

	local fn2 = fireDiagCounter({
		diagImpl = p.analytics.Diag,
		eventList = DiagActionList,
	})

	return function(key, p)
		if DiagActionList[key] then
			fn2(key)
		end

		return fn(key, p)
	end
end