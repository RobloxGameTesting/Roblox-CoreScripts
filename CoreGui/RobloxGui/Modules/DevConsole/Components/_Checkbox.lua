local CorePackages = game:GetService("CorePackages")
local TextService = game:GetService("TextService")
local Roact = require(CorePackages.Packages.Roact)

local Constants = require(script.Parent.Parent.Constants)
local CheckboxInnerPadding = Constants.UtilityBarFormatting.CheckboxInnerPadding

local Checkbox = Roact.Component:extend("Checkbox")

function Checkbox:render()
	local checkboxHeight = self.props.checkboxHeight
	local frameHeight = self.props.frameHeight
	local layoutOrder = self.props.layoutOrder

	local name = self.props.name
	local font = self.props.font
	local fontSize = self.props.fontSize

	local isSelected = self.props.isSelected
	local selectedColor = self.props.selectedColor
	local unselectedColor = self.props.unselectedColor
	local onCheckboxClicked = self.props.onCheckboxClicked

	local check = ""
	local borderSizePixel = 1
	local backgroundColor = unselectedColor

	if isSelected then
		check = Constants.Image.Check
		borderSizePixel = 0
		backgroundColor = selectedColor
	end

	local textSize = TextService:GetTextSize(name, fontSize, font, Vector2.new(0, frameHeight))
	local x = textSize.X

	return Roact.createElement("ImageButton", {
		Size = UDim2.new(0, checkboxHeight + x + CheckboxInnerPadding * 2, 0, frameHeight),
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		[Roact.Event.Activated] = function(_)
			onCheckboxClicked(name, not isSelected)
		end,
	}, {
		Icon = Roact.createElement("ImageLabel", {
			Image = check,
			Size = UDim2.new(0, checkboxHeight, 0, checkboxHeight),
			Position = UDim2.new(0, 0, 0.5, -checkboxHeight / 2),
			BackgroundColor3 = backgroundColor,
			BackgroundTransparency = 0,
			BorderColor3 = Constants.Color.Text,
			BorderSizePixel = borderSizePixel,
		}),
		Text = Roact.createElement("TextLabel", {
			Text = name,
			TextColor3 = Constants.Color.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			Font = font,
			TextSize = fontSize,
			Size = UDim2.new(1, -frameHeight, 1, 0),
			Position = UDim2.new(0, checkboxHeight + CheckboxInnerPadding, 0, 0),
			BackgroundTransparency = 1,
		}),
	})
end

return Checkbox