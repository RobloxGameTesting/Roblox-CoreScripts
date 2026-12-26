local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local React = require(parent5.React)
local Cryo = require(parent5.Cryo)

local StyleTypes = require(parent4.App.Style.StyleTypes)
local validateFontInfo = require(parent4.Core.Style.Validator.validateFontInfo)
local validateColorInfo = require(parent4.Core.Style.Validator.validateColorInfo)
local useStyle = require(parent4.Core.Style.useStyle)
local GetTextSize = require(parent4.Core.Text.GetTextSize)
local GetFontFromFontStyle = require(parent4.Core.Text.GetFontFromFontStyle)

local emoji = parent4.Core.Emoji
local Emoji = require(emoji.Emoji)
local EnumEmoji = require(emoji.Enum.Emoji)

local GenericTextLabel = require(parent4.Core.Text.GenericTextLabel.GenericTextLabel)

local v = {
	maxSize = Vector2.new(10000, 10000),
	fluidSizing = false,
}

local function EmojiTextLabel(props)
	props = Cryo.Dictionary.join(v, props)

	local style = useStyle()
	local enumValue = EnumEmoji.isEnumValue(props.emoji)
	local baseSize = style.Font.BaseSize
	local colorStyle = props.colorStyle

	local fontStyle = props.fontStyle
	local font = GetFontFromFontStyle(fontStyle)

	local textSize = if fontStyle.RelativeSize then baseSize * fontStyle.RelativeSize else fontStyle.FontSize

	local maxSize = props.maxSize

	local textSize2 = GetTextSize(props.Text, textSize, font, maxSize)
	local xOffset = math.min(textSize2.X, maxSize.X - textSize)

	local joined = Cryo.Dictionary.join(props, {
		emoji = Cryo.None,
		emojiOnActivated = Cryo.None,
		colorStyle = colorStyle,
		Size = UDim2.fromOffset(xOffset, textSize2.Y),
	})

	return React.createElement(GenericTextLabel, joined, {
		Emoji = enumValue and React.createElement(Emoji, {
			emoji = props.emoji,
			onActivated = props.emojiOnActivated,
			textFont = font,
			textSize = textSize,
			Position = UDim2.fromScale(1, 0),
		}),
	})
end

return EmojiTextLabel