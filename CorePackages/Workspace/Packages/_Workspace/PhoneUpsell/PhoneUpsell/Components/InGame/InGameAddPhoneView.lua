local PhoneUpsell = script:FindFirstAncestor("PhoneUpsell")
local UserInputService = game:GetService("UserInputService")
local parent = PhoneUpsell.Parent

local React = require(parent.React)
local Roact = require(parent.Roact)
local UIBlox = require(parent.UIBlox)
local AuthCommon = require(parent.AuthCommon)
local Style = require(parent.Style)
local Foundation = require(parent.Foundation)

local normalizeFontFace = Foundation.Utility.normalizeFontFace
local useStyle = UIBlox.Core.Style.useStyle
local useLocalization = require(parent.Localization).Hooks.useLocalization
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local mergeProps = require(PhoneUpsell.Utils.mergeProps)
local TextField = UIBlox.App.Input.TextField
local CountryCodeButton = require(PhoneUpsell.Components.InGame.CountryCodeButton)
local CountryCodeDropdownContainer = AuthCommon.Components.InGame.CountryCodeDropdownContainer
local useExternalEvent = require(parent.RoactUtils).Hooks.useExternalEvent

local GetFFlagAddMorePhoneUpsellEvents = require(parent.SharedFlags).GetFFlagAddMorePhoneUpsellEvents
local FFlagInExperienceAddPhoneViewNewCopy = require(parent.SharedFlags).FFlagInExperienceAddPhoneViewNewCopy

local vector2 = Vector2.new(10000, 10000)

local v = {
	alwaysShowLegalText = false,
	requireLegalTextCheckbox = false,
	buttonKey = FFlagInExperienceAddPhoneViewNewCopy and "Feature.AccountSettings.Action.Verify"
		or "Feature.VerificationUpsell.Action.Next",
	legalTextKey = "Feature.VerificationUpsell.Description.ShortCodeLegalDisclaimerUA",
	prefix = "1",
}

local function getButtonStackProps(text: string, onActivated, isDisabled: boolean, text2: string, onActivated2)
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
	return {
		buttonHeight = 48,
		buttons = buttons,
	}
end

