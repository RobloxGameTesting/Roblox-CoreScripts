local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local t = require(parent4.t)

local withStyle = require(parent3.Core.Style.withStyle)
local GenericTextLabel = require(parent3.Core.Text.GenericTextLabel.GenericTextLabel)
local KeyLabel = require(parent2.Menu.KeyLabel.KeyLabel)

local ControllerBarHintInternalPadding = require(script.Parent.BarConstants).ControllerBarHintInternalPadding

local ControllerBarHint = Roact.PureComponent:extend("ControllerBarHint")

ControllerBarHint.validateProps = t.strictInterface({
	layoutOrder = t.optional(t.integer),

	keyCode = t.enum(Enum.KeyCode),

	text = t.string,

	maxWidth = t.optional(t.number),

	hintTextSize = t.optional(t.number),
})

function ControllerBarHint:render()
	return withStyle(function(p)
		local theme = p.Theme
		local font = p.Font

		return Roact.createElement("Frame", {
			LayoutOrder = self.props.layoutOrder,
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.X,
		}, {
			Layout = Roact.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, ControllerBarHintInternalPadding),
			}),

			ControllerBarHintIcon = Roact.createElement(KeyLabel, {
				keyCode = self.props.keyCode,
				LayoutOrder = 1,
				iconThemeKey = "IconEmphasis",
			}),

			ControllerBarHintText = Roact.createElement(GenericTextLabel, {
				TextSize = self.props.hintTextSize,
				maxSize = self.props.maxWidth and Vector2.new(self.props.maxWidth) or nil,
				BackgroundTransparency = 1,
				LayoutOrder = 2,
				fontStyle = font.Header2,
				colorStyle = theme.TextEmphasis,

				AutomaticSize = not self.props.maxWidth and Enum.AutomaticSize.X or nil,

				TextTransparency = theme.TextEmphasis.TextTransparency,
				fluidSizing = if self.props.maxWidth then true else false,
				Text = self.props.text,

				TextTruncate = self.props.maxWidth and Enum.TextTruncate.AtEnd or nil,

				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
			}),
		})
	end)
end

return ControllerBarHint