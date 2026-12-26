local PhoneUpsell = script:FindFirstAncestor("PhoneUpsell")
local parent = PhoneUpsell.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local Checkbox = Foundation.Checkbox
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local LinkButton = UIBlox.App.Button.LinkButton
local useStyle = UIBlox.Core.Style.useStyle

local function LegalDisclaimer(props)
	local style = useStyle()

	local baseSize = style.Font.BaseSize
	local relativeSize = style.Font.CaptionHeader.RelativeSize
	local size_150 = style.Tokens.Size.Size_150

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
		LayoutOrder = props.LayoutOrder,
	}, {
		ListLayout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, style.Tokens.Size.Size_150),
		}),
		LegalTextContainer = if props.showLegalText and props.showLegalTextCheckbox
			then React.createElement("Frame", {
				LayoutOrder = 3,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			}, {
				UIListLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, size_150),
				}),
				LegalCheckbox = React.createElement(Checkbox, {
					onActivated = props.setLegalTextChecked,
					isChecked = props.legalTextChecked,
					label = "",
				}),
				LegalText = React.createElement("TextLabel", {
					BackgroundTransparency = 1,
					Text = props.legalText,
					TextSize = baseSize * relativeSize,
					TextColor3 = style.Theme.TextDefault.Color,
					TextTransparency = style.Theme.TextDefault.Transparency,
					FontFace = normalizeFontFace(style.Tokens.Typography.BodyLarge.Font),
					TextXAlignment = Enum.TextXAlignment.Left,
					TextWrapped = true,
					Size = UDim2.new(1, -(26 + size_150), 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
				}),
			})
			else props.showLegalText and React.createElement("TextLabel", {
				LayoutOrder = 3,
				BackgroundTransparency = 1,
				Text = props.legalText,
				TextSize = baseSize * relativeSize,
				TextColor3 = style.Theme.TextDefault.Color,
				TextTransparency = style.Theme.TextDefault.Transparency,
				FontFace = normalizeFontFace(style.Tokens.Typography.BodyLarge.Font),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = true,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			}),
		LegalButtonsContainer = props.showLegalButtons and React.createElement("Frame", {
			LayoutOrder = 4,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
		}, {
			UIListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 5),
			}),
			TermsOfUseButton = React.createElement(LinkButton, {
				text = props.termsOfUse,
				onActivated = props.onTermsOfUseClick,
				layoutOrder = 5,
				fontStyle = "CaptionBody",
			}),
			TextButtonDivider = React.createElement("TextLabel", {
				LayoutOrder = 6,
				BackgroundTransparency = 1,
				Text = "-",
				TextSize = baseSize * relativeSize,
				TextColor3 = style.Theme.TextDefault.Color,
				TextTransparency = style.Theme.TextDefault.Transparency,
				FontFace = normalizeFontFace(style.Tokens.Typography.BodyLarge.Font),
				TextXAlignment = Enum.TextXAlignment.Center,
				TextWrapped = true,
				AutomaticSize = Enum.AutomaticSize.XY,
			}),
			PrivacyPolicyButton = React.createElement(LinkButton, {
				text = props.privacyPolicy,
				onActivated = props.onPrivacyPolicyClick,
				layoutOrder = 7,
				fontStyle = "CaptionBody",
			}),
		}),
	})
end

return LegalDisclaimer