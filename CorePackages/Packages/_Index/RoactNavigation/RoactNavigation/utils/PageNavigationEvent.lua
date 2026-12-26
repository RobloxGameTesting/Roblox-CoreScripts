-- 4 of 4 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local invariant = require(script.Parent.invariant)

local PageNavigationEvent = {}
PageNavigationEvent.__index = PageNavigationEvent

function PageNavigationEvent.new(pageName, event)
	invariant(type(pageName) == "string", "pageName should be string")
	invariant(typeof(event) == "userdata", "event should be RoactNavigation.Event")
	local self = {
		event = event,
		pageName = pageName,
	}

	setmetatable(self, PageNavigationEvent)

	return self
end

function PageNavigationEvent.isPageNavigationEvent(anotherPageNavigationEvent): boolean
	return getmetatable(anotherPageNavigationEvent).__index == PageNavigationEvent
end

function PageNavigationEvent.__tostring(pageNavigationEvent): string
	return string.format("%-15s - %s", tostring(pageNavigationEvent.event), pageNavigationEvent.pageName)
end

function PageNavigationEvent:equalTo(anotherPageNavigationEvent): boolean
	invariant(PageNavigationEvent.isPageNavigationEvent(anotherPageNavigationEvent), "should be PageNavigationEvent")
	return self.pageName == anotherPageNavigationEvent.pageName and self.event == anotherPageNavigationEvent.event
end

return PageNavigationEvent