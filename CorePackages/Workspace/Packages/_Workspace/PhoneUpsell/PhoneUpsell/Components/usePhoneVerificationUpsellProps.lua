local PhoneUpsell = script:FindFirstAncestor("PhoneUpsell")
local parent = PhoneUpsell.Parent
local UserInputService = game:GetService("UserInputService")

local React = require(parent.React)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useSignalState = require(parent.SignalsReact).useSignalState
local FFlagUseSignalsForCountryCodeList = require(parent.SharedFlags).FFlagUseSignalsForCountryCodeList
local getCountryCodeListStore = require(parent.AuthCommon).Stores.GetCountryCodeListStore

local LuauPolyfill = require(parent.LuauPolyfill)
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local EventStreamConstants = require(PhoneUpsell.DuplicateAnalytics.EventStreamConstants)
local RoactAnalyticsAuthEvents = require(PhoneUpsell.DuplicateAnalytics.RoactAnalyticsAuthEvents)
local debounce = require(PhoneUpsell.Utils.debounce)
local mergeProps = require(PhoneUpsell.Utils.mergeProps)
local useRoactService = require(parent.RobloxAppHooks).useRoactService

local PhoneVerificationUpsellState = require(PhoneUpsell.Components.PhoneVerificationUpsellState)
local Constants = require(PhoneUpsell.Constants)

local useLocalization = require(parent.Localization).Hooks.useLocalization

local SetPhoneNumber = require(PhoneUpsell.Thunks.SetPhoneNumber)
local VerifyPhoneCode = require(PhoneUpsell.Thunks.VerifyPhoneCode)
local ResendPhoneCode = require(PhoneUpsell.Thunks.ResendPhoneCode)
local setIsPhoneVerified = require(parent.ContactImporter).Actions.SetIsPhoneVerified

local GetPrefixAndNationalNumberFromRawPhoneAndDefaultPrefix = require(PhoneUpsell.Utils.GetPrefixAndNationalNumberFromRawPhoneAndDefaultPrefix)

local RoactAppExperiment = require(parent.RoactAppExperiment)
local useUserExperiment = RoactAppExperiment.useUserExperiment
local GetFStringAndroidPhoneVerificationLayer = require(parent.SharedFlags).GetFStringAndroidPhoneVerificationLayer
local GetFStringIOSPhoneVerificationLayer = require(parent.SharedFlags).GetFStringIOSPhoneVerificationLayer
local GetFFlagPhoneUseParentSizeForScreenSize = require(PhoneUpsell.Flags.GetFFlagPhoneUseParentSizeForScreenSize)
local GetFFlagAddMorePhoneUpsellEvents = require(parent.SharedFlags).GetFFlagAddMorePhoneUpsellEvents

local IdentityProtocol = require(parent.IdentityProtocol).IdentityProtocol

local v = {
	name = "United States",
	code = "US",
	prefix = "1",
	localizedName = "United States",
}

local function fn() end

local v2 = {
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
	alwaysShowAddPhoneLegalText = false,
	requireAddPhoneLegalTextCheckbox = false,
	closeUpsell = fn,
	showWebpage = function(_) end,
}

