local PhoneUpsell = script:FindFirstAncestor("PhoneUpsell")
local parent = PhoneUpsell.Parent

local React = require(parent.React)

local UIBlox = require(parent.UIBlox)

local Foundation = require(parent.Foundation)
local Checkbox = Foundation.Checkbox

local Text = Foundation.Text
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local withStyle = UIBlox.Style.withStyle
local withLocalization = require(parent.Localization).withLocalization
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local PartialPageModal = UIBlox.App.Dialog.Modal.PartialPageModal
local getPartialPageModalMiddleContentWidth = UIBlox.App.Dialog.Modal.getPartialPageModalMiddleContentWidth

local AuthCommon = require(parent.AuthCommon)
local TextBoxStateWrapper = AuthCommon.Components.TextBoxStateWrapper
local PhoneNumberTextBox = AuthCommon.Components.PhoneNumberTextBox
local ScrollablePartialPageModal = AuthCommon.Components.ScrollablePartialPageModal

local FFlagScrollVerificationUpsellModalContent = require(parent.SharedFlags).FFlagScrollVerificationUpsellModalContent
local partialPageModal =
	if FFlagScrollVerificationUpsellModalContent then ScrollablePartialPageModal else PartialPageModal
local LinkButton = UIBlox.App.Button.LinkButton
local mergeProps = require(PhoneUpsell.Utils.mergeProps)

local FFlagHomePhoneVerificationUpsellNewCopy = require(parent.SharedFlags).FFlagHomePhoneVerificationUpsellNewCopy
local FFlagPhoneUpsellFocusNavigation = require(PhoneUpsell.Flags.FFlagPhoneUpsellFocusNavigation)

local v = {
	alwaysShowLegalText = false,
	requireLegalTextCheckbox = false,
	buttonKey = "Feature.VerificationUpsell.Action.Continue",
	legalTextKey = "Feature.VerificationUpsell.Description.ShortCodeLegalDisclaimerUA",
	shouldShowVerificationText = if FFlagHomePhoneVerificationUpsellNewCopy then false else nil,
}

