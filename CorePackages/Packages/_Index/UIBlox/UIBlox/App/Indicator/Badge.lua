local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local t = require(parent4.t)

local withStyle = require(parent3.Core.Style.withStyle)
local GetTextSize = require(parent3.Core.Text.GetTextSize)
local GetFontFromFontStyle = require(parent3.Core.Text.GetFontFromFontStyle)

local GenericTextLabel = require(parent3.Core.Text.GenericTextLabel.GenericTextLabel)

local Images = require(parent3.App.ImageSet.Images)
local ImageSetComponent = require(parent3.Core.ImageSet.ImageSetComponent)
local BadgeStates = require(script.Parent.Enum.BadgeStates)
local BadgeVariant = require(script.Parent.Enum.BadgeVariant)

local divideTransparency = require(parent3.Utility.divideTransparency)

local component_assetscircle_25 = Images["component_assets/circle_25"]
local component_assetscircle_21 = Images["component_assets/circle_21"]

local Badge = Roact.PureComponent:extend("Badge")

Badge.validateProps = t.strictInterface({
	position = t.optional(t.UDim2),

	anchorPoint = t.optional(t.Vector2),

	disabled = t.optional(t.boolean),

	hasShadow = t.optional(t.boolean),

	value = t.union(t.string, t.integer, BadgeStates.isEnumValue),

	badgeVariant = t.optional(BadgeVariant.isEnumValue),

	layoutOrder = t.optional(t.integer),
})

Badge.defaultProps = {
	position = UDim2.new(0, 0, 0, 0),
	anchorPoint = Vector2.new(0, 0),
	disabled = false,
	hasShadow = false,
	badgeVariant = BadgeVariant.Default,
}

function Badge:render()
	return withStyle(function(props)
		local theme = props.Theme
		local font = props.Font

		local text = tostring(self.props.value)
		if t.number(self.props.value) and self.props.value > 99 then
			text = "99+"
		elseif t.string(self.props.value) and utf8.len(utf8.nfcnormalize(self.props.value)) > 4 then
			local v = utf8.offset(self.props.value, 4) - 1
			text = string.sub(self.props.value, 1, v) .. "..."
		end
		if self.props.value == BadgeStates.isEmpty then
			text = ""
		end

		local baseSize = props.Font.BaseSize
		local product = font.CaptionBody.RelativeSize * baseSize

		local font2 = GetFontFromFontStyle(font.CaptionBody)
		local x = GetTextSize(text, product, font2, Vector2.new(10000, 10000)).X
		local xOffset = x + 10 + 4
		if xOffset < 24 then
			xOffset = 24
		end
		local yOffset = 24
		if self.props.value == BadgeStates.isEmpty then
			xOffset = 12
			yOffset = 12
		end

		local v = props.Tokens.Color.System.Contrast
		local colorStyle = {
			Color = props.Tokens.Inverse.Content.Emphasis.Color3,
			Transparency = props.Tokens.Inverse.Content.Emphasis.Transparency,
		}

		if self.props.badgeVariant == BadgeVariant.Alert then
			v = props.Tokens.Color.System.Alert
			colorStyle = {
				Color = props.Tokens.Color.Extended.White.White_100.Color3,
				Transparency = props.Tokens.Inverse.Content.Emphasis.Transparency,
			}
		end

		return Roact.createElement("Frame", {
			Position = self.props.position,
			AnchorPoint = self.props.anchorPoint,
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(xOffset, yOffset),
			LayoutOrder = self.props.layoutOrder,
		}, {
			Shadow = self.props.hasShadow and Roact.createElement(ImageSetComponent.Label, {
				ZIndex = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 12, 1, 12),

				Image = Images["component_assets/dropshadow_25"],
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(18, 18, 19, 19),
			}),

			Background = Roact.createElement(ImageSetComponent.Label, {
				ZIndex = 2,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),

				ImageColor3 = theme.BackgroundDefault.Color,
				ImageTransparency = divideTransparency(
					theme.BackgroundDefault.Transparency,
					if self.props.disabled then 2 else 1
				),
				Image = component_assetscircle_25,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(14, 14, 15, 15),
			}),

			Inner = Roact.createElement(ImageSetComponent.Label, {
				ZIndex = 3,
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.new(1, -4, 1, -4),

				ImageColor3 = v.Color3,
				ImageTransparency = divideTransparency(v.Transparency, if self.props.disabled then 2 else 1),
				Image = component_assetscircle_21,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(12, 12, 13, 13),
			}, {
				TextLabel = Roact.createElement(GenericTextLabel, {
					fontStyle = font.CaptionBody,
					colorStyle = colorStyle,
					BackgroundTransparency = 1,

					Text = text,
					Position = UDim2.fromScale(0.5, 0.5),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Size = UDim2.fromScale(1, 1),
					TextXAlignment = Enum.TextXAlignment.Center,
					TextYAlignment = Enum.TextYAlignment.Center,
				}),
			}),
		})
	end)
end

return Badge