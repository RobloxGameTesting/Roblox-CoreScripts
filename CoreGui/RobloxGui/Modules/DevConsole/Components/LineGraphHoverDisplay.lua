local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)

local Constants = require(script.Parent.Parent.Constants)
local HoverGreen = Constants.Color.HoverGreen
local LineWidth = Constants.GeneralFormatting.LineWidth
local TextPadding = Constants.Graph.TextPadding
local InnerPaddingY = Constants.Graph.InnerPaddingY

return function(props)
	local hoverLineX = props.hoverLineX
	local hoverLineY = props.hoverLineY

	local hoverValX = props.hoverValX
	local hoverValY = props.hoverValY

	local stringFormatX = props.stringFormatX
	local stringFormatY = props.stringFormatY

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	}, {
		hoverLine = Roact.createElement("Frame", {
			Size = UDim2.new(0, LineWidth, 1, 0),
			Position = UDim2.new(0, hoverLineX, 0, 0),
			BackgroundColor3 = HoverGreen,
			BorderSizePixel = 0,
		}),

		HoverHorizontal = Roact.createElement("Frame", {
			Size = UDim2.new(0, hoverLineX + TextPadding, 0, LineWidth),
			Position = UDim2.new(0, -TextPadding, 1 - InnerPaddingY, -hoverLineY),
			BackgroundColor3 = HoverGreen,
			BorderSizePixel = 0,
		}),

		HoverTextY = Roact.createElement("TextLabel", {
			Text = stringFormatY and stringFormatY(hoverValY) or hoverValY,
			TextColor3 = HoverGreen,
			TextXAlignment = Enum.TextXAlignment.Right,

			Position = UDim2.new(0, -TextPadding - 2, 1 - InnerPaddingY, -hoverLineY),
			BackgroundTransparency = 1,
		}),

		HoverTextX = Roact.createElement("TextLabel", {
			Text = stringFormatX and stringFormatX(hoverValX) or hoverValX,
			TextColor3 = HoverGreen,
			TextXAlignment = Enum.TextXAlignment.Center,

			Position = UDim2.new(0, hoverLineX, 1, TextPadding),
			BackgroundTransparency = 1,
		}),
	})
end