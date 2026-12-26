local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Translator = require(parent3.Translations.Translator)
local React = require(parent4.React)
local Foundation = require(parent4.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local useStyle = require(parent3.Core.Style.useStyle)

local function labelText(inputLabel: string, required: boolean?) -- 1 equivalent call inferred from this helper
	if required == nil or required == React.None then
		return inputLabel
	end

	if required then
		return inputLabel .. "*"
	end
	return (Translator:FormatByKey("CommonUI.Controls.Input.Optional", { inputLabel = inputLabel }))
end

local function InputLabel(props)
	local style = useStyle()

	local bodySmall = style.Tokens.Typography.BodySmall
	local default = style.Tokens.Color.Content.Default

	return React.createElement("TextLabel", {
		Text = labelText(props.text, props.required), -- inferred equivalent call
		TextTransparency = default.Transparency,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		BackgroundTransparency = 1,
		TextColor3 = default.Color3,
		FontFace = normalizeFontFace(bodySmall.Font),
		TextSize = bodySmall.FontSize,
		LineHeight = bodySmall.LineHeight,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = props.LayoutOrder,
	})
end

return InputLabel