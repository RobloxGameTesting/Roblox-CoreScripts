local parent = script.Parent.Parent
local dependencies = require(parent.dependencies)
local SocialLuaAnalytics = dependencies.SocialLuaAnalytics

local DiagActionList = require(script.Parent.DiagActionList)
local EventStreamActionList = require(script.Parent.EventStreamActionList)
local createFireEvent = SocialLuaAnalytics.Analytics.FireEvent.createFireEvent

return createFireEvent({
	EventStream = EventStreamActionList,
	Diag = DiagActionList,
})