local function usePhoneVerificationUpsellProps(props)
	local mergedProps = mergeProps(v2, props)

	local v3 = if FFlagUseSignalsForCountryCodeList
		then useSignalState(getCountryCodeListStore(false).getCountryCodeList)
		else useSelector(function(p)
			return p.CountryCodeList
		end)

	local dispatch = useDispatch()
	local function fn2(roactService, code, prefix, phoneNumber) -- 1 equivalent call inferred from this helper
		return dispatch(SetPhoneNumber(roactService, code, prefix, phoneNumber, nil))
	end
	local function fn3(roactService, state) -- 1 equivalent call inferred from this helper
		return dispatch(VerifyPhoneCode(roactService, state))
	end
	local function fn4(roactService) -- 1 equivalent call inferred from this helper
		return dispatch(ResendPhoneCode(roactService))
	end
	local function fn5(isPhoneVerified) -- 1 equivalent call inferred from this helper
		return dispatch(setIsPhoneVerified(isPhoneVerified))
	end

	local roactService = useRoactService(RoactNetworking)
	local roactService2 = useRoactService(RoactAnalyticsAuthEvents)

	local userExperiment, v4, isOTPInputTypeEnabled, isPhoneNumberTextTypeEnabled = useUserExperiment(
		{ GetFStringAndroidPhoneVerificationLayer(), GetFStringIOSPhoneVerificationLayer() },
		function(dict)
			local v = dict[GetFStringAndroidPhoneVerificationLayer()] or {}
			local v4 = dict[GetFStringIOSPhoneVerificationLayer()] or {}
			return
				v.IsAutofillPhoneNumberEnabled,
				v.IsAutofillSMSOtpEnabled,
				v4.IsAutofillSMSOtpEnabled,
				v4.IsAutofillPhoneNumberEnabled
		end
	)

	local phoneUpsellState, setPhoneUpsellState = React.useState(
		if mergedProps.entryConfig then PhoneVerificationUpsellState.Entry else PhoneVerificationUpsellState.AddPhone
	)
	local phoneNumber, setPhoneNumber = React.useState("")
	local countryCode, setCountryCode = React.useState(v)
	local state, setState = React.useState(false)
	local code, setCode = React.useState("")
	local state2, setState2 = React.useState("")
	local addPhoneErrorMessage, setAddPhoneErrorMessage = React.useState("")
	local verifyPhoneErrorMessage, setVerifyPhoneErrorMessage = React.useState("")
	local isLoading = React.useState(false)
	local current, setCurrent = React.useState(false)
	local isDisabled, setIsDisabled = React.useState(false)
	local isKeyboardShowing, setIsKeyboardShowing = React.useState(false)
	local onScreenKeyboardHeight, setOnScreenKeyboardHeight = React.useState(0)
	local parentSize, setParentSize = React.useState(Vector2.new(400, 400))
	local ref = React.useRef(false)

	local localization = useLocalization({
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
		if not state and v3 and #v3 > 0 then
			for _, v in v3 do
				if v.isDefault then
					setCountryCode(v)
				end
			end

			setState(true)
		end
	end, { v3, state })

	local function fn6() -- 2 equivalent calls inferred from this helper
		local default = IdentityProtocol.default
		default:supportsGetPhoneNumber():andThen(function(flag: boolean?)
			print("PhoneVerification: Autofill phone number supported: {}!", flag)
			if not flag then
				return
			end
			roactService2.reportModalActionWithSection(
				mergedProps.eventContext,
				"phoneAutofillEligible",
				"autofill",
				mergedProps.origin,
				phoneUpsellState
			)
			local phoneNumber = default:getPhoneNumber()
			if not phoneNumber then
				return
			end
			phoneNumber:andThen(function(kind: string?)
				if kind and kind ~= "" then
					local prefixAndNationalNumber, v5 = GetPrefixAndNationalNumberFromRawPhoneAndDefaultPrefix(
						kind,
						countryCode.prefix
					)

					if prefixAndNationalNumber == v.prefix then
						roactService2.reportModalActionWithSection(
							mergedProps.eventContext,
							"phoneAutofillUSFound",
							"autofill",
							mergedProps.origin,
							phoneUpsellState
						)
					end
					setPhoneNumber(v5)

					roactService2.reportModalActionWithSection(
						mergedProps.eventContext,
						"phoneAutofillSuccess",
						"autofill",
						mergedProps.origin,
						phoneUpsellState
					)
				else
					roactService2.reportModalActionWithSection(
						mergedProps.eventContext,
						"phoneAutofillNull",
						"autofill",
						mergedProps.origin,
						phoneUpsellState
					)
				end
			end)
		end)
	end

	local function fn7() -- 1 equivalent call inferred from this helper
		local default = IdentityProtocol.default
		default:supportsGetSMSOTP():andThen(function(flag: boolean?)
			print("PhoneVerification: Autofill OTP supported: {}!", flag)
			if flag then
				roactService2.reportModalActionWithSection(
					mergedProps.eventContext,
					"codeAutofillEligible",
					"autofill",
					mergedProps.origin,
					phoneUpsellState
				)
				local smsotp = default:getSMSOTP()
				if smsotp then
					smsotp:andThen(function(kind: string?)
						if kind and kind ~= "" then
							setCode(kind)
							setState2(kind)
							roactService2.reportModalActionWithSection(
								mergedProps.eventContext,
								"codeAutofillSuccess",
								"autofill",
								mergedProps.origin,
								phoneUpsellState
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
		onScreenKeyboardVisibleChangedConnection = UserInputService:GetPropertyChangedSignal("OnScreenKeyboardVisible")
			:Connect(function()
				setIsKeyboardShowing(UserInputService.OnScreenKeyboardVisible)
				setOnScreenKeyboardHeight(
					UserInputService.OnScreenKeyboardVisible and UserInputService.OnScreenKeyboardSize.Y or 0
				)
			end)
		roactService2.reportModalShownWithSection(
			mergedProps.eventContext,
			mergedProps.origin,
			if GetFFlagAddMorePhoneUpsellEvents() then phoneUpsellState else PhoneVerificationUpsellState.AddPhone
		)
		if userExperiment then
			fn6() -- inferred equivalent call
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

	local result = useSelector(function(p)
		return p.ScreenSize
	end)

	local function handleCloseClick()
		roactService2.reportModalDismissedWithSection(mergedProps.eventContext, mergedProps.origin, phoneUpsellState)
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
		local result = fn2(roactService, countryCode.code, countryCode.prefix, phoneNumber) -- inferred equivalent call
		if result then
			result:andThen(function()
				setPhoneUpsellState(PhoneVerificationUpsellState.VerifyPhone)
				setIsDisabled(false)
				roactService2.reportModalShownWithSection(
					mergedProps.eventContext,
					mergedProps.origin,
					PhoneVerificationUpsellState.VerifyPhone
				)

				if v4 then
					fn7() -- inferred equivalent call
				end
			end)
				:catch(function(err)
					if not err then
						roactService2.reportModalShownWithSectionAndError(
							mergedProps.eventContext,
							EventStreamConstants.Field.ErrorMessage,
							mergedProps.origin,
							PhoneVerificationUpsellState.AddPhone,
							""
						)
						setAddPhoneErrorMessage(localization.genericErrorKey)
					elseif err.PhoneRegexFailed then
						roactService2.reportModalShownWithSectionAndError(
							mergedProps.eventContext,
							EventStreamConstants.Field.ErrorMessage,
							mergedProps.origin,
							PhoneVerificationUpsellState.AddPhone,
							""
						)
						setAddPhoneErrorMessage(localization.invalidPhoneFormatKey)
					else
						roactService2.reportModalShownWithSectionAndError(
							mergedProps.eventContext,
							EventStreamConstants.Field.ErrorMessage,
							mergedProps.origin,
							PhoneVerificationUpsellState.AddPhone,
							err.ErrorCode
						)
						setAddPhoneErrorMessage(handlePhoneErrors(err.ErrorCode)) -- inferred equivalent call
					end
					setIsDisabled(false)
				end)
		end
		roactService2.reportInteractWithActionAndSection(
			mergedProps.eventContext,
			"",
			"",
			mergedProps.origin,
			EventStreamConstants.Button.Continue,
			PhoneVerificationUpsellState.AddPhone
		)
	end

	local function handleVerifyPhone()
		setIsDisabled(true)
		local result = fn3(roactService, state2) -- inferred equivalent call
		if result then
			result:andThen(function()
				setCurrent(true)
			end)
				:catch(function(err)
					if err then
						roactService2.reportModalShownWithSectionAndError(
							mergedProps.eventContext,
							EventStreamConstants.Field.ErrorMessage,
							mergedProps.origin,
							PhoneVerificationUpsellState.VerifyPhone,
							err.ErrorCode
						)
						setVerifyPhoneErrorMessage(handlePhoneErrors(err.ErrorCode)) -- inferred equivalent call
					else
						roactService2.reportModalShownWithSectionAndError(
							mergedProps.eventContext,
							EventStreamConstants.Field.ErrorMessage,
							mergedProps.origin,
							PhoneVerificationUpsellState.VerifyPhone,
							""
						)
						setVerifyPhoneErrorMessage(localization.genericErrorKey)
					end

					setIsDisabled(false)
				end)
		end
		roactService2.reportInteractWithActionAndSection(
			mergedProps.eventContext,
			"",
			"",
			mergedProps.origin,
			EventStreamConstants.Button.AutoSubmit,
			PhoneVerificationUpsellState.VerifyPhone
		)
	end

	local function handleResendCode()
		setVerifyPhoneErrorMessage("")
		local result = fn4(roactService) -- inferred equivalent call
		if result then
			result:andThen(function() end):catch(function(err)
				if err then
					roactService2.reportModalShownWithSectionAndError(
						mergedProps.eventContext,
						EventStreamConstants.Field.ErrorMessage,
						mergedProps.origin,
						PhoneVerificationUpsellState.VerifyPhone,
						err.ErrorCode
					)
					setVerifyPhoneErrorMessage(handlePhoneErrors(err.ErrorCode)) -- inferred equivalent call
				else
					roactService2.reportModalShownWithSectionAndError(
						mergedProps.eventContext,
						EventStreamConstants.Field.ErrorMessage,
						mergedProps.origin,
						PhoneVerificationUpsellState.VerifyPhone,
						""
					)
					setVerifyPhoneErrorMessage(localization.genericErrorKey)
				end
			end)
		end
		roactService2.reportInteractWithActionAndSection(
			mergedProps.eventContext,
			"",
			"",
			mergedProps.origin,
			EventStreamConstants.Button.ResendCode,
			PhoneVerificationUpsellState.VerifyPhone
		)
	end

	local function returnToAddPhone()
		setPhoneUpsellState(PhoneVerificationUpsellState.AddPhone)
		roactService2.reportInteractWithActionAndSection(
			mergedProps.eventContext,
			"",
			"",
			mergedProps.origin,
			EventStreamConstants.Button.ChangePhoneNumber,
			PhoneVerificationUpsellState.VerifyPhone
		)
	end

	local function proceedToAddPhone()
		setPhoneUpsellState(PhoneVerificationUpsellState.AddPhone)
		roactService2.reportInteractWithActionAndSection(
			mergedProps.eventContext,
			"",
			"",
			mergedProps.origin,
			EventStreamConstants.Button.Continue,
			PhoneVerificationUpsellState.Entry
		)
	end

	local function navigateToSMSTerms()
		if not isDisabled then
			roactService2.reportModalActionWithSection(
				mergedProps.eventContext,
				EventStreamConstants.Field.TermsOfService,
				"",
				mergedProps.origin,
				phoneUpsellState
			)
			mergedProps.showWebpage(Constants.TERMS_OF_SERVICE_URL)
		end
	end

	local function navigateToPrivacy()
		if not isDisabled then
			roactService2.reportModalActionWithSection(
				mergedProps.eventContext,
				EventStreamConstants.Field.PrivacyPolicy,
				"",
				mergedProps.origin,
				phoneUpsellState
			)
			mergedProps.showWebpage(Constants.PRIVACY_POLICY_URL)
		end
	end

	local function onPhoneNumberTextChange(guiObject)
		if not isDisabled then
			setAddPhoneErrorMessage("")
			setPhoneNumber(guiObject.Text)
		end
	end

	local function onCountryCodeSelectorClick()
		roactService2.reportInteractWithActionAndSection(
			mergedProps.eventContext,
			EventStreamConstants.Field.CountryPrefix,
			EventStreamConstants.ActionType.Focus,
			mergedProps.origin,
			"",
			PhoneVerificationUpsellState.AddPhone
		)
	end

	local function onPhoneInputFocus()
		roactService2.reportInteractWithActionAndSection(
			mergedProps.eventContext,
			EventStreamConstants.Field.PhoneNumber,
			EventStreamConstants.ActionType.Focus,
			mergedProps.origin,
			"",
			PhoneVerificationUpsellState.AddPhone
		)
		if not mergedProps.shouldAutofillAndroidPhoneNumberAtLaunch then
			fn6() -- inferred equivalent call
		end
	end

	local fn8 = debounce(function(p)
		setState2(p)
	end, 0.5)

	local function onCodeTextChange(guiObject)
		local text = string.sub(guiObject.Text, 1, 6)
		if text ~= code then
			setVerifyPhoneErrorMessage("")
		end
		setCode(text)
		fn8(text)
	end

	local function onCodeInputFocus()
		roactService2.reportInteractWithActionAndSection(
			mergedProps.eventContext,
			EventStreamConstants.Field.VerificationCode,
			EventStreamConstants.ActionType.Focus,
			mergedProps.origin,
			"",
			PhoneVerificationUpsellState.VerifyPhone
		)
	end

	React.useEffect(function()
		if string.len(state2) == 6 then
			handleVerifyPhone()
		end
	end, { state2 })

	React.useEffect(function()
		if current then
			fn5({ isPhoneVerified = true }) -- inferred equivalent call
			roactService2.reportModalShownWithSection(
				mergedProps.eventContext,
				mergedProps.origin,
				PhoneVerificationUpsellState.Success
			)
			mergedProps.onSuccess()
		end
	end, { current })

	return {
		phoneUpsellState = phoneUpsellState,
		screenSize = if GetFFlagPhoneUseParentSizeForScreenSize() then parentSize else result,
		setParentSize = setParentSize,
		handleCloseClick = handleCloseClick,
		proceedToAddPhone = proceedToAddPhone,
		countryCode = countryCode,
		setCountryCode = setCountryCode,
		phoneNumber = phoneNumber,
		addPhoneErrorMessage = addPhoneErrorMessage,
		isDisabled = isDisabled,
		onPhoneNumberTextChange = onPhoneNumberTextChange,
		handleSetPhone = handleSetPhone,
		navigateToSMSTerms = navigateToSMSTerms,
		navigateToPrivacy = navigateToPrivacy,
		onPhoneInputFocus = onPhoneInputFocus,
		onCountryCodeSelectorClick = onCountryCodeSelectorClick,
		isKeyboardShowing = isKeyboardShowing,
		onScreenKeyboardHeight = onScreenKeyboardHeight,
		code = code,
		verifyPhoneErrorMessage = verifyPhoneErrorMessage,
		onCodeTextChange = onCodeTextChange,
		handleResendCode = handleResendCode,
		returnToAddPhone = returnToAddPhone,
		onCodeInputFocus = onCodeInputFocus,
		isLoading = isLoading,
		verifyingKey = localization.verifyingKey,
		isOTPInputTypeEnabled = isOTPInputTypeEnabled,
		isPhoneNumberTextTypeEnabled = isPhoneNumberTextTypeEnabled,
	}
end

return usePhoneVerificationUpsellProps