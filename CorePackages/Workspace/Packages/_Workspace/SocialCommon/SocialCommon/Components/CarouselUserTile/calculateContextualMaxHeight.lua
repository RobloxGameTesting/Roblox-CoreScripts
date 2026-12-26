local SocialCommon = script:FindFirstAncestor("SocialCommon")
local parent = SocialCommon.Parent
local Text = require(parent.AppCommonLib).Text
local Constants = require(script.Parent.Constants)
local UIBlox = require(parent.UIBlox)

return function(data)
	local padding = data and data.nameTopPadding or Constants.NAME_TOP_PADDING
	local padding2 = data and data.contextualTopPadding or Constants.CONTEXTUAL_TOP_PADDING
	local v = data and data.maxLinesNumber or Constants.LINES_MAX

	local font = data.font

	local textHeight = Text.GetTextHeight(
		"",
		font.CaptionHeader.Font,
		font.BaseSize * font.CaptionHeader.RelativeSize,
		10000
	)
	local product = Text.GetTextHeight(
		"",
		font.CaptionBody.Font,
		font.BaseSize * font.CaptionBody.RelativeSize,
		10000
	) * v

	return padding + textHeight + padding2 + product
end