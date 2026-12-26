local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent
local parent6 = parent5.Parent
local Cryo = require(parent6.Cryo)

local StyleTypes = require(parent4.Style.StyleTypes)
local setDefault = require(parent5.Utility.setDefault)
local Constants = require(parent.Constants)
local AspectRatioMode = require(parent.Enum.AspectRatioMode)
local getAspectRatio = require(parent.getAspectRatio)

return function(p, p2, p3: number?, p4: number?, options): UDim
	local joined = Cryo.Dictionary.join(Constants.getDefaultStyleProps(p), options or {})
	local result = setDefault(p4, Constants.DEFAULT_FOOTER_HEIGHT)
	local result2 = setDefault(p3, Constants.DEFAULT_TEXT_LINE_COUNT)
	local result3 = setDefault(p2, AspectRatioMode.Square)
	local topContentPadding = joined.topContentPadding
	local bottomContentPadding = joined.bottomContentPadding
	local contentTitleFont = joined.contentTitleFont
	local contentTitlePadding = joined.contentTitlePadding
	local selectionCursorPadding = joined.selectionCursorPadding
	local sum = selectionCursorPadding.Left + selectionCursorPadding.Right + topContentPadding.Left
		+ topContentPadding.Right

	local rounded = math.floor(result2 * contentTitleFont.RelativeSize * p.Font.BaseSize + contentTitlePadding)
	local sum2 = rounded + result
	local sum3 = topContentPadding.Top + topContentPadding.Bottom
	local sum4 = bottomContentPadding.Top + bottomContentPadding.Bottom
	local sum5 = selectionCursorPadding.Top + selectionCursorPadding.Bottom
	local sum6 = sum3 + sum4 + sum5
	local aspectRatio = getAspectRatio(result3)
	local offset = -1 * sum * aspectRatio + sum2 + sum6
	return UDim.new(aspectRatio, offset)
end