local function InGameAddPhoneView(p)
	local mergedProps = mergeProps(v, p)

	local v2
	if FFlagInExperienceAddPhoneViewNewCopy then
		v2 = {
			phoneNumberKey = "Feature.VerificationUpsell.Label.PhoneNumber",
			disclaimerKey = "Feature.VerificationUpsell.Description.VerificationCodeSmsFeesMayApply",
			termsOfUseKey = "Feature.VerificationUpsell.Action.TermsOfUse",
			privacyPolicyKey = "Feature.VerificationUpsell.Action.PrivacyPolicy",
			subtitleKey = "Feature.AccountSettings.Description.AddPhoneNumber",
			phonePrivacyDisclaimerKey = "Feature.AccountSettings.Description.NotShownPublicly",
			titleKey = mergedProps.titleKey,
			descriptionKey = mergedProps.descriptionKey,
			buttonKey = mergedProps.buttonKey,
			legalTextKey = mergedProps.legalTextKey,
		}
	else
		v2 = {
			phoneNumberKey = "Feature.VerificationUpsell.Label.PhoneNumber",
			disclaimerKey = "Feature.VerificationUpsell.Description.VerificationCodeSmsFeesMayApply",
			termsOfUseKey = "Feature.VerificationUpsell.Action.TermsOfUse",
			privacyPolicyKey = "Feature.VerificationUpsell.Action.PrivacyPolicy",
			titleKey = mergedProps.titleKey,
			descriptionKey = mergedProps.descriptionKey,
			buttonKey = mergedProps.buttonKey,
			legalTextKey = mergedProps.legalTextKey,
		}
	end
	if mergedProps.extraButtonKey and mergedProps.extraButtonKey ~= "" then
		v2.extraButtonKey = mergedProps.extraButtonKey
	end

	local style = useStyle()
	local tokens = style.Tokens
	local bodyLarge = tokens.Typography.BodyLarge
	local font = bodyLarge.Font
	local fontSize = bodyLarge.FontSize

	local localization = useLocalization(v2)

	local baseSize = style.Font.BaseSize
	local relativeSize = style.Font.CaptionHeader.RelativeSize
	local isDisabled = mergedProps.isDisabled

	local small = tokens.Gap.Small
	local size_1200 = tokens.Size.Size_1200

	local prefix = mergedProps.countryCode.prefix
	local dropdownVisible, setDropdownVisible = React.useState(false)
	local x = Style.GetTextSize(prefix, fontSize, font, vector2).X
	local xOffset = math.max(x + 24, size_1200)
	local state, setState = React.useState(300)

	local function onAbsoluteSizeChanged(guiObject)
		setState(guiObject.AbsoluteSize.X)
	end

	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)

	local absolutePosition = Vector2.new(0, 0)
	local absolutePosition2 = Vector2.new(0, 0)
	local absolutePosition3 = Vector2.new(0, 0)

	if ref.current then
		absolutePosition = ref.current.AbsolutePosition
	end

	if ref2.current then
		absolutePosition2 = ref2.current.AbsolutePosition
	end

	if ref3.current then
		absolutePosition3 = ref3.current.AbsolutePosition
	end

	local maxHeight = mergedProps.screenSize.Y - (absolutePosition.Y + size_1200 + small - absolutePosition2.Y) - small

	maxHeight = math.min(maxHeight, 400)

	local callback = React.useCallback(function(p)
		local sum = size_1200 + small
		local flag = p.Position.X > absolutePosition3.X
			and p.Position.X < absolutePosition3.X + state
			and p.Position.Y > absolutePosition3.Y + sum
			and p.Position.Y < absolutePosition3.Y + sum + maxHeight

		local flag2 = p.Position.X > absolutePosition3.X
			and p.Position.X < absolutePosition3.X + xOffset
			and p.Position.Y > absolutePosition3.Y
			and p.Position.Y < absolutePosition3.Y + size_1200

		if dropdownVisible and not flag and not flag2 then
			setDropdownVisible(false)
		end
	end, {
		dropdownVisible,
		absolutePosition3,
		state,
		xOffset,
		size_1200,
	})

	useExternalEvent(UserInputService.InputBegan, callback)

	local err = mergedProps.errorMessage and mergedProps.errorMessage ~= ""

	local phoneInput = React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		[Roact.Ref] = ref,
	}, {
		ListLayout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			FillDirection = Enum.FillDirection.Vertical,
			Padding = UDim.new(0, tokens.Size.Size_200),
		}),
		PhoneInputContainer = React.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 0,
		}, {
			ListLayout = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, small),
			}),
			CountryCodeButton = React.createElement(CountryCodeButton, {
				countryPrefix = "+" .. prefix,
				onButtonClick = function()
					setDropdownVisible(not dropdownVisible)
					if GetFFlagAddMorePhoneUpsellEvents then
						mergedProps.onCountryCodeSelectorClick()
					end
				end,
				size = UDim2.new(0, xOffset, 0, tokens.Size.Size_1200),
				layoutOrder = 1,
				font = font,
				textSize = fontSize,
				forwardRef = ref3,
				error = err,
			}),
			PhoneInputBox = React.createElement(TextField, {
				text = mergedProps.phoneNumber,
				placeholder = "",
				required = true,
				onChange = function(text: string)
					mergedProps.onPhoneNumberTextChange({ Text = text })
				end,
				LayoutOrder = 2,
				width = UDim.new(1, -(xOffset + small)),
				error = err,
				textInputType =
					if mergedProps.usePhoneNumberTextType then Enum.TextInputType.Phone else Enum.TextInputType.Number,
				onFocusGained = if GetFFlagAddMorePhoneUpsellEvents() then mergedProps.onPhoneInputFocus else nil,
			}),
		}),
		ErrorText = err and React.createElement("TextLabel", {
			Text = mergedProps.errorMessage,
			TextTransparency = 0,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true,
			BackgroundTransparency = 1,
			TextColor3 = tokens.Color.System.Alert.Color3,
			FontFace = normalizeFontFace(tokens.Typography.BodyLarge.Font),
			TextSize = baseSize * style.Font.CaptionSmall.RelativeSize,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 1,
		}),
	})

	local addPhoneView = React.createElement(InteractiveAlert, {
		screenSize = mergedProps.screenSize,
		buttonStackInfo = getButtonStackProps(
			localization.buttonKey,
			mergedProps.onSetPhoneNumber,
			isDisabled,
			localization.extraButtonKey,
			mergedProps.onExtraButtonClick
		),
		position = mergedProps.isKeyboardShowing and UDim2.new(0.5, 0, 1, -mergedProps.keyboardHeight)
			or UDim2.fromScale(0.5, 0.5),
		anchorPoint = mergedProps.isKeyboardShowing and Vector2.new(0.5, 1) or nil,
		title = localization.titleKey,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		onCloseClicked = mergedProps.onClose,
		middleContent = if FFlagInExperienceAddPhoneViewNewCopy
			then function()
				return React.createElement("Frame", {
					BackgroundTransparency = 1,
					AutomaticSize = Enum.AutomaticSize.Y,
					Size = UDim2.new(1, 0, 0, 0),
				}, {
					AddPhoneViewFrame = React.createElement("Frame", {
						BackgroundTransparency = 1,
						AutomaticSize = Enum.AutomaticSize.Y,
						Size = UDim2.new(1, 0, 0, 0),
					}, {
						ListLayout = React.createElement("UIListLayout", {
							SortOrder = Enum.SortOrder.LayoutOrder,
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
							Padding = UDim.new(0, tokens.Size.Size_200),
						}),
						SubtitleText = React.createElement("TextLabel", {
							LayoutOrder = -1,
							BackgroundTransparency = 1,
							Text = localization.subtitleKey,
							TextSize = baseSize,
							TextColor3 = style.Theme.TextEmphasis.Color,
							TextTransparency = style.Theme.TextEmphasis.Transparency,
							FontFace = normalizeFontFace(tokens.Typography.BodyLarge.Font),
							TextXAlignment = Enum.TextXAlignment.Left,
							TextWrapped = true,
							Size = UDim2.new(1, 0, 0, 0),
							AutomaticSize = Enum.AutomaticSize.Y,
						}),
						PhoneInput = phoneInput,
						PhonePrivacyText = React.createElement("TextLabel", {
							LayoutOrder = 2,
							BackgroundTransparency = 1,
							Text = localization.phonePrivacyDisclaimerKey,
							TextSize = baseSize * relativeSize,
							TextColor3 = style.Theme.TextEmphasis.Color,
							TextTransparency = style.Theme.TextEmphasis.Transparency,
							FontFace = normalizeFontFace(tokens.Typography.BodyLarge.Font),
							TextXAlignment = Enum.TextXAlignment.Left,
							TextWrapped = true,
							Size = UDim2.new(1, 0, 0, 0),
							AutomaticSize = Enum.AutomaticSize.Y,
						}),
						PrivacyText = React.createElement("TextLabel", {
							LayoutOrder = 3,
							BackgroundTransparency = 1,
							Text = localization.disclaimerKey,
							TextSize = baseSize * relativeSize,
							TextColor3 = style.Theme.TextEmphasis.Color,
							TextTransparency = style.Theme.TextEmphasis.Transparency,
							FontFace = normalizeFontFace(tokens.Typography.BodyLarge.Font),
							TextXAlignment = Enum.TextXAlignment.Left,
							TextWrapped = true,
							Size = UDim2.new(1, 0, 0, 0),
							AutomaticSize = Enum.AutomaticSize.Y,
						}),
					}),
				})
			end
			else function()
				return React.createElement("Frame", {
					BackgroundTransparency = 1,
					AutomaticSize = Enum.AutomaticSize.Y,
					Size = UDim2.new(1, 0, 0, 0),
				}, {
					AddPhoneViewFrame = React.createElement("Frame", {
						BackgroundTransparency = 1,
						AutomaticSize = Enum.AutomaticSize.Y,
						Size = UDim2.new(1, 0, 0, 0),
					}, {
						ListLayout = React.createElement("UIListLayout", {
							SortOrder = Enum.SortOrder.LayoutOrder,
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
							Padding = UDim.new(0, tokens.Size.Size_200),
						}),
						PhoneInput = phoneInput,
						PrivacyText = React.createElement("TextLabel", {
							LayoutOrder = 2,
							BackgroundTransparency = 1,
							Text = localization.disclaimerKey,
							TextSize = baseSize * relativeSize,
							TextColor3 = style.Theme.TextEmphasis.Color,
							TextTransparency = style.Theme.TextEmphasis.Transparency,
							FontFace = normalizeFontFace(tokens.Typography.BodyLarge.Font),
							TextXAlignment = Enum.TextXAlignment.Left,
							TextWrapped = true,
							Size = UDim2.new(1, 0, 0, 0),
							AutomaticSize = Enum.AutomaticSize.Y,
						}),
					}),
				})
			end,
	})

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		BorderSizePixel = 0,
		[Roact.Ref] = ref2,
	}, {
		AddPhoneView = addPhoneView,
		CountryCodeSelectorFrame = React.createElement("Frame", {
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(0, state - 24, 0, 0),
			ZIndex = 2,
			BorderSizePixel = 0,
			Position = UDim2.new(
				0,
				absolutePosition.X - absolutePosition2.X,
				0,
				absolutePosition.Y + size_1200 + small - absolutePosition2.Y
			),
		}, {
			CountryCodeDropdown = React.createElement(CountryCodeDropdownContainer, {
				dropdownVisible = dropdownVisible,
				position = UDim2.new(0, 0, 0, 0),
				maxHeight = maxHeight,
				onCountryCodeSelected = function(countryCode)
					mergedProps.setCountryCode(countryCode)
					setDropdownVisible(false)
				end,
			}),
		}),
	})
end

return InGameAddPhoneView