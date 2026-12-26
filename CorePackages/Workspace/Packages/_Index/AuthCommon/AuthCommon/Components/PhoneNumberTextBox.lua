local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent
local CoreGui = game:GetService("CoreGui")

local Roact = require(parent.Roact)
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local GetTextSize = require(parent.Style).GetTextSize
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local withStyle = UIBlox.Style.withStyle

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local GetImageData = require(parent.RobloxAppAssets).GetImageData
local CountryCodeSelector = require(AuthCommon.Components.CountryCodeSelector)
local Types = require(AuthCommon.Common.Types)

local PhoneNumberTextBox = Roact.Component:extend("PhoneNumberTextBox")

local Portal = Roact.Portal

PhoneNumberTextBox.defaultProps = {
	CountryCodeSize = 70,
	InnerPadding = 12,
}

function PhoneNumberTextBox:init()
	self:setState({
		CountryCodeHover = false,
		CountryCodeSearchVisible = false,
	})

	function self.CountryCodeMouseEnter()
		self:setState({ CountryCodeHover = true })
	end

	function self.CountryCodeMouseLeave()
		self:setState({ CountryCodeHover = false })
	end

	function self.OpenCountryCode()
		self:setState({ CountryCodeSearchVisible = true })

		local props = self.props
		if props.phoneCountryCodeSelectorCallback then
			props.phoneCountryCodeSelectorCallback(true)
		end
	end

	function self.CloseCountryCode()
		self:setState({ CountryCodeSearchVisible = false })

		local props = self.props
		if props.phoneCountryCodeSelectorCallback then
			props.phoneCountryCodeSelectorCallback(false)
		end
	end

	function self.SelectCountryCode(countryCode)
		local props = self.props
		if props.SetCountryCode then
			props.SetCountryCode(countryCode)
		end
		self.CloseCountryCode()
	end
end

function PhoneNumberTextBox:render()
	local props = self.props
	return withStyle(function(props2)
		local color = props.Color
		local backgroundMutedColor = props2.Theme.BackgroundMuted.Color
		local transparency = props.Transparency
		local textSize = props2.Font.BaseSize * props2.Font.Body.RelativeSize
		local textDefaultColor = props2.Theme.TextDefault.Color
		local textDefaultTransparency = props2.Theme.TextDefault.Transparency
		local uiDefaultColor = props2.Theme.UIDefault.Color
		local _placeholderText = props.PlaceholderText
		local text = props.Text or ""
		local textInputTypeOverride = props.TextInputTypeOverride or Enum.TextInputType.Phone

		local text2 = " +" .. props.CountryCode.prefix
		local xOffset = math.max(
			GetTextSize(text2, textSize, props2.Tokens.Typography.BodyLarge.Font, Vector2.new(10000, 10000)).X
				+ props.InnerPadding * 2,
			props.CountryCodeSize
		)

		return Roact.createElement("TextButton", {
			Size = props.Size,
			Position = props.Position,
			AnchorPoint = props.AnchorPoint,
			LayoutOrder = props.LayoutOrder,
			BackgroundTransparency = 1,
			Text = "",
			[Roact.Event.MouseEnter] = props.onMouseEnter,
			[Roact.Event.MouseLeave] = props.onMouseLeave,
		}, {
			InputWrapper = Roact.createElement("Frame", {
				Size = UDim2.new(1, -xOffset - 2, 1, 0),
				Position = UDim2.new(0, xOffset + 2, 0, 0),
				BackgroundTransparency = 1,
				ClipsDescendants = true,
			}, {
				Background = Roact.createElement(ImageSetLabel, {
					Size = UDim2.new(1, 18, 1, 0),
					Position = UDim2.new(0, -18, 0, 0),
					BackgroundTransparency = 1,
					Image = GetImageData("LuaApp/buttons/buttonFill") or "LuaApp/buttons/buttonFill",
					ImageColor3 = color,
					ImageTransparency = transparency,
					BorderSizePixel = 0,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(8, 8, 9, 9),
				}),
				InputField = Roact.createElement("TextBox", {
					BackgroundTransparency = 1,
					ZIndex = 2,
					Size = UDim2.new(1, -props.InnerPadding * 2, 1, 0),
					Position = UDim2.new(0, props.InnerPadding, 0, 0),
					PlaceholderColor3 = uiDefaultColor,
					PlaceholderText = props.PlaceholderText,
					Text = text,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextColor3 = textDefaultColor,
					TextSize = textSize,
					TextInputType = textInputTypeOverride,
					FontFace = normalizeFontFace(props2.Tokens.Typography.BodyLarge.Font),
					ClearTextOnFocus = false,
					[Roact.Event.Focused] = props.onFocused,
					[Roact.Event.FocusLost] = props.onFocusLost,
					[Roact.Change.Text] = props.onChangeText,
				}),
			}),
			CountryCodeButton = Roact.createElement("TextButton", {
				Size = UDim2.new(0, xOffset, 1, 0),
				ZIndex = 2,
				Text = "",
				BackgroundTransparency = 1,
				ClipsDescendants = true,
				[Roact.Event.MouseEnter] = self.CountryCodeMouseEnter,
				[Roact.Event.MouseLeave] = self.CountryCodeMouseLeave,
				[Roact.Event.Activated] = self.OpenCountryCode,
			}, {
				Background = Roact.createElement(ImageSetLabel, {
					Size = UDim2.new(1, 18, 1, 0),
					BackgroundTransparency = 1,
					Image = GetImageData("LuaApp/buttons/buttonFill") or "LuaApp/buttons/buttonFill",
					ImageColor3 = self.state.CountryCodeHover and backgroundMutedColor or color,
					ImageTransparency = transparency,
					BorderSizePixel = 0,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(8, 8, 9, 9),
				}),
				Prefix = Roact.createElement("TextLabel", {
					Size = UDim2.new(1, -props.InnerPadding, 1, 0),
					TextXAlignment = Enum.TextXAlignment.Right,
					ZIndex = 2,
					FontFace = normalizeFontFace(props2.Tokens.Typography.BodyLarge.Font),
					Text = "<u>" .. text2 .. "</u>",
					TextSize = textSize,
					TextColor3 = textDefaultColor,
					TextTransparency = textDefaultTransparency,
					BackgroundTransparency = 1,
					RichText = true,
				}),
			}),
			Divider = Roact.createElement("Frame", {
				BackgroundColor3 = backgroundMutedColor,
				Size = UDim2.new(0, 2, 1, 0),
				Position = UDim2.new(0, xOffset, 0, 0),
				BackgroundTransparency = transparency,
				BorderSizePixel = 0,
				ZIndex = 2,
			}),
			CountryCodePortal = Roact.createElement(Portal, { target = CoreGui }, {
				CountryCodeSelectionGui = Roact.createElement("ScreenGui", {
					Enabled = true,
					ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
					DisplayOrder = 13,
				}, {
					CountryCodeSelector = Roact.createElement(CountryCodeSelector, {
						WidgetVisible = self.state.CountryCodeSearchVisible,
						CloseCallback = self.CloseCountryCode,
						SelectionCallback = self.SelectCountryCode,
					}),
				}),
			}),
		})
	end)
end

return PhoneNumberTextBox