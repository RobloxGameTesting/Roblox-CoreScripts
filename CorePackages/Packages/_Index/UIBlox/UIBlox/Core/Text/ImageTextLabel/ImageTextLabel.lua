local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local Roact = require(parent5.Roact)
local Cryo = require(parent5.Cryo)
local t = require(parent5.t)

local ImageSetComponent = require(parent4.Core.ImageSet.ImageSetComponent)
local GenericTextLabel = require(parent4.Core.Text.GenericTextLabel.GenericTextLabel)
local GetTextSize = require(parent4.Core.Text.GetTextSize)
local GetFontFromFontStyle = require(parent4.Core.Text.GetFontFromFontStyle)
local GetWrappedTextWithIcon = require(parent4.Core.Text.GetWrappedTextWithIcon)
local validateFontInfo = require(parent4.Core.Style.Validator.validateFontInfo)
local validateTypographyInfo = require(parent4.Core.Style.Validator.validateTypographyInfo)
local validateColorInfo = require(parent4.Core.Style.Validator.validateColorInfo)
local withStyle = require(parent4.Core.Style.withStyle)

local ImageTextLabel = Roact.PureComponent:extend("ImageTextLabel")

ImageTextLabel.validateProps = t.interface({
	imageProps = t.optional(t.interface({ Size = t.UDim2 })),

	genericTextLabelProps = t.interface({
		Text = t.string,
		fontStyle = t.union(validateFontInfo, validateTypographyInfo),
		colorStyle = validateColorInfo,
		fluidSizing = t.optional(t.boolean),

		AnchorPoint = t.None,
		Position = t.None,
		Size = t.None,
		TextXAlignment = t.None,
		TextYAlignment = t.None,
		TextScaled = t.None,
		maxSize = t.None,
		richText = t.optional(t.boolean),
	}),

	frameProps = t.optional(t.interface({ Size = t.None })),

	maxSize = t.optional(t.Vector2),
	padding = t.optional(t.number),
})

ImageTextLabel.defaultProps = {
	maxSize = Vector2.new(10000, 10000),
	frameProps = {},
	padding = 0,
}

function ImageTextLabel:render()
	local genericTextLabelProps = self.props.genericTextLabelProps
	local imageProps = self.props.imageProps
	local frameProps = self.props.frameProps
	local padding = self.props.padding
	local text = self.props.genericTextLabelProps.Text
	local maxSize = self.props.maxSize
	local useMaxHeight = self.props.useMaxHeight
	local richText = self.props.richText

	return withStyle(function(p)
		local fontStyle = genericTextLabelProps.fontStyle

		local baseSize = p.Font.BaseSize
		local v = if fontStyle.RelativeSize then baseSize * fontStyle.RelativeSize else fontStyle.FontSize

		local font = GetFontFromFontStyle(fontStyle)

		if imageProps then
			text = GetWrappedTextWithIcon(text, v, font, imageProps.Size.X.Offset, padding)
		end

		local textSize = GetTextSize(text, v, font, Vector2.new(maxSize.X, maxSize.Y))
		local y = useMaxHeight and maxSize.Y or textSize.Y

		return Roact.createElement(
			"Frame",
			Cryo.Dictionary.join(frameProps, { Size = UDim2.new(0, textSize.X, 0, y) }),
			{
				Icon = if imageProps then Roact.createElement(ImageSetComponent.Label, imageProps) else nil,
				Name = Roact.createElement(
					GenericTextLabel,
					Cryo.Dictionary.join(genericTextLabelProps, {
						Text = text,
						AnchorPoint = Vector2.new(0, 0),
						Position = UDim2.new(0, 0, 0, 0),
						Size = UDim2.new(1, 0, 1, 0),
						TextXAlignment = genericTextLabelProps.TextXAlignment or Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Top,
						fluidSizing = not imageProps and self.props.fluidSizing,
						maxSize = maxSize,
						RichText = richText,
					})
				),
			}
		)
	end)
end

return ImageTextLabel