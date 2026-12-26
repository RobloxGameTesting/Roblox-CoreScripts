local PhoneUpsell = script:FindFirstAncestor("PhoneUpsell")
local parent = PhoneUpsell.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local Checkbox = Foundation.Checkbox
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local useStyle = UIBlox.Core.Style.useStyle
local useLocalization = require(parent.Localization).Hooks.useLocalization
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local mergeProps = require(PhoneUpsell.Utils.mergeProps)
local LinkButton = UIBlox.App.Button.LinkButton

local GetFFlagDisablePVUpsellDataConsent = require(parent.SharedFlags).GetFFlagDisablePVUpsellDataConsent

local function noOp() end

local v = {
	onClose = noOp,
	isButtonDisabled = false,
	onExtraButtonClick = noOp,
	isExtraButtonDisabled = false,
	alwaysShowLegalText = false,
	requireLegalTextCheckbox = false,
	legalTextKey = "Feature.VerificationUpsell.Description.ShortCodeLegalDisclaimerUA",
	prefix = "1",
}

local function getButtonStackProps(
	text: string,
	buttonHeight: number,
	onActivated,
	isDisabled: boolean,
	text2: string,
	onActivated2,
	isDisabled2: boolean
)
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
				isDisabled = isDisabled2,
			},
		})
	end
	return {
		buttonHeight = buttonHeight,
		buttons = buttons,
	}
end

local function InGameEntryView(p)
	local mergedProps = mergeProps(v, p)

	local isChecked, setIsChecked = React.useState(false)
	local state = {
		phoneNumberKey = "Feature.VerificationUpsell.Label.PhoneNumber",
		phonePrivacyDisclaimerKey = "Feature.VerificationUpsell.Description.PhoneNumberNeverPublic",
		termsOfUseKey = "Feature.VerificationUpsell.Action.TermsOfUse",
		privacyPolicyKey = "Feature.VerificationUpsell.Action.PrivacyPolicy",
		titleKey = mergedProps.titleKey,
		descriptionKey = mergedProps.descriptionKey,
		buttonKey = mergedProps.buttonKey,
		legalTextKey = mergedProps.legalTextKey,
	}
	if mergedProps.extraButtonKey and mergedProps.extraButtonKey ~= "" then
		state.extraButtonKey = mergedProps.extraButtonKey
	end

	local style = useStyle()
	local baseSize = style.Font.BaseSize
	local relativeSize = style.Font.CaptionHeader.RelativeSize
	local size_150 = style.Tokens.Size.Size_150

	local localization = useLocalization(state)
	localization.legalTextKey = localization.legalTextKey:gsub("{buttonText}", localization.buttonKey)

	return React.createElement(InteractiveAlert, {
		title = localization.titleKey,
		screenSize = mergedProps.screenSize,
		buttonStackInfo = getButtonStackProps(
			localization.buttonKey,
			style.Tokens.Size.Size_1200,
			mergedProps.onButtonClick,
			mergedProps.isButtonDisabled,
			localization.extraButtonKey,
			mergedProps.onExtraButtonClick,
			mergedProps.isExtraButtonDisabled
		),
		onCloseClicked = mergedProps.onClose,
		middleContent = function()
			return React.createElement("Frame", {
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.new(1, 0, 0, 0),
			}, {
				BodyText = React.createElement("TextLabel", {
					LayoutOrder = 0,
					BackgroundTransparency = 1,
					Text = localization.descriptionKey,
					TextSize = baseSize,
					TextColor3 = style.Theme.TextDefault.Color,
					TextTransparency = style.Theme.TextDefault.Transparency,
					FontFace = normalizeFontFace(style.Tokens.Typography.BodyLarge.Font),
					TextXAlignment = Enum.TextXAlignment.Left,
					TextWrapped = true,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					RichText = true,
				}),
			})
		end,
		footerContent = if not GetFFlagDisablePVUpsellDataConsent()
			then function()
				return React.createElement("Frame", {
					BackgroundTransparency = 1,
					AutomaticSize = Enum.AutomaticSize.Y,
					Size = UDim2.new(1, 0, 0, 0),
				}, {
					ContentPadding = React.createElement("UIPadding", {
						PaddingTop = UDim.new(0, style.Tokens.Size.Size_300),
					}),
					ListLayout = React.createElement("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						Padding = UDim.new(0, style.Tokens.Size.Size_150),
					}),
					LegalTextContainer = if mergedProps.requireLegalTextCheckbox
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
								onActivated = setIsChecked,
								isChecked = isChecked,
								label = "",
							}),
							LegalText = React.createElement("TextLabel", {
								BackgroundTransparency = 1,
								Text = localization.legalTextKey,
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
						else (mergedProps.alwaysShowLegalText or mergedProps.countryCode.prefix == "1") and React.createElement("TextLabel", {
							LayoutOrder = 3,
							BackgroundTransparency = 1,
							Text = localization.legalTextKey,
							TextSize = baseSize * relativeSize,
							TextColor3 = style.Theme.TextDefault.Color,
							TextTransparency = style.Theme.TextDefault.Transparency,
							FontFace = normalizeFontFace(style.Tokens.Typography.BodyLarge.Font),
							TextXAlignment = Enum.TextXAlignment.Left,
							TextWrapped = true,
							Size = UDim2.new(1, 0, 0, 0),
							AutomaticSize = Enum.AutomaticSize.Y,
						}),
					LegalButtonsContainer = mergedProps.countryCode.prefix == "1" and React.createElement("Frame", {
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
							text = localization.termsOfUseKey,
							onActivated = mergedProps.onTermsOfUseClick,
							layoutOrder = 5,
							fontStyle = "CaptionBody",
							size = UDim2.fromScale(0.2, 0.2),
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
							text = localization.privacyPolicyKey,
							onActivated = mergedProps.onPrivacyPolicyClick,
							layoutOrder = 7,
							fontStyle = "CaptionBody",
						}),
					}),
				})
			end
			else function()
				return nil
			end,
	})
end

return InGameEntryView