local parent = script.Parent.Parent
local parent2 = parent.Parent

local SocialLuaAnalytics = require(parent2.SocialLuaAnalytics)
local fireDiagCounter = SocialLuaAnalytics.Analytics.FireEvent.fireDiagCounter
local fireEventStream = SocialLuaAnalytics.Analytics.FireEvent.fireEventStream

local EventStreamActionList = require(script.Parent.EventStreamActionList)
local DiagActionList = require(script.Parent.DiagActionList)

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
		if fn2 and DiagActionList[key] then
			fn2(key)
		end

		return fn(key, p)
	end
end