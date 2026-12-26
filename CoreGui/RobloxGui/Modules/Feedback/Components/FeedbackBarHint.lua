local CorePackages = game:GetService("CorePackages")
local UIBlox = require(CorePackages.Packages.UIBlox)
local t = require(CorePackages.Packages.t)
local Roact = require(CorePackages.Packages.Roact)

local withStyle = UIBlox.Core.Style.withStyle
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel

local defineFastFlag = game:DefineFastFlag("FeedbackBarHintSizeAdjustment", false)

local FeedbackBarHint = Roact.PureComponent:extend("FeedbackBarHint")

FeedbackBarHint.validateProps = t.strictInterface({
	layoutOrder = t.optional(t.integer),

	text = t.string,

	maxWidth = t.optional(t.number),

	hintTextSize = t.optional(t.number),
})

function FeedbackBarHint:render()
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
				Padding = UDim.new(0, 8),
			}),
			FeedbackBarHintText = Roact.createElement(StyledTextLabel, {
				textSize = self.props.hintTextSize,
				maxSize = if self.props.maxWidth
					then (if defineFastFlag then Vector2.new(1000, self.props.maxWidth) else Vector2.new(self.props.maxWidth))
					else nil,
				layoutOrder = 2,

				fontStyle = font.Header2,
				colorStyle = theme.TextEmphasis,

				automaticSize = if not self.props.maxWidth then Enum.AutomaticSize.X else nil,
				fluidSizing = if self.props.maxWidth then true else false,
				text = self.props.text,

				textTruncate = if self.props.maxWidth then Enum.TextTruncate.AtEnd else nil,

				textXAlignment = Enum.TextXAlignment.Left,
				textYAlignment = Enum.TextYAlignment.Center,
			}),
		})
	end)
end

return FeedbackBarHint