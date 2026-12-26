local PhoneUpsell = script:FindFirstAncestor("PhoneUpsell")
local parent = PhoneUpsell.Parent
local UserInputService = game:GetService("UserInputService")

local React = require(parent.React)
local Roact = require(parent.Roact)
local RoactRodux = require(parent.RoactRodux)
local Cryo = require(parent.Cryo)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useSignalState = require(parent.SignalsReact).useSignalState
local FFlagUseSignalsForCountryCodeList = require(parent.SharedFlags).FFlagUseSignalsForCountryCodeList
local getCountryCodeListStore = require(parent.AuthCommon).Stores.GetCountryCodeListStore

local LuauPolyfill = require(parent.LuauPolyfill)
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local RoactServices = require(parent.RoactServices).RoactServices
local EventStreamConstants = require(PhoneUpsell.DuplicateAnalytics.EventStreamConstants)
local RoactAnalyticsAuthEvents = require(PhoneUpsell.DuplicateAnalytics.RoactAnalyticsAuthEvents)
local debounce = require(PhoneUpsell.Utils.debounce)
local mergeProps = require(PhoneUpsell.Utils.mergeProps)

local PhoneVerificationUpsellState = require(PhoneUpsell.Components.PhoneVerificationUpsellState)
local EntryView = require(PhoneUpsell.Components.EntryView)
local AddPhoneView = require(PhoneUpsell.Components.AddPhoneView)
local VerifyPhoneView = require(PhoneUpsell.Components.VerifyPhoneView)
local PhoneVerificationStatusOverlay = require(PhoneUpsell.Components.PhoneVerificationStatusOverlay)

local Foundation = require(parent.Foundation)
local IconSize = Foundation.Enums.IconSize
local Loading = Foundation.Loading

local useLocalization = require(parent.Localization).Hooks.useLocalization

local SetPhoneNumber = require(PhoneUpsell.Thunks.SetPhoneNumber)
local VerifyPhoneCode = require(PhoneUpsell.Thunks.VerifyPhoneCode)
local ResendPhoneCode = require(PhoneUpsell.Thunks.ResendPhoneCode)
local setIsPhoneVerified = require(parent.ContactImporter).Actions.SetIsPhoneVerified

local GetPrefixAndNationalNumberFromRawPhoneAndDefaultPrefix = require(PhoneUpsell.Utils.GetPrefixAndNationalNumberFromRawPhoneAndDefaultPrefix)

local RoactAppExperiment = require(parent.RoactAppExperiment)
local GetFStringAndroidPhoneVerificationLayer = require(parent.SharedFlags).GetFStringAndroidPhoneVerificationLayer
local GetFStringIOSPhoneVerificationLayer = require(parent.SharedFlags).GetFStringIOSPhoneVerificationLayer

local GetFFlagLuaUsePhoneNumberTextTypeForPhoneUpsell = require(PhoneUpsell.Flags.GetFFlagLuaUsePhoneNumberTextTypeForPhoneUpsell)
local GetFFlagPhoneUseParentSizeForScreenSize = require(PhoneUpsell.Flags.GetFFlagPhoneUseParentSizeForScreenSize)

local function fn() end

local mergeProps2 = mergeProps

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

local PhoneVerificationUpsellState2 = PhoneVerificationUpsellState
local v2 = { name = "United States", code = "US", prefix = "1", localizedName = "United States" }
local useLocalization2 = useLocalization
local IdentityProtocol = require(parent.IdentityProtocol).IdentityProtocol
local GetPrefixAndNationalNumberFromRawPhoneAndDefaultPrefix2 = GetPrefixAndNationalNumberFromRawPhoneAndDefaultPrefix
local UserInputService2 = UserInputService
local useSelector2 = useSelector
local EventStreamConstants2 = EventStreamConstants
local debounce2 = debounce
local Loading2 = Loading
local IconSize2 = IconSize
local GetFFlagPhoneUseParentSizeForScreenSize2 = GetFFlagPhoneUseParentSizeForScreenSize
local Roact2 = Roact
local EntryView2 = EntryView
local AddPhoneView2 = AddPhoneView
local GetFFlagLuaUsePhoneNumberTextTypeForPhoneUpsell2 = GetFFlagLuaUsePhoneNumberTextTypeForPhoneUpsell
local VerifyPhoneView2 = VerifyPhoneView
local PhoneVerificationStatusOverlay2 = PhoneVerificationStatusOverlay

