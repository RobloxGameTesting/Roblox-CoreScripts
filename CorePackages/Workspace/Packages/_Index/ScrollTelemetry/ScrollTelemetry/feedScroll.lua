local ScrollTelemetry = script:FindFirstAncestor("ScrollTelemetry")
local parent = ScrollTelemetry.Parent
local ArgCheck = require(parent.ArgCheck)
local Cryo = require(parent.Cryo)
local t = require(parent.t)
local mutedError = require(parent.Loggers).mutedError

local strictInterface = t.strictInterface({
	distance = t.number,
	screenSizeX = t.number,
	screenSizeY = t.number,
	scrollAreaSize = t.number,
	scrollDepth = t.optional(t.number),
	startDepth = t.optional(t.number),
	startPos = t.number,
	scrollDuration = t.number,
})

local strictInterface2 = t.strictInterface({
	distance = t.number,
	screenSizeX = t.number,
	screenSizeY = t.number,
	scrollAreaSize = t.number,
	scrollDepth = t.optional(t.number),
	startDepth = t.optional(t.number),
	startPos = t.number,
	scrollDuration = t.number,
	sortPos = t.number,
	gameSetTypeId = t.string,
	gameSetTargetId = t.optional(t.number),
})

return function(object, p, scrollingDirection, p2)
	ArgCheck.isType(p, "string", "eventContext")

	local direction = "unknown"

	local fn
	if scrollingDirection == Enum.ScrollingDirection.Y then
		direction = "vertical"
		fn = strictInterface
	elseif scrollingDirection == Enum.ScrollingDirection.X then
		direction = "horizontal"
		fn = strictInterface2
	elseif scrollingDirection == Enum.ScrollingDirection.XY then
		mutedError(`Direction {scrollingDirection.Name} is an unsupported option for feedScroll event`)
	end

	if fn then
		local success, result = fn(p2)

		if not success then
			mutedError(result)
		end
	else
		mutedError(`Missing interface for unknown direction {scrollingDirection.Name} to type check feedScroll event parameters`)
	end

	p2 = Cryo.Dictionary.join(p2, { direction = direction })

	object:sendEventDeferred(p, "feedScroll", p2)
end