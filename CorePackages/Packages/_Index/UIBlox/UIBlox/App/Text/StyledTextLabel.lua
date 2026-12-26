local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local GenericTextLabel = require(parent3.Core.Text.GenericTextLabel.GenericTextLabel)
local validateFontInfo = require(parent3.Core.Style.Validator.validateFontInfo)
local validateColorInfo = require(parent3.Core.Style.Validator.validateColorInfo)
local validateColorToken = require(parent3.Core.Style.Validator.validateColorToken)
local validateTypographyInfo = require(parent3.Core.Style.Validator.validateTypographyInfo)

local Roact = require(parent4.Roact)
local t = require(parent4.t)

local StyledTextLabel = Roact.PureComponent:extend("StyledTextLabel")

StyledTextLabel.validateProps = t.strictInterface({
	text = t.string,

	fontStyle = t.union(validateFontInfo, validateTypographyInfo),

	colorStyle = t.union(validateColorInfo, validateColorToken),

	textTruncate = t.optional(t.EnumItem),

	textWrapped = t.optional(t.boolean),

	textXAlignment = t.optional(t.EnumItem),

	textYAlignment = t.optional(t.EnumItem),

	size = t.optional(t.UDim2),

	maxSize = t.optional(t.Vector2),

	richText = t.optional(t.boolean),

	layoutOrder = t.optional(t.number),

	fluidSizing = t.optional(t.boolean),

	automaticSize = t.optional(t.EnumItem),
	lineHeight = t.optional(t.number),
	clipsDescendants = t.optional(t.boolean),
	onAbsoluteSizeChange = t.optional(t.callback),
	openTypeFeatures = t.optional(t.string),
})

StyledTextLabel.defaultProps = {
	textXAlignment = Enum.TextXAlignment.Left,
	textYAlignment = Enum.TextYAlignment.Center,
	richText = true,
	fluidSizing = true,
	automaticSize = Enum.AutomaticSize.None,
	lineHeight = 1.4,
	clipsDescendants = false,
	openTypeFeatures = nil,
}

function StyledTextLabel:render()
	return Roact.createElement(GenericTextLabel, {
		maxSize = self.props.maxSize,
		fontStyle = self.props.fontStyle,
		colorStyle = self.props.colorStyle,
		fluidSizing = self.props.fluidSizing,

		Size = self.props.size,
		Text = self.props.text,
		TextXAlignment = self.props.textXAlignment,
		TextYAlignment = self.props.textYAlignment,
		TextTruncate = self.props.textTruncate,
		TextWrapped = self.props.textWrapped,
		LayoutOrder = self.props.layoutOrder,
		RichText = self.props.richText,
		AutomaticSize = self.props.automaticSize,
		LineHeight = self.props.lineHeight,
		ClipsDescendants = self.props.clipsDescendants,
		openTypeFeatures = self.props.openTypeFeatures,
		[Roact.Change.AbsoluteSize] = self.props.onAbsoluteSizeChange,
	})
end

return StyledTextLabel