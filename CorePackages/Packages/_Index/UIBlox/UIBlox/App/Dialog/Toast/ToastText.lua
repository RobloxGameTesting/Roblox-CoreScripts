local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local Roact = require(parent5.Roact)
local t = require(parent5.t)

local validateFontInfo = require(parent4.Core.Style.Validator.validateFontInfo)
local validateColorInfo = require(parent4.Core.Style.Validator.validateColorInfo)
local GenericTextLabel = require(parent4.Core.Text.GenericTextLabel.GenericTextLabel)

local ToastText = Roact.PureComponent:extend("ToastText")

ToastText.validateProps = t.interface({
	colorStyle = validateColorInfo,
	fontStyle = validateFontInfo,
	Size = t.UDim2,
	Text = t.string,

	AnchorPoint = t.optional(t.Vector2),

	fluidSizing = t.optional(t.boolean),
	LayoutOrder = t.optional(t.integer),

	maxSize = t.optional(t.Vector2),
	Position = t.optional(t.UDim2),
	TextTruncate = t.optional(t.EnumItem),
	TextXAlignment = t.optional(t.EnumItem),
	TextYAlignment = t.optional(t.EnumItem),
})

ToastText.defaultProps = {
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Center,
}

function ToastText:render()
	return Roact.createElement(GenericTextLabel, self.props)
end

return ToastText