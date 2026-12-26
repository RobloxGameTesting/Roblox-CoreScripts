local Constants = require(script.Parent.Constants)
local StyleTypes = require(script.Parent.StyleTypes)

return function(data)
	local padding = data and data.nameTopPadding or Constants.NAME_TOP_PADDING
	local padding2 = data and data.contextualTopPadding or Constants.CONTEXTUAL_TOP_PADDING
	local v = data and data.maxLinesNumber or Constants.LINES_MAX

	local font = data.font
	local product = font.BaseSize * font.CaptionHeader.RelativeSize
	local product2 = font.BaseSize * font.CaptionBody.RelativeSize * v

	return padding + product + padding2 + product2
end