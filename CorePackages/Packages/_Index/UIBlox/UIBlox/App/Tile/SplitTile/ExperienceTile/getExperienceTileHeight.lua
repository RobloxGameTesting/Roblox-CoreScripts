local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local StyleTypes = require(parent4.Style.StyleTypes)
local Constants = require(parent.Constants)
local AspectRatioMode = require(parent.Enum.AspectRatioMode)

local getExperienceTileRelativeHeight = require(parent.getExperienceTileRelativeHeight)

return function(p, p2: number, p3, p4: number?, p5: number?, p6): number
	local experienceTileRelativeHeight = getExperienceTileRelativeHeight(
		p,
		p3,
		p4,
		p5,
		p6
	)
	return math.floor(p2 * experienceTileRelativeHeight.Scale + experienceTileRelativeHeight.Offset)
end