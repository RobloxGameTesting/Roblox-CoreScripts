local PhoneUpsell = script:FindFirstAncestor("PhoneUpsell")
local parent = PhoneUpsell.Parent

local usePhoneVerificationUpsellProps = require(PhoneUpsell.Components.usePhoneVerificationUpsellProps)

local React = require(parent.React)
local Roact = require(parent.Roact)

local LuauPolyfill = require(parent.LuauPolyfill)
local mergeProps = require(PhoneUpsell.Utils.mergeProps)

local PhoneVerificationUpsellState = require(PhoneUpsell.Components.PhoneVerificationUpsellState)
local EntryView = require(PhoneUpsell.Components.EntryView)
local AddPhoneView = require(PhoneUpsell.Components.AddPhoneView)
local VerifyPhoneView = require(PhoneUpsell.Components.VerifyPhoneView)
local PhoneVerificationStatusOverlay = require(PhoneUpsell.Components.PhoneVerificationStatusOverlay)

local Foundation = require(parent.Foundation)
local IconSize = Foundation.Enums.IconSize
local Loading = Foundation.Loading

local GetFFlagLuaUsePhoneNumberTextTypeForPhoneUpsell = require(PhoneUpsell.Flags.GetFFlagLuaUsePhoneNumberTextTypeForPhoneUpsell)
local GetFFlagPhoneUseParentSizeForScreenSize = require(PhoneUpsell.Flags.GetFFlagPhoneUseParentSizeForScreenSize)
local GetFFlagDisableVerifyPhoneViewOnSuccess = require(PhoneUpsell.Flags.GetFFlagDisableVerifyPhoneViewOnSuccess)
local GetFFlagFixIosOtpAutofill = require(PhoneUpsell.Flags.GetFFlagFixIosOtpAutofill)

local FFlagHomePhoneVerificationUpsellNewCopy = require(parent.SharedFlags).FFlagHomePhoneVerificationUpsellNewCopy

local function fn() end

local v = {
	onSuccess = fn,
	onFailure = fn,
	onCancelled = fn,
	origin = "",
	eventContext = "",
	addPhoneTitleKey = "Feature.VerificationUpsell.Action.AddPhone",
	addPhoneDescriptionKey = "Feature.VerificationUpsell.Description.VerificationCodeSmsFeesMayApply",
	extraButtonTextKey = "",
	onExtraButtonClick = fn,
	shouldAutofillAndroidPhoneNumberAtLaunch = false,
	isOTPInputTypeEnabled = false,
	isPhoneNumberTextTypeEnabled = false,
	alwaysShowAddPhoneLegalText = false,
	requireAddPhoneLegalTextCheckbox = false,
	closeUpsell = fn,
	showWebpage = function(_) end,
}

