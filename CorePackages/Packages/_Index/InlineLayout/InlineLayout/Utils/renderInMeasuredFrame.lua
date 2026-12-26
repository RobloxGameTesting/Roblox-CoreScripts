local parent = script:FindFirstAncestor("Utils").Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local Flags = require(parent2.MarkdownCore).Flags

local function renderInMeasuredFrame(element, xOffset: number, layoutOrder: number)
	return React.createElement(
		"Frame",
		{
			key = tostring(layoutOrder),
			LayoutOrder = layoutOrder,
			Size = UDim2.fromOffset(xOffset, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		},
		if Flags.FFlagMarkdownTables or Flags.FFlagMarkdownTagFallbacks then element else {
			Element = element,
		}
	)
end

return renderInMeasuredFrame