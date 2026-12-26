local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)

local CellLabel = require(script.Parent.CellLabel)
local Constants = require(script.Parent.Parent.Constants)

local function InfoBanner(props)
	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 20),
		AutomaticSize = if props.autoHeight then Enum.AutomaticSize.Y else nil,
		LayoutOrder = props.layoutOrder,
		BackgroundColor3 = Constants.Color.TextBoxGray,
		BorderSizePixel = 0,
	}, {
		Accent = Roact.createElement("Frame", {
			Size = UDim2.new(0, 2, 1, 0),
			BackgroundColor3 = Constants.Color.HighlightBlue,
			BorderSizePixel = 0,
		}),
		Label = Roact.createElement(CellLabel, {
			text = props.text,
			size = UDim2.new(1, -10, if props.autoHeight then 0 else 1, 0),
			automaticSize = if props.autoHeight then Enum.AutomaticSize.Y else nil,
			pos = UDim2.new(0, 10, 0, 0),
		}),
	})
end

return InfoBanner