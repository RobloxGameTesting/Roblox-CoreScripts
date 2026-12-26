local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent
local Foundation = require(parent5.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local Roact = require(parent5.Roact)
local Cryo = require(parent5.Cryo)
local t = require(parent5.t)

local GetTextSize = require(parent4.Core.Text.GetTextSize)
local GetFontFromFontStyle = require(parent4.Core.Text.GetFontFromFontStyle)
local validateFontInfo = require(parent4.Core.Style.Validator.validateFontInfo)
local validateTypographyInfo = require(parent4.Core.Style.Validator.validateTypographyInfo)
local validateColorInfo = require(parent4.Core.Style.Validator.validateColorInfo)
local validateColorToken = require(parent4.Core.Style.Validator.validateColorToken)
local withStyle = require(parent4.Core.Style.withStyle)
local UIBloxConfig = require(parent4.UIBloxConfig)

local GenericTextLabel = Roact.PureComponent:extend("GenericTextLabel")

GenericTextLabel.validateProps = t.interface({
	maxSize = t.optional(t.Vector2),

	fontStyle = t.union(validateFontInfo, validateTypographyInfo),

	colorStyle = t.union(validateColorInfo, validateColorToken),

	fluidSizing = t.optional(t.boolean),

	openTypeFeatures = t.optional(t.string),
})

GenericTextLabel.defaultProps = {
	maxSize = Vector2.new(10000, 10000),
	fluidSizing = false,
	openTypeFeatures = nil,
}

function GenericTextLabel:render()
	local text = self.props.Text
	local fluidSizing = self.props.fluidSizing

	return withStyle(function(p)
		local fontStyle = self.props.fontStyle
		local colorStyle = self.props.colorStyle
		local color = colorStyle.Color or colorStyle.Color3
		local transparency = colorStyle.Transparency
		local richText = self.props.RichText

		local baseSize = p.Font.BaseSize

		local minTextSize
		if fontStyle.RelativeMinSize then
			minTextSize = baseSize * fontStyle.RelativeMinSize
		else
			minTextSize = fontStyle.FontSize
		end
		local maxTextSize = if fontStyle.RelativeSize then baseSize * fontStyle.RelativeSize else fontStyle.FontSize

		local font = GetFontFromFontStyle(fontStyle)

		local size = self.props.Size
		if size == nil then
			local text2 = text
			if self.props.TextTruncate == Enum.TextTruncate.AtEnd then
				text2 ..= "..."
			end
			local maxSize = self.props.maxSize
			local v = if self.props.LineHeight then maxTextSize * self.props.LineHeight else maxTextSize
			local textSize = GetTextSize(text2, v, font, maxSize)
			size = UDim2.new(0, textSize.X, 0, textSize.Y)
		end

		local size2
		if self.props.AutomaticSize == nil or self.props.AutomaticSize == Enum.AutomaticSize.None then
			size2 = size
		end

		local textSize = self.props.TextSize or maxTextSize
		local automaticSize = self.props.AutomaticSize or nil

		local joined = Cryo.Dictionary.join(self.props, {
			[Roact.Children] = Cryo.None,
			fluidSizing = Cryo.None,
			fontStyle = Cryo.None,
			openTypeFeatures = Cryo.None,
			colorStyle = Cryo.None,
			maxSize = Cryo.None,
			Size = size2,
			Text = text,
			Font = Cryo.None,
			FontFace = normalizeFontFace(font),
			TextSize = textSize,
			AutomaticSize = automaticSize,
			TextColor3 = color,
			TextTransparency = transparency,
			TextWrapped = self.props.TextWrapped == nil or self.props.TextWrapped,
			TextScaled = fluidSizing,
			BackgroundTransparency = 1,
			RichText = richText,
		})

		if UIBloxConfig.enableOpenTypeSupport and self.props.openTypeFeatures then
			joined = Cryo.Dictionary.join(joined, { OpenTypeFeatures = self.props.openTypeFeatures })
		end

		return Roact.createElement(
			"TextLabel",
			joined,
			Cryo.Dictionary.join({
				UITextSizeConstraint = fluidSizing and Roact.createElement("UITextSizeConstraint", {
					MaxTextSize = maxTextSize,
					MinTextSize = minTextSize,
				} or nil),
			}, self.props[Roact.Children] or {})
		)
	end)
end

return GenericTextLabel