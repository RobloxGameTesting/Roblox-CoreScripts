local CorePackages = game:GetService("CorePackages")

local Constants = require(script.Parent.Parent.Constants)
local Roact = require(CorePackages.Packages.Roact)

local NumberInput = Roact.Component:extend("NumberInput")

function NumberInput:init()
	local props = self.props

	self.state = { Value = props.DefaultValue }
end

function NumberInput:render()
	local props = self.props

	return Roact.createElement("TextBox", {
		Font = Constants.Font.Log,
		Text = `{self.state.Value}`,
		TextColor3 = Constants.Color.Text,
		TextSize = Constants.GeneralFormatting.NumberInputTextSize,
		TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Center,
		BackgroundColor3 = Constants.Color.TextBoxGray,
		BorderColor3 = Constants.GeneralFormatting.LineColor,
		LayoutOrder = props.LayoutOrder,
		Size = props.Size,

		ClearTextOnFocus = true,

		[Roact.Event.FocusLost] = function(guiObject)
			local value = tonumber(guiObject.Text)

			if value == nil or value ~= value then
				guiObject.Text = `{self.state.Value}`
				return
			end

			if props.IntegerOnly then
				value = math.floor(value)
			end

			value = math.clamp(value, props.Range.Min, props.Range.Max)

			self:setState({ Value = value })

			guiObject.Text = `{value}`

			if props.OnNumberInputChanged then
				props.OnNumberInputChanged(value)
			end
		end,
	})
end

return NumberInput