local function PhoneVerificationUpsellOverlay(p)
	local mergedProps = mergeProps2(v, p)
	local state, setState = React.useState(
		if mergedProps.entryConfig then PhoneVerificationUpsellState2.Entry else PhoneVerificationUpsellState2.AddPhone
	)
	local phoneNumber, setPhoneNumber = React.useState("")
	local countryCode, setCountryCode = React.useState(v2)
	local state2, setState2 = React.useState(false)
	local code, setCode = React.useState("")
	local state3, setState3 = React.useState("")
	local errorMessage, setErrorMessage = React.useState("")
	local errorMessage2, setErrorMessage2 = React.useState("")
	local result = React.useState(false)
	local current, setCurrent = React.useState(false)
	local isDisabled, setIsDisabled = React.useState(false)
	local isKeyboardShowing, setIsKeyboardShowing = React.useState(false)
	local keyboardHeight, setKeyboardHeight = React.useState(0)
	local state4, setState4 = React.useState(Vector2.new(400, 400))
	local ref = React.useRef(false)

	local localization = useLocalization2({
		verifyingKey = "Feature.VerificationUpsell.Label.Verifying",
		invalidPhoneFormatKey = "Feature.VerificationUpsell.Response.ErrorPhoneFormatInvalid",
		invalidPhoneNumberKey = "Feature.VerificationUpsell.Response.InvalidPhoneNumberError",
		invalidVerificationCodeKey = "Feature.VerificationUpsell.Message.InvalidSmsCode",
		tooManyAccountsKey = "Feature.VerificationUpsell.Response.PhoneHasTooManyAssociatedAccounts",
		tooManyAttemptsKey = "Feature.VerificationUpsell.Response.TooManyAttemptsTryAgainLater",
		genericErrorKey = "Feature.VerificationUpsell.Response.ErrorTryAgain",
	})

	local onScreenKeyboardVisibleChangedConnection

	React.useEffect(function()
		if not state2 and mergedProps.countryCodeList and #mergedProps.countryCodeList > 0 then
			for _, countryCode in mergedProps.countryCodeList do
				if countryCode.isDefault then
					setCountryCode(countryCode)
				end
			end

			setState2(true)
		end
	end, { mergedProps.countryCodeList, state2 })

	local function fn2() -- 2 equivalent calls inferred from this helper
		local default = IdentityProtocol.default
		default:supportsGetPhoneNumber():andThen(function(flag: boolean?)
			print("PhoneVerification: Autofill phone number supported: {}!", flag)
			if not flag then
				return
			end
			mergedProps.authEventAnalytics.reportModalActionWithSection(
				mergedProps.eventContext,
				"phoneAutofillEligible",
				"autofill",
				mergedProps.origin,
				state
			)
			local phoneNumber = default:getPhoneNumber()
			if not phoneNumber then
				return
			end
			phoneNumber:andThen(function(kind: string?)
				if kind and kind ~= "" then
					local prefixAndNationalNumber, v = GetPrefixAndNationalNumberFromRawPhoneAndDefaultPrefix2(
						kind,
						countryCode.prefix
					)

					if prefixAndNationalNumber == v2.prefix then
						mergedProps.authEventAnalytics.reportModalActionWithSection(
							mergedProps.eventContext,
							"phoneAutofillUSFound",
							"autofill",
							mergedProps.origin,
							state
						)
					end
					setPhoneNumber(v)

					mergedProps.authEventAnalytics.reportModalActionWithSection(
						mergedProps.eventContext,
						"phoneAutofillSuccess",
						"autofill",
						mergedProps.origin,
						state
					)
				else
					mergedProps.authEventAnalytics.reportModalActionWithSection(
						mergedProps.eventContext,
						"phoneAutofillNull",
						"autofill",
						mergedProps.origin,
						state
					)
				end
			end)
		end)
	end

	local function fn3() -- 1 equivalent call inferred from this helper
		local default = IdentityProtocol.default
		default:supportsGetSMSOTP():andThen(function(flag: boolean?)
			print("PhoneVerification: Autofill OTP supported: {}!", flag)
			if flag then
				mergedProps.authEventAnalytics.reportModalActionWithSection(
					mergedProps.eventContext,
					"codeAutofillEligible",
					"autofill",
					mergedProps.origin,
					state
				)
				local smsotp = default:getSMSOTP()
				if smsotp then
					smsotp:andThen(function(kind: string?)
						if kind and kind ~= "" then
							setCode(kind)
							setState3(kind)
							mergedProps.authEventAnalytics.reportModalActionWithSection(
								mergedProps.eventContext,
								"codeAutofillSuccess",
								"autofill",
								mergedProps.origin,
								state
							)
						end
					end)
				end
			end
		end)
	end

	React.useEffect(function()
		return function()
			ref.current = current
		end
	end, { current })

	React.useEffect(function()
		onScreenKeyboardVisibleChangedConnection = UserInputService2:GetPropertyChangedSignal("OnScreenKeyboardVisible")
			:Connect(function()
				setIsKeyboardShowing(UserInputService2.OnScreenKeyboardVisible)
				setKeyboardHeight(
					UserInputService2.OnScreenKeyboardVisible and UserInputService2.OnScreenKeyboardSize.Y or 0
				)
			end)
		mergedProps.authEventAnalytics.reportModalShownWithSection(
			mergedProps.eventContext,
			mergedProps.origin,
			PhoneVerificationUpsellState2.AddPhone
		)
		if mergedProps.isAutofillPhoneNumberEnabled then
			fn2() -- inferred equivalent call
		end

		return function()
			if onScreenKeyboardVisibleChangedConnection then
				onScreenKeyboardVisibleChangedConnection:Disconnect()
			end
			onScreenKeyboardVisibleChangedConnection = nil
			if not ref.current then
				mergedProps.onCancelled()
			end
		end
	end, {})

	local result2 = useSelector2(function(p)
		return p.ScreenSize
	end)

	local function handleCloseClick()
		mergedProps.authEventAnalytics.reportModalDismissedWithSection(
			mergedProps.eventContext,
			mergedProps.origin,
			state
		)
		mergedProps.closeUpsell()
	end

	local function handlePhoneErrors(errorCode: number?) -- 3 equivalent calls inferred from this helper
		if errorCode == 2 then
			return localization.invalidPhoneFormatKey
		elseif errorCode == 6 then
			return localization.tooManyAttemptsKey
		elseif errorCode == 7 then
			return localization.invalidVerificationCodeKey
		elseif errorCode == 8 then
			return localization.invalidPhoneNumberKey
		elseif errorCode == 9 then
			return localization.tooManyAccountsKey
		end
		return localization.genericErrorKey
	end

	local function handleSetPhone()
		setIsDisabled(true)
		local result = mergedProps.setPhoneNumber(
			mergedProps.networking,
			countryCode.code,
			countryCode.prefix,
			phoneNumber
		)
		if result then
			result:andThen(function()
				setState(PhoneVerificationUpsellState2.VerifyPhone)
				setIsDisabled(false)
				mergedProps.authEventAnalytics.reportModalShownWithSection(
					mergedProps.eventContext,
					mergedProps.origin,
					PhoneVerificationUpsellState2.VerifyPhone
				)

				if mergedProps.isAutofillSMSOtpEnabled then
					fn3() -- inferred equivalent call
				end
			end)
				:catch(function(err)
					if not err then
						mergedProps.authEventAnalytics.reportModalShownWithSectionAndError(
							mergedProps.eventContext,
							EventStreamConstants2.Field.ErrorMessage,
							mergedProps.origin,
							PhoneVerificationUpsellState2.AddPhone,
							""
						)
						setErrorMessage(localization.genericErrorKey)
					elseif err.PhoneRegexFailed then
						mergedProps.authEventAnalytics.reportModalShownWithSectionAndError(
							mergedProps.eventContext,
							EventStreamConstants2.Field.ErrorMessage,
							mergedProps.origin,
							PhoneVerificationUpsellState2.AddPhone,
							""
						)
						setErrorMessage(localization.invalidPhoneFormatKey)
					else
						mergedProps.authEventAnalytics.reportModalShownWithSectionAndError(
							mergedProps.eventContext,
							EventStreamConstants2.Field.ErrorMessage,
							mergedProps.origin,
							PhoneVerificationUpsellState2.AddPhone,
							err.ErrorCode
						)
						setErrorMessage(handlePhoneErrors(err.ErrorCode)) -- inferred equivalent call
					end
					setIsDisabled(false)
				end)
		end
		mergedProps.authEventAnalytics.reportInteractWithActionAndSection(
			mergedProps.eventContext,
			"",
			"",
			mergedProps.origin,
			EventStreamConstants2.Button.Continue,
			PhoneVerificationUpsellState2.AddPhone
		)
	end

	local function handleVerifyPhone()
		setIsDisabled(true)
		local result = mergedProps.verifyPhoneCode(mergedProps.networking, state3)
		if result then
			result:andThen(function()
				setCurrent(true)
			end)
				:catch(function(err)
					if err then
						mergedProps.authEventAnalytics.reportModalShownWithSectionAndError(
							mergedProps.eventContext,
							EventStreamConstants2.Field.ErrorMessage,
							mergedProps.origin,
							PhoneVerificationUpsellState2.VerifyPhone,
							err.ErrorCode
						)
						setErrorMessage2(handlePhoneErrors(err.ErrorCode)) -- inferred equivalent call
					else
						mergedProps.authEventAnalytics.reportModalShownWithSectionAndError(
							mergedProps.eventContext,
							EventStreamConstants2.Field.ErrorMessage,
							mergedProps.origin,
							PhoneVerificationUpsellState2.VerifyPhone,
							""
						)
						setErrorMessage2(localization.genericErrorKey)
					end

					setIsDisabled(false)
				end)
		end
		mergedProps.authEventAnalytics.reportInteractWithActionAndSection(
			mergedProps.eventContext,
			"",
			"",
			mergedProps.origin,
			EventStreamConstants2.Button.AutoSubmit,
			PhoneVerificationUpsellState2.VerifyPhone
		)
	end

	local function handleResendCode()
		local resendPhoneCode = mergedProps.resendPhoneCode(mergedProps.networking)
		if resendPhoneCode then
			resendPhoneCode:andThen(function() end):catch(function(err)
				if err then
					mergedProps.authEventAnalytics.reportModalShownWithSectionAndError(
						mergedProps.eventContext,
						EventStreamConstants2.Field.ErrorMessage,
						mergedProps.origin,
						PhoneVerificationUpsellState2.VerifyPhone,
						err.ErrorCode
					)
					setErrorMessage2(handlePhoneErrors(err.ErrorCode)) -- inferred equivalent call
				else
					mergedProps.authEventAnalytics.reportModalShownWithSectionAndError(
						mergedProps.eventContext,
						EventStreamConstants2.Field.ErrorMessage,
						mergedProps.origin,
						PhoneVerificationUpsellState2.VerifyPhone,
						""
					)
					setErrorMessage2(localization.genericErrorKey)
				end
			end)
		end
		mergedProps.authEventAnalytics.reportInteractWithActionAndSection(
			mergedProps.eventContext,
			"",
			"",
			mergedProps.origin,
			EventStreamConstants2.Button.ResendCode,
			PhoneVerificationUpsellState2.VerifyPhone
		)
	end

	local function returnToAddPhone()
		setState(PhoneVerificationUpsellState2.AddPhone)
		mergedProps.authEventAnalytics.reportInteractWithActionAndSection(
			mergedProps.eventContext,
			"",
			"",
			mergedProps.origin,
			EventStreamConstants2.Button.ChangePhoneNumber,
			PhoneVerificationUpsellState2.VerifyPhone
		)
	end

	local function proceedToAddPhone()
		setState(PhoneVerificationUpsellState2.AddPhone)
		mergedProps.authEventAnalytics.reportInteractWithActionAndSection(
			mergedProps.eventContext,
			"",
			"",
			mergedProps.origin,
			EventStreamConstants2.Button.Continue,
			PhoneVerificationUpsellState2.Entry
		)
	end

	local function navigateToSMSTerms()
		if not isDisabled then
			mergedProps.authEventAnalytics.reportModalActionWithSection(
				mergedProps.eventContext,
				EventStreamConstants2.Field.TermsOfService,
				"",
				mergedProps.origin,
				state
			)
			mergedProps.showWebpage("https://en.help.roblox.com/hc/articles/9483830673556-Roblox-SMS-Terms-of-Service")
		end
	end

	local function navigateToPrivacy()
		if not isDisabled then
			mergedProps.authEventAnalytics.reportModalActionWithSection(
				mergedProps.eventContext,
				EventStreamConstants2.Field.PrivacyPolicy,
				"",
				mergedProps.origin,
				state
			)
			mergedProps.showWebpage("https://en.help.roblox.com/hc/articles/115004630823")
		end
	end

	local function onPhoneNumberTextChange(guiObject)
		if not isDisabled then
			setErrorMessage("")
			setPhoneNumber(guiObject.Text)
		end
	end

	local function onCountryCodeSelectorClick()
		mergedProps.authEventAnalytics.reportInteractWithActionAndSection(
			mergedProps.eventContext,
			EventStreamConstants2.Field.CountryPrefix,
			EventStreamConstants2.ActionType.Focus,
			mergedProps.origin,
			"",
			PhoneVerificationUpsellState2.AddPhone
		)
	end

	local function onPhoneInputFocus()
		mergedProps.authEventAnalytics.reportInteractWithActionAndSection(
			mergedProps.eventContext,
			EventStreamConstants2.Field.PhoneNumber,
			EventStreamConstants2.ActionType.Focus,
			mergedProps.origin,
			"",
			PhoneVerificationUpsellState2.AddPhone
		)
		if not mergedProps.shouldAutofillAndroidPhoneNumberAtLaunch then
			fn2() -- inferred equivalent call
		end
	end

	local fn4 = debounce2(function(p)
		setState3(p)
	end, 0.5)

	local function onCodeTextChange(guiObject)
		local text = string.sub(guiObject.Text, 1, 6)
		if text ~= code then
			setErrorMessage2("")
		end
		setCode(text)
		fn4(text)
	end

	local function onCodeInputFocus()
		mergedProps.authEventAnalytics.reportInteractWithActionAndSection(
			mergedProps.eventContext,
			EventStreamConstants2.Field.VerificationCode,
			EventStreamConstants2.ActionType.Focus,
			mergedProps.origin,
			"",
			PhoneVerificationUpsellState2.VerifyPhone
		)
	end

	React.useEffect(function()
		if string.len(state3) == 6 then
			handleVerifyPhone()
		end
	end, { state3 })

	React.useEffect(function()
		if current then
			mergedProps.setIsPhoneVerified({ isPhoneVerified = true })
			mergedProps.authEventAnalytics.reportModalShownWithSection(
				mergedProps.eventContext,
				mergedProps.origin,
				PhoneVerificationUpsellState2.Success
			)
			mergedProps.onSuccess()
		end
	end, { current })

	local image = React.createElement(Loading2, {
		size = IconSize2.Large,
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
	})

	return React.createElement(
		GetFFlagPhoneUseParentSizeForScreenSize2() and "Frame" or React.Fragment,
		if GetFFlagPhoneUseParentSizeForScreenSize2() then {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			[Roact2.Change.AbsoluteSize] = function(guiObject)
				setState4(guiObject.AbsoluteSize)
			end,
		} else nil,
		{
			Entry = state == PhoneVerificationUpsellState2.Entry
				and mergedProps.entryConfig
				and React.createElement(EntryView2, {
					screenSize = if GetFFlagPhoneUseParentSizeForScreenSize2() then state4 else result2,
					onClose = handleCloseClick,
					titleKey = mergedProps.entryConfig.titleKey,
					descriptionKey = mergedProps.entryConfig.descriptionKey,
					buttonKey = mergedProps.entryConfig.buttonKey,
					onButtonClick = proceedToAddPhone,
					extraButtonKey = mergedProps.entryConfig.extraButtonConfig.extraButtonKey,
					onExtraButtonClick = mergedProps.entryConfig.extraButtonConfig.onExtraButtonClick,
				}),
			AddPhone = state == PhoneVerificationUpsellState2.AddPhone and React.createElement(AddPhoneView2, {
				screenSize = if GetFFlagPhoneUseParentSizeForScreenSize2() then state4 else result2,
				countryCode = countryCode,
				setCountryCode = setCountryCode,
				phoneNumber = phoneNumber,
				errorMessage = errorMessage,
				isDisabled = isDisabled,
				onPhoneNumberTextChange = onPhoneNumberTextChange,
				onSetPhoneNumber = handleSetPhone,
				onClose = handleCloseClick,
				onTermsOfUseClick = navigateToSMSTerms,
				onPrivacyPolicyClick = navigateToPrivacy,
				onPhoneInputFocus = onPhoneInputFocus,
				onCountryCodeSelectorClick = onCountryCodeSelectorClick,
				isKeyboardShowing = isKeyboardShowing,
				keyboardHeight = keyboardHeight,
				usePhoneNumberTextType = GetFFlagLuaUsePhoneNumberTextTypeForPhoneUpsell2()
					and mergedProps.isPhoneNumberTextTypeEnabled,
				titleKey = mergedProps.addPhoneTitleKey,
				descriptionKey = mergedProps.addPhoneDescriptionKey,
				buttonKey = mergedProps.addPhoneButtonKey,
				legalTextKey = mergedProps.addPhoneLegalTextKey,
				extraButtonKey = mergedProps.extraButtonTextKey,
				onExtraButtonClick = mergedProps.onExtraButtonClick,
				alwaysShowLegalText = mergedProps.alwaysShowAddPhoneLegalText,
				requireLegalTextCheckbox = mergedProps.requireAddPhoneLegalTextCheckbox,
			}),
			VerifyPhone = state == PhoneVerificationUpsellState2.VerifyPhone and React.createElement(VerifyPhoneView2, {
				screenSize = if GetFFlagPhoneUseParentSizeForScreenSize2() then state4 else result2,
				phoneNumber = phoneNumber,
				prefix = countryCode.prefix,
				code = code,
				errorMessage = errorMessage2,
				onCodeTextChange = onCodeTextChange,
				onResendPhoneCode = handleResendCode,
				onClose = handleCloseClick,
				returnToAddPhone = returnToAddPhone,
				onCodeInputFocus = onCodeInputFocus,
				isKeyboardShowing = isKeyboardShowing,
				keyboardHeight = keyboardHeight,
				useOTPInputType = mergedProps.isOTPInputTypeEnabled,
				extraButtonKey = mergedProps.verifyPhoneExtraButtonKey,
				onExtraButtonClick = mergedProps.onVerifyPhoneExtraButtonClick,
			}),
			LoadingOverlay = result
				and React.createElement(PhoneVerificationStatusOverlay2, {
					image = image,
					text = localization.verifyingKey,
				}),
		}
	)
