local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Roact = require(parent.Roact)
local React = require(parent.React)

local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local withStyle = UIBlox.Style.withStyle

local PasswordBox = require(AuthCommon.Components.PasswordBox)
local GenericTextBox = require(AuthCommon.Components.GenericTextBox)
local AuthStatefulRoundCornerBorder = require(AuthCommon.Components.AuthStatefulRoundCornerBorder)

local GetFFlagEnableAuthStatefulTextInputUpdates = require(parent.SharedFlags).GetFFlagEnableAuthStatefulTextInputUpdates
local FFlagPasswordFieldPlaceholderColor = require(AuthCommon.Flags.FFlagPasswordFieldPlaceholderColor)

local FFlagAuthTextInputHideEmptyErrorLabel = require(parent.SharedFlags).FFlagAuthTextInputHideEmptyErrorLabel

local TextInputBoxWithBorder = Roact.PureComponent:extend(script.Name)

TextInputBoxWithBorder.defaultProps = {
	text = "",
	textInputType = Enum.TextInputType.NoSuggestions,
	textInputHeight = 30,
	textInputListPadding = 12,
	borderState = AuthStatefulRoundCornerBorder.BorderState.Default,
}

function TextInputBoxWithBorder:render()
	local props = self.props
	local text = props.text
	local textInputType = props.textInputType
	local textInputHeight = props.textInputHeight
	local textInputListPadding = if GetFFlagEnableAuthStatefulTextInputUpdates() then props.textInputListPadding else 12

	local layoutOrder = props.layoutOrder
	local borderState = props.borderState
	local placeholderText = props.placeholderText
	local onChangeTextCallback = props.onChangeTextCallback
	local onFocused = props.onFocused
	local onFocusLost = props.onFocusLost
	local labelText = props.labelText
	local errorText = props.errorText
	if FFlagAuthTextInputHideEmptyErrorLabel and errorText == "" then
		errorText = nil
	end

	local maxLength = props.maxLength
	local isPassword = props.textInputType == Enum.TextInputType.Password

	return withStyle(function(props2)
		local font = props2.Font.Body.Font
		local textSize = props2.Font.BaseSize * props2.Font.Body.RelativeSize
		local color = props2.Theme.TextDefault.Color
		local transparency = props2.Theme.TextDefault.Transparency
		local color2 = props2.Theme.BackgroundUIContrast.Color
		local transparency2 = props2.Theme.BackgroundUIContrast.Transparency
		local color3 = props2.Theme.UIDefault.Color
		local color4 = props2.Theme.TextEmphasis.Color

		if props.placeholderTextColor then
			color3 = props.placeholderTextColor
		end
		if props.labelTextColor then
			color4 = props.labelTextColor
		end
		if props.textBarColor then
			color2 = props.textBarColor
		end

		return Roact.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = layoutOrder,
			Size = UDim2.new(1, 0, 0, 0),
		}, {
			ListLayout = Roact.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, textInputListPadding),
			}),
			TextBoxLabel = labelText and Roact.createElement("TextLabel", {
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Text = labelText,
				TextWrapped = true,
				FontFace = normalizeFontFace(props2.Tokens.Typography.CaptionLarge.Font),
				TextSize = props2.Font.BaseSize * props2.Font.CaptionHeader.RelativeSize,
				TextColor3 = color4,
				TextTransparency = props2.Theme.TextEmphasis.Transparency,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
			TextBox = Roact.createElement(AuthStatefulRoundCornerBorder, {
				size = UDim2.new(1, 0, 0, textInputHeight),
				layoutOrder = if GetFFlagEnableAuthStatefulTextInputUpdates() then 2 else layoutOrder,
				borderState = borderState,
			}, {
				PasswordBox = isPassword and Roact.createElement(PasswordBox, {
					LayoutOrder = if not GetFFlagEnableAuthStatefulTextInputUpdates() then 2 else nil,
					Size = UDim2.new(1, 0, 1, 0),
					Color = color2,
					Transparency = transparency2,
					TextSize = textSize,
					TextColor = color,
					TextTransparency = transparency,
					TextXAlignment = Enum.TextXAlignment.Left,
					Text = text,
					PlaceholderText = placeholderText,
					PlaceholderColor3 = if FFlagPasswordFieldPlaceholderColor then nil else color3,
					PlaceholderColor = if FFlagPasswordFieldPlaceholderColor then color3 else nil,
					ManualFocusRelease = false,
					CaptureFocusOnTapStart = true,
					onChangeText = onChangeTextCallback,
				}),
				GenericTextBox = not isPassword and Roact.createElement(GenericTextBox, {
					LayoutOrder = if not GetFFlagEnableAuthStatefulTextInputUpdates() then 2 else nil,
					Size = UDim2.new(1, 0, 1, 0),
					Text = text,
					Font = font,
					TextSize = textSize,
					TextColor = color,
					TextTransparency = transparency,
					TextXAlignment = Enum.TextXAlignment.Left,
					ClearTextOnFocus = false,
					Color = color2,
					Transparency = transparency2,
					TextInputType = textInputType,
					onChangeText = onChangeTextCallback,
					PlaceholderText = placeholderText,
					PlaceholderColor = color3,
					PaddingX = 12,
					onFocused = onFocused,
					onFocusLost = onFocusLost,
					TextBoxRef = if GetFFlagEnableAuthStatefulTextInputUpdates then props.textBoxRef else nil,
					maxLength = maxLength,
				}),
			}),
			ErrorText = errorText and Roact.createElement("TextLabel", {
				LayoutOrder = 3,
				BackgroundTransparency = 1,
				Text = errorText,
				TextSize = props2.Font.CaptionBody.RelativeSize * props2.Font.BaseSize,
				FontFace = normalizeFontFace(props2.Tokens.Typography.TitleLarge.Font),
				TextColor3 = props2.Theme.Alert.Color,
				TextXAlignment = Enum.TextXAlignment.Left,
				AutomaticSize = Enum.AutomaticSize.Y,
				TextWrapped = true,
				Size = UDim2.new(1, 0, 0, 0),
			}),
		})
	end)
end

return TextInputBoxWithBorder