local function UpsellContainer(p)
	local mergedProps = mergeProps(v, p)

	local phoneVerificationUpsellProps = usePhoneVerificationUpsellProps(mergedProps)

	local image = React.createElement(Loading, {
		size = IconSize.Large,
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
	})

	return React.createElement(
		GetFFlagPhoneUseParentSizeForScreenSize() and "Frame" or React.Fragment,
		if GetFFlagPhoneUseParentSizeForScreenSize() then {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			[Roact.Change.AbsoluteSize] = function(guiObject)
				phoneVerificationUpsellProps.setParentSize(guiObject.AbsoluteSize)
			end,
		} else nil,
		{
			Entry = phoneVerificationUpsellProps.phoneUpsellState == PhoneVerificationUpsellState.Entry
				and mergedProps.entryConfig
				and React.createElement(EntryView, {
					screenSize = phoneVerificationUpsellProps.screenSize,
					onClose = phoneVerificationUpsellProps.handleCloseClick,
					titleKey = mergedProps.entryConfig.titleKey,
					descriptionKey = mergedProps.entryConfig.descriptionKey,
					buttonKey = mergedProps.entryConfig.buttonKey,
					onButtonClick = phoneVerificationUpsellProps.proceedToAddPhone,
					extraButtonKey = mergedProps.entryConfig.extraButtonConfig.extraButtonKey,
					onExtraButtonClick = mergedProps.entryConfig.extraButtonConfig.onExtraButtonClick,
				}),
			AddPhone = phoneVerificationUpsellProps.phoneUpsellState == PhoneVerificationUpsellState.AddPhone
				and React.createElement(AddPhoneView, {
					screenSize = phoneVerificationUpsellProps.screenSize,
					countryCode = phoneVerificationUpsellProps.countryCode,
					setCountryCode = phoneVerificationUpsellProps.setCountryCode,
					phoneNumber = phoneVerificationUpsellProps.phoneNumber,
					errorMessage = phoneVerificationUpsellProps.addPhoneErrorMessage,
					isDisabled = phoneVerificationUpsellProps.isDisabled,
					onPhoneNumberTextChange = phoneVerificationUpsellProps.onPhoneNumberTextChange,
					onSetPhoneNumber = phoneVerificationUpsellProps.handleSetPhone,
					onClose = phoneVerificationUpsellProps.handleCloseClick,
					onTermsOfUseClick = phoneVerificationUpsellProps.navigateToSMSTerms,
					onPrivacyPolicyClick = phoneVerificationUpsellProps.navigateToPrivacy,
					onPhoneInputFocus = phoneVerificationUpsellProps.onPhoneInputFocus,
					onCountryCodeSelectorClick = phoneVerificationUpsellProps.onCountryCodeSelectorClick,
					isKeyboardShowing = phoneVerificationUpsellProps.isKeyboardShowing,
					keyboardHeight = phoneVerificationUpsellProps.onScreenKeyboardHeight,
					usePhoneNumberTextType = GetFFlagLuaUsePhoneNumberTextTypeForPhoneUpsell()
						and phoneVerificationUpsellProps.isPhoneNumberTextTypeEnabled,
					titleKey = mergedProps.addPhoneTitleKey,
					descriptionKey = mergedProps.addPhoneDescriptionKey,
					buttonKey = mergedProps.addPhoneButtonKey,
					legalTextKey = mergedProps.addPhoneLegalTextKey,
					extraButtonKey = mergedProps.extraButtonTextKey,
					onExtraButtonClick = mergedProps.onExtraButtonClick,
					alwaysShowLegalText = mergedProps.alwaysShowAddPhoneLegalText,
					requireLegalTextCheckbox = mergedProps.requireAddPhoneLegalTextCheckbox,
					disableLegalText = mergedProps.disableLegalText,
					shouldShowVerificationText =
						if FFlagHomePhoneVerificationUpsellNewCopy then mergedProps.shouldShowVerificationText else nil,
				}),

			VerifyPhone = phoneVerificationUpsellProps.phoneUpsellState == PhoneVerificationUpsellState.VerifyPhone
				and React.createElement(VerifyPhoneView, {
					screenSize = phoneVerificationUpsellProps.screenSize,
					phoneNumber = phoneVerificationUpsellProps.phoneNumber,
					prefix = phoneVerificationUpsellProps.countryCode.prefix,
					code = phoneVerificationUpsellProps.code,
					errorMessage = phoneVerificationUpsellProps.verifyPhoneErrorMessage,
					isDisabled = if GetFFlagDisableVerifyPhoneViewOnSuccess()
						then phoneVerificationUpsellProps.isDisabled
						else nil,

					onCodeTextChange = phoneVerificationUpsellProps.onCodeTextChange,
					onResendPhoneCode = phoneVerificationUpsellProps.handleResendCode,
					onClose = phoneVerificationUpsellProps.handleCloseClick,
					returnToAddPhone = phoneVerificationUpsellProps.returnToAddPhone,
					onCodeInputFocus = phoneVerificationUpsellProps.onCodeInputFocus,
					isKeyboardShowing = phoneVerificationUpsellProps.isKeyboardShowing,
					keyboardHeight = phoneVerificationUpsellProps.onScreenKeyboardHeight,
					useOTPInputType = if GetFFlagFixIosOtpAutofill()
						then phoneVerificationUpsellProps.isOTPInputTypeEnabled
						else mergedProps.isOTPInputTypeEnabled,
					extraButtonKey = mergedProps.verifyPhoneExtraButtonKey,
					onExtraButtonClick = mergedProps.onVerifyPhoneExtraButtonClick,
				}),
			LoadingOverlay = phoneVerificationUpsellProps.isLoading
				and React.createElement(PhoneVerificationStatusOverlay, {
					image = image,
					text = phoneVerificationUpsellProps.verifyingKey,
				}),
		}
	)
end

return UpsellContainer