local function getButtonStackProps(text: string, onActivated, isDisabled: boolean, text2: string, onActivated2, p)
	local buttons = {
		{
			buttonType = ButtonType.PrimarySystem,
			props = {
				onActivated = onActivated,
				text = text,
				isDisabled = isDisabled,
			},
		},
	}

	if text2 and text2 ~= "" then
		table.insert(buttons, 1, {
			buttonType = ButtonType.Secondary,
			props = {
				onActivated = onActivated2,
				text = text2,
				isDisabled = false,
			},
		})
	end
	local buttonStackProps = {
		buttonHeight = 48,
		forcedFillDirection = Enum.FillDirection.Vertical,
		buttons = buttons,
	}

	if p then
		buttonStackProps.disableRoactGamepadButtonSelection = true
		buttons[#buttons].props.NextSelectionUp = p.NextSelectionUp
	end

	return buttonStackProps
end

local function AddPhoneView(p)
	local mergedProps = mergeProps(v, p)

	local function noOp() end

	local isChecked, setIsChecked = React.useState(false)

	local ref = React.useRef(nil)

	local partialPageModalMiddleContentWidth = getPartialPageModalMiddleContentWidth(mergedProps.screenSize.X)

	local state = {
		phoneNumberKey = "Feature.VerificationUpsell.Label.PhoneNumber",
		phonePrivacyDisclaimerKey = "Feature.VerificationUpsell.Description.PhoneNumberNeverPublic",
		termsOfUseKey = "Feature.VerificationUpsell.Action.TermsOfUse",
		privacyPolicyKey = "Feature.VerificationUpsell.Action.PrivacyPolicy",
		titleKey = mergedProps.titleKey,
		descriptionKey = mergedProps.descriptionKey,
		buttonKey = mergedProps.buttonKey,
		legalTextKey = mergedProps.legalTextKey,
		verificationKey = FFlagHomePhoneVerificationUpsellNewCopy
			and "Feature.VerificationUpsell.Description.AddPhoneBody"
			or nil,
	}

	if mergedProps.extraButtonKey and mergedProps.extraButtonKey ~= "" then
		state.extraButtonKey = mergedProps.extraButtonKey
	end

	return withStyle(function(data)
		return withLocalization(state)(function(props)
			local baseSize = data.Font.BaseSize
			local relativeSize = data.Font.Body.RelativeSize
			local relativeSize2 = data.Font.CaptionHeader.RelativeSize
			local isDisabled = mergedProps.isDisabled or mergedProps.requireLegalTextCheckbox and not isChecked
			local flag = mergedProps.countryCode.prefix == "1" and not mergedProps.disableLegalText

			return React.createElement(partialPageModal, {
				title = props.titleKey,
				screenSize = mergedProps.screenSize,
				buttonStackProps = getButtonStackProps(
					props.buttonKey,
					mergedProps.onSetPhoneNumber,
					isDisabled,
					props.extraButtonKey,
					mergedProps.onExtraButtonClick,
					if FFlagPhoneUpsellFocusNavigation and flag then { NextSelectionUp = ref } else nil
				),

				onCloseClicked = mergedProps.onClose,
				position = mergedProps.isKeyboardShowing and UDim2.new(0.5, 0, 1, -mergedProps.keyboardHeight) or nil,
				anchorPoint = mergedProps.isKeyboardShowing and Vector2.new(0.5, 1) or nil,
			}, {
				Middle = React.createElement("Frame", {
					BackgroundTransparency = 1,
					AutomaticSize = Enum.AutomaticSize.Y,
					Size = UDim2.new(1, 0, 0, 0),
				}, {
					ContentPadding = React.createElement("UIPadding", {
						PaddingTop = UDim.new(0, 12),
						PaddingBottom = UDim.new(0, 24),
					}),
					ListLayout = React.createElement("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						Padding = UDim.new(0, 6),
					}),
					BodyText = React.createElement("TextLabel", {
						LayoutOrder = 0,
						BackgroundTransparency = 1,
						Text = props.descriptionKey,
						TextSize = baseSize,
						TextColor3 = data.Theme.TextDefault.Color,
						TextTransparency = data.Theme.TextDefault.Transparency,
						FontFace = normalizeFontFace(data.Tokens.Typography.BodyLarge.Font),
						TextXAlignment = Enum.TextXAlignment.Left,
						TextWrapped = true,
						Size = UDim2.new(0, partialPageModalMiddleContentWidth, 0, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
					}),
					PhoneInput = React.createElement(TextBoxStateWrapper, {
						ChildClass = PhoneNumberTextBox,
						ErrorState = mergedProps.errorMessage ~= "",
						ErrorText = mergedProps.errorMessage,
						Size = UDim2.new(1, 0, 0, 36),
						LayoutOrder = 1,
						ChildProps = {
							CountryCode = mergedProps.countryCode,
							SetCountryCode = mergedProps.setCountryCode,
							Text = mergedProps.phoneNumber,
							PlaceholderText = props.phoneNumberKey,
							Font = data.Font.Body.Font,
							TextSize = baseSize * relativeSize,
							TextXAlignment = Enum.TextXAlignment.Left,
							Color = data.Theme.BackgroundUIContrast.Color,
							Transparency = data.Theme.BackgroundUIContrast.Transparency,
							TextColor = data.Theme.TextDefault.Color,
							PlaceholderColor = data.Theme.UIDefault.Color,
							TextTransparency = data.Theme.TextDefault.Transparency,
							ClearTextOnFocus = false,
							PaddingX = 12,
							TextInputTypeOverride = mergedProps.usePhoneNumberTextType and Enum.TextInputType.Phone
								or Enum.TextInputType.Number,
							onChangeText = mergedProps.onPhoneNumberTextChange,
							onFocused = mergedProps.onPhoneInputFocus,
							onFocusLost = noOp,
							phoneCountryCodeSelectorCallback = mergedProps.onCountryCodeSelectorClick,
						},
					}),
					PrivacyText = React.createElement("TextLabel", {
						LayoutOrder = 2,
						BackgroundTransparency = 1,
						Text = props.phonePrivacyDisclaimerKey,
						TextSize = baseSize * relativeSize2,
						TextColor3 = data.Theme.TextEmphasis.Color,
						TextTransparency = data.Theme.TextEmphasis.Transparency,
						FontFace = normalizeFontFace(data.Tokens.Typography.BodyLarge.Font),
						TextXAlignment = Enum.TextXAlignment.Left,
						TextWrapped = true,
						Size = UDim2.new(0, partialPageModalMiddleContentWidth, 0, 24),
					}),

					VerificationText = if FFlagHomePhoneVerificationUpsellNewCopy and mergedProps.shouldShowVerificationText
						then React.createElement(Text, {
							tag = "auto-y size-full-0 text-wrap text-body-small text-align-x-left",
							Text = props.verificationKey,
							LayoutOrder = 2,
						})
						else nil,

					LegalTextContainer = not mergedProps.disableLegalText
						and (if mergedProps.requireLegalTextCheckbox then React.createElement("Frame", {
							LayoutOrder = 3,
							BackgroundTransparency = 1,
							Size = UDim2.new(0, partialPageModalMiddleContentWidth, 0, 0),
							AutomaticSize = Enum.AutomaticSize.Y,
						}, {
							UIListLayout = React.createElement("UIListLayout", {
								FillDirection = Enum.FillDirection.Horizontal,
								HorizontalAlignment = Enum.HorizontalAlignment.Center,
								VerticalAlignment = Enum.VerticalAlignment.Center,
								Padding = UDim.new(0, 6),
							}),
							LegalCheckbox = React.createElement(Checkbox, {
								onActivated = setIsChecked,
								isChecked = isChecked,
								label = "",
							}),
							LegalText = React.createElement("TextLabel", {
								BackgroundTransparency = 1,
								Text = props.legalTextKey,
								TextSize = baseSize * relativeSize2,
								TextColor3 = data.Theme.TextDefault.Color,
								TextTransparency = data.Theme.TextDefault.Transparency,
								FontFace = normalizeFontFace(data.Tokens.Typography.BodyLarge.Font),
								TextXAlignment = Enum.TextXAlignment.Left,
								TextWrapped = true,
								Size = UDim2.new(1, -32, 0, 0),
								AutomaticSize = Enum.AutomaticSize.Y,
							}),
						}) elseif mergedProps.alwaysShowLegalText or mergedProps.countryCode.prefix == "1" then React.createElement("TextLabel", {
							LayoutOrder = 3,
							BackgroundTransparency = 1,
							Text = props.legalTextKey,
							TextSize = baseSize * relativeSize2,
							TextColor3 = data.Theme.TextDefault.Color,
							TextTransparency = data.Theme.TextDefault.Transparency,
							FontFace = normalizeFontFace(data.Tokens.Typography.BodyLarge.Font),
							TextXAlignment = Enum.TextXAlignment.Left,
							TextWrapped = true,
							Size = UDim2.new(0, partialPageModalMiddleContentWidth, 0, 0),
							AutomaticSize = Enum.AutomaticSize.Y,
						}) else nil),

					LegalButtonsContainer = mergedProps.countryCode.prefix == "1"
						and not mergedProps.disableLegalText
						and React.createElement("Frame", {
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
								text = props.termsOfUseKey,
								onActivated = mergedProps.onTermsOfUseClick,
								layoutOrder = 5,
								fontStyle = "CaptionBody",
								size = UDim2.fromScale(0.2, 0.2),
								buttonRef = if FFlagPhoneUpsellFocusNavigation then ref else nil,
							}),
							TextButtonDivider = React.createElement("TextLabel", {
								LayoutOrder = 6,
								BackgroundTransparency = 1,
								Text = "-",
								TextSize = baseSize * relativeSize2,
								TextColor3 = data.Theme.TextDefault.Color,
								TextTransparency = data.Theme.TextDefault.Transparency,
								FontFace = normalizeFontFace(data.Tokens.Typography.BodyLarge.Font),
								TextXAlignment = Enum.TextXAlignment.Center,
								TextWrapped = true,
								AutomaticSize = Enum.AutomaticSize.XY,
							}),
							PrivacyPolicyButton = React.createElement(LinkButton, {
								text = props.privacyPolicyKey,
								onActivated = mergedProps.onPrivacyPolicyClick,
								layoutOrder = 7,
								fontStyle = "CaptionBody",
							}),
						}),
				}),
			})
		end)
	end)
end

return AddPhoneView