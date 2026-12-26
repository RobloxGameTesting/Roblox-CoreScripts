local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent
local React = require(parent.React)
local GetTextSize = require(parent.Style).GetTextSize
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

return function(props)
	local x = GetTextSize(props.text, props.fontSize, props.font, Vector2.new(math.huge, props.fontSize), {
		addTemporaryPadding = false,
	}).X

	return React.createElement(
		"Frame",
		{
			LayoutOrder = props.layoutOrder,
			Size = if props.size then props.size else UDim2.new(0, props.width, 0, props.height),
			BackgroundTransparency = 1,
		},
		React.createElement("Frame", {
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.new(0.5, -x / 2 - props.padding, 0, 1),
			BackgroundTransparency = props.transparency,
			BackgroundColor3 = props.color3,
		}),
		React.createElement("Frame", {
			Position = UDim2.new(0.5, x / 2 + props.padding, 0.5, 0),
			Size = UDim2.new(0.5, -x / 2 - props.padding, 0, 1),
			BackgroundTransparency = props.transparency,
			BackgroundColor3 = props.color3,
		}),
		React.createElement("TextLabel", {
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Text = props.text,
			TextSize = props.fontSize,
			FontFace = normalizeFontFace(props.font),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextTransparency = props.transparency,
			TextColor3 = props.color3,
			BackgroundTransparency = 1,
		})
	)
end