end

local SetPhoneNumber2 = SetPhoneNumber
local VerifyPhoneCode2 = VerifyPhoneCode
local ResendPhoneCode2 = ResendPhoneCode
local setIsPhoneVerified2 = setIsPhoneVerified
local v3 = RoactRodux.connect(
	if FFlagUseSignalsForCountryCodeList then nil else function(p, _)
		return { countryCodeList = p.CountryCodeList }
	end,
	function(callback)
		return {
			setPhoneNumber = function(networking, code, prefix, phoneNumber)
				return callback(SetPhoneNumber2(networking, code, prefix, phoneNumber, nil))
			end,
			verifyPhoneCode = function(networking, state)
				return callback(VerifyPhoneCode2(networking, state))
			end,
			resendPhoneCode = function(networking)
				return callback(ResendPhoneCode2(networking))
			end,
			setIsPhoneVerified = function(isPhoneVerified)
				return callback(setIsPhoneVerified2(isPhoneVerified))
			end,
		}
	end
)(PhoneVerificationUpsellOverlay)

if FFlagUseSignalsForCountryCodeList then
	local useSignalState2 = useSignalState
	local getCountryCodeListStore2 = getCountryCodeListStore
	local v4 = v3
	local Cryo2 = Cryo
	v3 = React.memo(
		function(p)
			local countryCodeList = useSignalState2(getCountryCodeListStore2(false).getCountryCodeList)
			return React.createElement(
				v4,
				Cryo2.Dictionary.union(p, { countryCodeList = countryCodeList })
			)
		end
	)
end

v3 = RoactServices.connect({
	networking = RoactNetworking,
	authEventAnalytics = RoactAnalyticsAuthEvents,
})(v3)

v3 = RoactAppExperiment.connectUserLayer({
	GetFStringAndroidPhoneVerificationLayer(),
	GetFStringIOSPhoneVerificationLayer(),
}, function(dict, _)
	local v = dict[GetFStringAndroidPhoneVerificationLayer()] or {}
	local v4 = dict[GetFStringIOSPhoneVerificationLayer()] or {}
	return {
		isAutofillPhoneNumberEnabled = v.IsAutofillPhoneNumberEnabled,
		isAutofillSMSOtpEnabled = v.IsAutofillSMSOtpEnabled,
		isOTPInputTypeEnabled = v4.IsAutofillSMSOtpEnabled,
		isPhoneNumberTextTypeEnabled = v4.IsAutofillPhoneNumberEnabled,
	}
end)(v3)

return v3