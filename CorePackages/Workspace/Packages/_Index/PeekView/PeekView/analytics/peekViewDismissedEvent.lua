local parent = script:FindFirstAncestor("PeekView").Parent

local t = require(parent.t)
local mutedError = require(parent.Loggers).mutedError

local strictInterface = t.strictInterface({
	page = t.string,
	dismissMethod = t.string,
})

local strictInterface2 = t.strictInterface({
	page = t.string,
	dismissMethod = t.string,
	locale = t.optional(t.string),
	universeId = t.string,
	source = t.string,
	index = t.number,
})

local union = t.union(strictInterface, strictInterface2)

local function logEvent(object, p: string, p2)
	local success, result = union(p2)
	if not success then
		mutedError(result)
	end

	object:sendEventDeferred(p, "uiPeekViewDismissed", p2)
end

return {
	dismissMethodEnum = {
		topBarTap = "topBarTap",
		scrimTap = "scrimTap",
		swipe = "swipe",
		handleTap = "handleTap",
	},

	logEvent = logEvent,
}