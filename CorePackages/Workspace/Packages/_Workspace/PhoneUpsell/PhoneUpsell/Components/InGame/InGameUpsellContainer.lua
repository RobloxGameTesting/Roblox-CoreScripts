local PhoneUpsell = script:FindFirstAncestor("PhoneUpsell")
local parent = PhoneUpsell.Parent

local usePhoneVerificationUpsellProps = require(PhoneUpsell.Components.usePhoneVerificationUpsellProps)

local React = require(parent.React)
local Roact = require(parent.Roact)

local LuauPolyfill = require(parent.LuauPolyfill)
local mergeProps = require(PhoneUpsell.Utils.mergeProps)

local PhoneVerificationUpsellState = require(PhoneUpsell.Components.PhoneVerificationUpsellState)
local InGameEntryView = require(PhoneUpsell.Components.InGame.InGameEntryView)
local InGameAddPhoneView = require(PhoneUpsell.Components.InGame.InGameAddPhoneView)
local InGameVerifyPhoneView = require(PhoneUpsell.Components.InGame.InGameVerifyPhoneView)

local GetFFlagLuaUsePhoneNumberTextTypeForPhoneUpsell = require(PhoneUpsell.Flags.GetFFlagLuaUsePhoneNumberTextTypeForPhoneUpsell)
local GetFFlagPhoneUseParentSizeForScreenSize = require(PhoneUpsell.Flags.GetFFlagPhoneUseParentSizeForScreenSize)
local GetFFlagFixIosOtpAutofill = require(PhoneUpsell.Flags.GetFFlagFixIosOtpAutofill)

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

local function InGameUpsellContainer(p)
	local mergedProps = mergeProps(v, p)

	local phoneVerificationUpsellProps = usePhoneVerificationUpsellProps(mergedProps)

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
				and React.createElement(InGameEntryView, {
					screenSize = phoneVerificationUpsellProps.screenSize,
					onClose = phoneVerificationUpsellProps.handleCloseClick,
					titleKey = mergedProps.entryConfig.titleKey,
					descriptionKey = mergedProps.entryConfig.descriptionKey,
					buttonKey = mergedProps.entryConfig.buttonKey,
					onButtonClick = phoneVerificationUpsellProps.proceedToAddPhone,
					extraButtonKey = mergedProps.entryConfig.extraButtonConfig.extraButtonKey,
					onExtraButtonClick = mergedProps.closeUpsell,
					countryCode = phoneVerificationUpsellProps.countryCode,
					onTermsOfUseClick = phoneVerificationUpsellProps.navigateToSMSTerms,
					onPrivacyPolicyClick = phoneVerificationUpsellProps.navigateToPrivacy,
					legalTextKey = mergedProps.entryConfig.legalTextKey,
				}),
			AddPhone = phoneVerificationUpsellProps.phoneUpsellState == PhoneVerificationUpsellState.AddPhone
				and React.createElement(InGameAddPhoneView, {
					screenSize = phoneVerificationUpsellProps.screenSize,
					countryCode = phoneVerificationUpsellProps.countryCode,
					setCountryCode = phoneVerificationUpsellProps.setCountryCode,
					phoneNumber = phoneVerificationUpsellProps.phoneNumber,
					errorMessage = phoneVerificationUpsellProps.addPhoneErrorMessage,
					isDisabled = phoneVerificationUpsellProps.isDisabled,
					onPhoneNumberTextChange = phoneVerificationUpsellProps.onPhoneNumberTextChange,
					onSetPhoneNumber = phoneVerificationUpsellProps.handleSetPhone,
					onClose = phoneVerificationUpsellProps.handleCloseClick,
					onCountryCodeSelectorClick = phoneVerificationUpsellProps.onCountryCodeSelectorClick,
					isKeyboardShowing = phoneVerificationUpsellProps.isKeyboardShowing,
					keyboardHeight = phoneVerificationUpsellProps.onScreenKeyboardHeight,
					titleKey = mergedProps.addPhoneTitleKey,
					buttonKey = mergedProps.addPhoneButtonKey,
					extraButtonKey = "Feature.VerificationUpsell.Action.NotNow",
					onExtraButtonClick = mergedProps.closeUpsell,
					usePhoneNumberTextType = GetFFlagLuaUsePhoneNumberTextTypeForPhoneUpsell()
						and phoneVerificationUpsellProps.isPhoneNumberTextTypeEnabled,
					descriptionKey = mergedProps.addPhoneDescriptionKey,
					legalTextKey = mergedProps.addPhoneLegalTextKey,
					onPhoneInputFocus = phoneVerificationUpsellProps.onPhoneInputFocus,
				}),
			VerifyPhone = phoneVerificationUpsellProps.phoneUpsellState == PhoneVerificationUpsellState.VerifyPhone
				and React.createElement(InGameVerifyPhoneView, {
					screenSize = phoneVerificationUpsellProps.screenSize,
					phoneNumber = phoneVerificationUpsellProps.phoneNumber,
					prefix = phoneVerificationUpsellProps.countryCode.prefix,
					code = phoneVerificationUpsellProps.code,
					errorMessage = phoneVerificationUpsellProps.verifyPhoneErrorMessage,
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
					extraButtonKey = "Feature.VerificationUpsell.Action.EditPhoneNumber",
					onExtraButtonClick = phoneVerificationUpsellProps.returnToAddPhone,
				}),
		}
	)
end

return InGameUpsellContainer