local AccountUpgrade = script:FindFirstAncestor("AccountUpgrade")
local parent = AccountUpgrade.Parent

local LocalizationService = game:GetService("LocalizationService")

local Promise = require(parent.Promise)
local React = require(parent.React)

local useLocalization = require(parent.Localization).Hooks.useLocalization
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local AuthCommon = require(parent.AuthCommon)
local AuthAnalytics = require(parent.AuthAnalytics)
local EventStreamConstants = AuthAnalytics.EventStreamConstants
local authButtonClick = AuthAnalytics.Events.authButtonClick
local authClientError = AuthAnalytics.Events.authClientError
local AuthSignup = require(parent.AuthSignup)
local UsernameSuggestor = AuthSignup.Thunks.UsernameSuggestor
local SharedFlags = require(parent.SharedFlags)
local FFlagAllowCurrentUsernameOnSignup = SharedFlags.FFlagAllowCurrentUsernameOnSignup
local GetFFlagEnableAuditForSinglePageSignUp = SharedFlags.GetFFlagEnableAuditForSinglePageSignUp
local DateHelper = require(parent.Time).DateHelper
local FFlagEnableDesktopSsoSignupDialog = require(AccountUpgrade.Flags.FFlagEnableDesktopSsoSignupDialog)
local AccountUpgradeField = require(AccountUpgrade.AccountUpgradeField)
local AccountUpgradeFlow = require(AccountUpgrade.AccountUpgradeFlow)
local AccountUpgradeSurface = require(AccountUpgrade.AccountUpgradeSurface)
local AccountUpgradeAnalytics = require(AccountUpgrade.Analytics.AccountUpgradeAnalytics)
local FlowSpec = require(AccountUpgrade.FlowSpec)
local getFlowSpec = FlowSpec.getFlowSpec
local computeIsAccountUpgradeButtonEnabled = require(AccountUpgrade.Utils.computeIsAccountUpgradeButtonEnabled)
local getAccountUpgradeErrorCode = require(AccountUpgrade.Utils.getAccountUpgradeErrorCode)
local getAccountUpgradeErrorTextKey = require(AccountUpgrade.Utils.getAccountUpgradeErrorTextKey)
local resolveFieldStates = require(AccountUpgrade.Utils.resolveFieldStates)

local useMarketingConsent = require(AccountUpgrade.Hooks.useMarketingConsent)
local useSignupAgreementIds = require(AccountUpgrade.Hooks.useSignupAgreementIds)
local useTextFieldValue = require(AccountUpgrade.Hooks.useTextFieldValue)
local FFlagAccountUpgradeOAuthTelemetry = require(AccountUpgrade.Flags.FFlagAccountUpgradeOAuthTelemetry)
local FFlagAccountUpgradeOAuthDialogFitsContent = require(AccountUpgrade.Flags.FFlagAccountUpgradeOAuthDialogFitsContent)
local FFlagAccountUpgradeMarketingConsent = require(AccountUpgrade.Flags.FFlagAccountUpgradeMarketingConsent)
local FFlagAccountUpgradeSendAgreementIds = require(AccountUpgrade.Flags.FFlagAccountUpgradeSendAgreementIds)
local AccountUpgradeView = require(script.Parent.AccountUpgradeView)
local AccountUpgradeFields = require(script.Parent.AccountUpgradeFields)

local InputValidity = AuthCommon.Enums.InputValidity
local UserGender = AuthCommon.Enums.UserGender
local UsernameValidationContext = AuthCommon.Enums.UsernameValidationContext
local isStringEmail = AuthCommon.Utils.isStringEmail
local AccountUpgradeRequest = AuthCommon.Http.Requests.AccountUpgradeRequest

local v = {
	startTermsTag = '<a href="terms">',
	endTermsTag = "</a>",
	startPrivacyTag = '<a href="privacy">',
	endPrivacyTag = "</a>",
}

local function noop() end

local v2 = {
	text = nil,
	isChecked = false,
	isDisabled = false,
	onToggled = noop,
	submit = noop,
}

local function hasField(flowSpec, p): boolean -- 4 equivalent calls inferred from this helper
	return table.find(flowSpec.requiredFields, p) ~= nil or table.find(flowSpec.optionalFields, p) ~= nil
end

local dict = {
	[AccountUpgradeField.Birthday] = "Authentication.SignUp.Response.BirthdayMustBeSetFirst",
	[AccountUpgradeField.Username] = "Authentication.SignUp.Response.UsernameMustBeSetFirst",
}

local function getSummaryErrorTextKey(fieldState, p: string) -- 2 equivalent calls inferred from this helper
	local blockingField = fieldState.blockingField
	if blockingField == nil then
		return p
	end

	return assert(
		dict[blockingField],
		`Account upgrade field has no blocker error key: {blockingField}`
	)
end

local function resolveLegalText(flowSpec, data)
	local v3
	if data.flow == AccountUpgradeFlow.OAuth then
		v3 = FFlagAccountUpgradeOAuthDialogFitsContent
	else
		v3 = FFlagEnableDesktopSsoSignupDialog
	end

	if not v3 or data.hidesLegalText == true then
		return {}
	end

	local linkedPlatformAccountName = if flowSpec.linkedAccountLegalTextKey then data.linkedPlatformAccountName else nil
	if linkedPlatformAccountName then
		return {
			activeKey = flowSpec.linkedAccountLegalTextKey,
			linkedPlatformAccountName = linkedPlatformAccountName,
		}
	end

	local standardKey
	if flowSpec.legalTextKey then
		local clone = table.clone(v)
		clone[1] = flowSpec.legalTextKey
		standardKey = clone
	end
	return { activeKey = flowSpec.legalTextKey, standardKey = standardKey }
end

local function reportEmail() end

local function useAccountUpgradeViewModel(data)
	local flow = data.flow or AccountUpgradeFlow.Pioneer
	local flowSpec = getFlowSpec(flow)
	assert(flowSpec ~= nil, `Unsupported account upgrade flow: {flow}`)
	local surface = data.surface or AccountUpgradeSurface.Dialog

	local v3 = if FFlagAccountUpgradeOAuthTelemetry then AccountUpgradeAnalytics.getEventOrigin(flow, surface) else flow

	local roactService = useRoactService(RoactNetworking)
	local submit = if FFlagEnableDesktopSsoSignupDialog then data.submit else nil
	local hostReportsSubmit = FFlagEnableDesktopSsoSignupDialog and flowSpec.hostReportsSubmit == true
	local currentUsername = if FFlagAllowCurrentUsernameOnSignup then data.currentUsername else nil

	local birthday, setBirthday = React.useState(nil)
	local usernameValid, setUsernameValid = React.useState(
		if currentUsername ~= nil and currentUsername ~= "" then InputValidity.Valid else InputValidity.Unvalidated
	)

	local passwordValid, setPasswordValid = React.useState(InputValidity.Unvalidated)
	local gender, setGender = React.useState(UserGender.Unknown)
	local isBirthdayPickerOpen, setIsBirthdayPickerOpen = React.useState(false)
	local isCloseConfirmationOpen, setIsCloseConfirmationOpen = React.useState(false)
	local isSubmitting, setIsSubmitting = React.useState(false)
	local hidePassword, setHidePassword = React.useState(true)
	local state, setState = React.useState({})
	local pillClicked, setPillClicked = React.useState(false)

	local state2, setState2 = React.useState(nil)

	local ref = React.useRef(false)

	React.useEffect(function()
		if FFlagAccountUpgradeOAuthTelemetry then
			AccountUpgradeAnalytics.reportOpened(flow, surface)
		end
	end, { flow, surface })

	local callback = React.useCallback(function()
		setUsernameValid(InputValidity.Unvalidated)
		setState({})
	end, {})

	local callback2 = React.useCallback(function()
		setPasswordValid(InputValidity.Unvalidated)
	end, {})

	local textFieldValue = useTextFieldValue(currentUsername, callback)

	local ref2 = React.useRef(currentUsername)
	local textFieldValue2 = useTextFieldValue(nil, callback2)
	local textFieldValue3 = useTextFieldValue(nil, reportEmail)

	local isHidden = FFlagEnableDesktopSsoSignupDialog and data.isHidden == true
	local onChanged = textFieldValue2.onChanged
	local valueRef = textFieldValue.valueRef
	if FFlagEnableDesktopSsoSignupDialog then
		React.useEffect(function()
			if isHidden then
				ref2.current = valueRef.current
				onChanged("")
			end
		end, { isHidden, onChanged, valueRef })
	end

	local username = textFieldValue.value
	local password = textFieldValue2.value
	local email = textFieldValue3.value
	local emailValid = email == "" or isStringEmail(email)
	local emailError = email ~= "" and not emailValid and "Authentication.SignUp.Response.InvalidEmail" or nil

	local monthsLocalizationKeys = DateHelper.MonthsLocalizationKeys
	local monthText = if birthday then monthsLocalizationKeys[birthday.Month] else nil

	local errorTextKey
	if state2 ~= nil and not state2.isHandled then
		local errorCode = if submit then nil else state2.errorCode
		errorTextKey = state2.errorTextKey or getAccountUpgradeErrorTextKey(errorCode)
	end

	local onLegalLinkSelected = data.onLegalLinkSelected

	local onLegalLinkActivated = if FFlagEnableDesktopSsoSignupDialog or FFlagAccountUpgradeOAuthTelemetry or FFlagAccountUpgradeOAuthDialogFitsContent
		then React.useCallback(function(kind: string)
			if kind == "terms" then
				if FFlagAccountUpgradeOAuthTelemetry then
					AccountUpgradeAnalytics.reportLegalLinkActivated(flow, surface, "terms")
				end
				if onLegalLinkSelected then
					onLegalLinkSelected("terms")
				end
			elseif kind == "privacy" then
				if FFlagAccountUpgradeOAuthTelemetry then
					AccountUpgradeAnalytics.reportLegalLinkActivated(flow, surface, "privacy")
				end
				if onLegalLinkSelected then
					onLegalLinkSelected("privacy")
				end
			end
		end, { flow, surface, onLegalLinkSelected })
		else nil

	local fFlagEnableAudit = FFlagEnableDesktopSsoSignupDialog
		and flowSpec.capturesAuditContent == true
		and GetFFlagEnableAuditForSinglePageSignUp()

	local legalText = resolveLegalText(flowSpec, data)
	local activeKey = legalText.activeKey
	local linkedPlatformAccountName = legalText.linkedPlatformAccountName

	local v4 = FFlagAccountUpgradeSendAgreementIds
		and flow == AccountUpgradeFlow.OAuth
		and submit == nil
		and activeKey ~= nil

	local signupAgreementIds = if FFlagAccountUpgradeSendAgreementIds then useSignupAgreementIds(v4) else nil

	local localization = useLocalization({
		titleText = flowSpec.titleTextKey,
		subtitleText = flowSpec.subtitleTextKey,
		legalText = legalText.standardKey,

		legalTextTemplate = if fFlagEnableAudit then activeKey else nil,
		usernameTitle = fFlagEnableAudit and "Authentication.Login.Label.Username" or nil,
		passwordTitle = fFlagEnableAudit and "CommonUI.Messages.Label.Password" or nil,
		birthdayLabel = "Authentication.SignUp.Label.Birthday",
		birthdayPlaceholder = "Authentication.SignUp.Description.BirthdayHint",
		usernamePlaceholder = "Authentication.SignUp.Message.Username.NoRealNameUse",
		usernameSuggestionPrompt = "Authentication.SignUp.Description.Try",
		passwordPlaceholder = "Authentication.SignUp.Label.PasswordPlaceholder",
		emailLabel = "Authentication.Login.Label.Email",
		emailPlaceholder = "Authentication.SignUp.Label.EnterYourEmail",
		genderLabel = "Authentication.SignUp.Label.Gender",
		femaleText = "Authentication.SignUp.Label.GenderFemale",
		maleText = "Authentication.SignUp.Label.GenderMale",
		saveText = flowSpec.submitTextKey,
		emailError = emailError,
		submitError = errorTextKey,
		monthText = monthText,
		dayAffix = DateHelper.DayAffixLocalizationKey,
		yearAffix = DateHelper.YearAffixLocalizationKey,
	})

	local localizationLegalText
	if FFlagEnableDesktopSsoSignupDialog then
		local localization2 = useLocalization({
			legalText = if linkedPlatformAccountName
				then {
					flowSpec.linkedAccountLegalTextKey,
					platform = linkedPlatformAccountName,
					ctaButton = localization.saveText,
				}
				else nil,
		})
		localizationLegalText = localization2.legalText
	end

	local auditContent = if FFlagEnableDesktopSsoSignupDialog
		then React.useMemo(
			function()
				if not fFlagEnableAudit then
					return nil
				end

				local list = {}
				local function add(translationKey: string, translatedSourceString: string?, parameters) -- 6 equivalent calls inferred from this helper
					if translatedSourceString ~= nil then
						table.insert(list, {
							translationKey = translationKey,
							translatedSourceString = translatedSourceString,
							parameters = parameters,
						})
					end
				end

				if hasField(flowSpec, AccountUpgradeField.Birthday) then -- inferred equivalent call
					add("Authentication.SignUp.Label.Birthday", localization.birthdayLabel) -- inferred equivalent call
				end
				add("Authentication.Login.Label.Username", localization.usernameTitle) -- inferred equivalent call
				if hasField(flowSpec, AccountUpgradeField.Password) then -- inferred equivalent call
					add("CommonUI.Messages.Label.Password", localization.passwordTitle) -- inferred equivalent call
				end
				if hasField(flowSpec, AccountUpgradeField.Email) then -- inferred equivalent call
					add("Authentication.Login.Label.Email", localization.emailLabel) -- inferred equivalent call
				end
				if hasField(flowSpec, AccountUpgradeField.Gender) then -- inferred equivalent call
					add("Authentication.SignUp.Label.Gender", localization.genderLabel) -- inferred equivalent call
				end
				if activeKey then
					add(activeKey, localization.legalTextTemplate, if linkedPlatformAccountName then { -- inferred equivalent call
						platform = linkedPlatformAccountName,
						ctaButton = localization.saveText,
					} else v)
				end

				return list
			end,
			{
				fFlagEnableAudit,
				flowSpec,
				activeKey,
				linkedPlatformAccountName,
				localization.saveText,
				localization.birthdayLabel,
				localization.usernameTitle,
				localization.passwordTitle,
				localization.emailLabel,
				localization.genderLabel,
				localization.legalTextTemplate,
			}
		)
		else nil

	local formattedFullString = ""
	if birthday ~= nil and localization.monthText ~= nil then
		formattedFullString = DateHelper:GetFormattedFullString(
			localization.monthText,
			birthday.Day,
			localization.dayAffix,
			birthday.Year,
			localization.yearAffix,
			" ",
			LocalizationService.RobloxLocaleId
		)
	end

	local fieldStates = resolveFieldStates({
		spec = flowSpec,
		isSatisfied = {
			[AccountUpgradeField.Birthday] = birthday ~= nil,
			[AccountUpgradeField.Username] = username ~= "" and usernameValid ~= InputValidity.Invalid,
			[AccountUpgradeField.Password] = password ~= "" and passwordValid == InputValidity.Valid,
		},
	})
	local fieldState = fieldStates[AccountUpgradeField.Username]
	local fieldState2 = fieldStates[AccountUpgradeField.Password]
	assert(fieldState ~= nil, "Account upgrade flow must include a username state")

	local usernameValidatorAdditionalProps = React.useMemo(function()
		return {
			birthday = if birthday then birthday:FormatForEndpoint() else "",
			context = UsernameValidationContext.Signup,
			currentUsername = currentUsername,
		}
	end, { birthday, currentUsername })

	local passwordValidatorAdditionalProps = React.useMemo(function()
		return { username = username }
	end, { username })

	local onUsernameValidated = React.useCallback(function(current: string, p)
		setUsernameValid(p)

		if birthday == nil or current == "" then
			return
		end

		UsernameSuggestor.suggestUsernames(
			roactService,
			current,
			birthday:FormatForEndpoint(),
			UsernameValidationContext.Signup
		)
			:andThen(function(p)
				if textFieldValue.valueRef.current == current and p.shouldUpdateState then
					setState(p.suggestions or {})
				end
			end)
	end, { roactService, birthday, textFieldValue.valueRef })

	local onPasswordValidated = React.useCallback(function(_: string, p)
		setPasswordValid(p)
	end, {})

	local onFieldInteraction = if FFlagEnableDesktopSsoSignupDialog then data.onFieldInteraction else nil

	local onBirthdayActivated = React.useCallback(function()
		if FFlagAccountUpgradeOAuthTelemetry then
			AccountUpgradeAnalytics.reportBirthdayActivated(flow, surface)
		end
		if onFieldInteraction then
			onFieldInteraction("BirthdayFocused")
		end
		setIsBirthdayPickerOpen(true)
	end, { flow, surface, onFieldInteraction })

	local onBirthdayPickerClosed = React.useCallback(function()
		if FFlagAccountUpgradeOAuthTelemetry then
			AccountUpgradeAnalytics.reportBirthdayPickerClosed(flow, surface)
		end
		setIsBirthdayPickerOpen(false)
	end, { flow, surface })

	local onBirthdayPickerAllPicked = if FFlagAccountUpgradeOAuthTelemetry
		then React.useCallback(function()
			AccountUpgradeAnalytics.reportBirthdayPickerAllPicked(flow, surface)
		end, { flow, surface })
		else nil

	local onBirthdayConfirmed = React.useCallback(function(p)
		if FFlagAccountUpgradeOAuthTelemetry then
			AccountUpgradeAnalytics.reportBirthdayConfirmed(flow, surface)
		end
		if onFieldInteraction then
			onFieldInteraction("BirthdayConfirmed")
		end
		setBirthday(p)
		setIsBirthdayPickerOpen(false)
	end, { flow, surface, onFieldInteraction })

	local onUsernameFocused = if FFlagEnableDesktopSsoSignupDialog or FFlagAccountUpgradeOAuthTelemetry
		then React.useCallback(function()
			if FFlagAccountUpgradeOAuthTelemetry then
				AccountUpgradeAnalytics.reportUsernameFocused(flow, surface)
			end
			if onFieldInteraction then
				onFieldInteraction("UsernameFocused")
			end
		end, { flow, surface, onFieldInteraction })
		else nil

	local onPasswordFocused = if FFlagEnableDesktopSsoSignupDialog
		then React.useCallback(function()
			if onFieldInteraction then
				onFieldInteraction("PasswordFocused")
			end
		end, { onFieldInteraction })
		else nil

	local onGenderChanged = if FFlagEnableDesktopSsoSignupDialog or FFlagAccountUpgradeOAuthTelemetry
		then React.useCallback(function(p: string)
			local v = if p == UserGender.Unknown then gender else p
			if FFlagAccountUpgradeOAuthTelemetry then
				AccountUpgradeAnalytics.reportGenderActivated(flow, surface, v)
			end
			if onFieldInteraction then
				onFieldInteraction(
					v == UserGender.Male and "GenderMaleActivated" or "GenderFemaleActivated"
				)
			end
			setGender(p)
		end, { flow, surface, gender, onFieldInteraction })
		else nil

	local callback3 = React.useCallback(function()
		if FFlagAccountUpgradeOAuthTelemetry then
			AccountUpgradeAnalytics.reportCloseButtonClicked(flow, surface)
		end
		setIsCloseConfirmationOpen(true)
	end, { flow, surface })

	local onCloseConfirmationBack = React.useCallback(function()
		if FFlagAccountUpgradeOAuthTelemetry then
			AccountUpgradeAnalytics.reportCloseWarningBack(flow, surface)
		end
		setIsCloseConfirmationOpen(false)
	end, { flow, surface })

	local onSignOut = data.onSignOut
	local onSignOut2 = React.useMemo(function()
		if onSignOut == nil then
			return nil
		end
		return function()
			if FFlagAccountUpgradeOAuthTelemetry then
				AccountUpgradeAnalytics.reportCloseWarningClose(flow, surface)
			end
			onSignOut()
		end
	end, { flow, surface, onSignOut })

	local onClose
	if flowSpec.canDismiss then
		if flowSpec.signsOutOnDismiss then
			onClose = if data.onSignOut ~= nil and not isSubmitting then callback3 else nil
		else
			onClose = data.onClose
		end
	end

	local isSaveEnabled = computeIsAccountUpgradeButtonEnabled({
		birthday = birthday,
		username = username,
		password = password,
		usernameValid = usernameValid,
		passwordValid = passwordValid,
		email = email,
		emailValid = emailValid,
		isSubmitting = isSubmitting,
		requiredFields = flowSpec.requiredFields,
	})

	local onPasswordVisibilityToggle = React.useCallback(function()
		if onFieldInteraction then
			onFieldInteraction(hidePassword and "PasswordShown" or "PasswordHidden")
		end
		setHidePassword(function(flag)
			return not flag
		end)
	end, { hidePassword, onFieldInteraction })

	local onUsernameSuggestionSelected = React.useCallback(function(p: string)
		textFieldValue.onChanged(p)
		setState({})
		if FFlagAccountUpgradeOAuthTelemetry and flow == AccountUpgradeFlow.OAuth then
			AccountUpgradeAnalytics.reportUsernameSuggestionSelected(flow, surface, p)
		else
			authButtonClick(
				EventStreamConstants.Context.SinglePageSignUpScreen,
				EventStreamConstants.Button.UsernameSuggestion,
				p
			)
		end
	end, { flow, surface, textFieldValue.onChanged })

	local updatePillClicked = React.useCallback(function()
		setPillClicked(true)
	end, {})

	local resetPillClicked = React.useCallback(function()
		setPillClicked(false)
	end, {})

	local usernameSuggestions
	if usernameValid == InputValidity.Invalid and #state > 0 then
		usernameSuggestions = state
	else
		usernameSuggestions = {}
	end

	local v5 = v2
	if FFlagAccountUpgradeMarketingConsent then
		v5 = useMarketingConsent({
			spec = flowSpec,
			flow = flow,
			surface = surface,
			birthday = birthday,
		})
	end

	local onSaveActivated = React.useCallback(
		function()
			if isSubmitting then
				return
			end
			if not hostReportsSubmit then
				authButtonClick(
					EventStreamConstants.Context.AccountUpgrade,
					EventStreamConstants.Button.Save,
					if FFlagAccountUpgradeOAuthTelemetry then flow else nil,
					nil,
					nil,
					v3
				)
			end
			setIsSubmitting(true)
			setState2(nil)

			local v = {
				username = username,
				password = password,
				birthday = if birthday then birthday:FormatForEndpoint() else "",
				age = if birthday then birthday:GetAgeInYears() else nil,
				email = email,
				gender = gender,
			}

			local v6 = if submit then Promise.try(function()
					local result = submit(v)
					if not Promise.is(result) then
						return Promise.reject({})
					end
					return result
				end)
				elseif v4 and signupAgreementIds then signupAgreementIds():andThen(
					function(agreementIds)
						if agreementIds == nil then
							AccountUpgradeAnalytics.reportAgreementIdsMissing(flow, surface)
						end
						return AccountUpgradeRequest(roactService, {
							upgradeType = flowSpec.upgradeType,
							username = v.username,
							password = v.password,
							birthday = v.birthday,
							email = v.email,
							gender = v.gender,
							agreementIds = agreementIds,
						})
					end
				)
				else AccountUpgradeRequest(roactService, {
					upgradeType = flowSpec.upgradeType,
					username = v.username,
					password = v.password,
					birthday = v.birthday,
					email = v.email,
					gender = v.gender,
				})

			v6:andThen(function()
				if FFlagAccountUpgradeOAuthTelemetry and not hostReportsSubmit then
					AccountUpgradeAnalytics.reportSucceeded(flow, surface)
				end
				v5.submit()
				data.onSignUpComplete({
					isSuccess = true,
					username = if currentUsername ~= nil then username else nil,

					displayName = if currentUsername ~= nil and username ~= currentUsername then username else nil,
				})
			end, function(err)
				local err2
				if submit == nil then
					err2 = { errorCode = getAccountUpgradeErrorCode(err) }
				elseif type(err) == "table" then
					err2 = err
				else
					err2 = {}
				end
				local errorCode = err2.errorCode
				setIsSubmitting(false)
				setState2(err2)
				if data.onSignUpFailed then
					data.onSignUpFailed(errorCode)
				end
				if not hostReportsSubmit then
					authClientError(
						EventStreamConstants.Context.AccountUpgrade,
						if errorCode ~= nil then tostring(errorCode) else EventStreamConstants.State.Unknown,
						nil,
						v3
					)
					if FFlagAccountUpgradeOAuthTelemetry and not ref.current then
						ref.current = true
						AccountUpgradeAnalytics.reportFirstFailure(flow, surface, errorCode)
					end
				end
			end)
		end,
		{
			birthday,
			currentUsername,
			email,
			v3,
			flow,
			gender,
			signupAgreementIds,
			isSubmitting,
			v5.submit,
			roactService,
			password,
			data.onSignUpComplete,
			data.onSignUpFailed,
			submit,
			hostReportsSubmit,
			v4,
			flowSpec,
			surface,
			username,
		}
	)

	return {
		titleText = localization.titleText,
		subtitleText = localization.subtitleText,
		birthdayLabel = localization.birthdayLabel,
		birthday = birthday,
		birthdayText = formattedFullString,
		birthdayPlaceholder = localization.birthdayPlaceholder,
		usernameTitleTextKey = "Authentication.Login.Label.Username",
		usernameSummaryErrorTextKey = getSummaryErrorTextKey( -- inferred equivalent call
			fieldState,
			"Authentication.SignUp.Label.ErrorsWithUsername"
		),
		isUsernamePrerequisiteMet = fieldState.isUnlocked,
		fieldStates = fieldStates,
		usernameValidatorAdditionalProps = usernameValidatorAdditionalProps,
		usernamePlaceholder = localization.usernamePlaceholder,
		username = username,
		prefilledUsername = ref2.current,
		usernameSuggestions = usernameSuggestions,
		usernameSuggestionPrompt = `{localization.usernameSuggestionPrompt}:`,
		usernameSuggestionEventContext = if FFlagAccountUpgradeOAuthTelemetry and flow == AccountUpgradeFlow.OAuth
			then EventStreamConstants.Context.AccountUpgrade
			else nil,

		onUsernameSuggestionSelected = onUsernameSuggestionSelected,
		pillClicked = pillClicked,
		updatePillClicked = updatePillClicked,
		resetPillClicked = resetPillClicked,
		onUsernameValidated = onUsernameValidated,
		passwordTitleTextKey = "CommonUI.Messages.Label.Password",

		passwordSummaryErrorTextKey = if fieldState2
			then getSummaryErrorTextKey(fieldState2, "Authentication.SignUp.Label.ErrorsWithPassword") -- inferred equivalent call
			else "Authentication.SignUp.Label.ErrorsWithPassword",

		isPasswordPrerequisiteMet = if fieldState2 then fieldState2.isUnlocked else false,
		passwordValidatorAdditionalProps = passwordValidatorAdditionalProps,
		passwordPlaceholder = localization.passwordPlaceholder,
		onPasswordValidated = onPasswordValidated,
		hidePassword = hidePassword,
		emailLabel = localization.emailLabel,
		emailPlaceholder = localization.emailPlaceholder,
		email = email,
		emailError = localization.emailError,
		genderLabel = localization.genderLabel,
		femaleText = localization.femaleText,
		maleText = localization.maleText,
		gender = gender,
		saveText = localization.saveText,
		isSaveEnabled = isSaveEnabled,
		isSubmitting = isSubmitting,
		submitError = localization.submitError,
		legalText = localizationLegalText or localization.legalText,
		onLegalLinkActivated = onLegalLinkActivated,
		marketingConsentText = v5.text,
		isMarketingConsentChecked = v5.isChecked,
		isMarketingConsentDisabled = v5.isDisabled,
		onMarketingConsentToggled = v5.onToggled,
		boldFieldLabels = FFlagEnableDesktopSsoSignupDialog and flowSpec.boldFieldLabels == true,
		fitsDialogToContent = FFlagAccountUpgradeOAuthDialogFitsContent and flowSpec.fitsDialogToContent == true,
		auditContent = auditContent,
		isBirthdayPickerOpen = isBirthdayPickerOpen,
		hasBackdrop = data.hasBackdrop,
		onClose = onClose,
		confirmsClose = onClose ~= nil and flowSpec.signsOutOnDismiss,
		isCloseConfirmationOpen = isCloseConfirmationOpen,
		onCloseConfirmationBack = onCloseConfirmationBack,
		onSignOut = onSignOut2,
		onBirthdayActivated = onBirthdayActivated,
		onBirthdayConfirmed = onBirthdayConfirmed,
		onBirthdayPickerClosed = onBirthdayPickerClosed,
		onBirthdayPickerAllPicked = onBirthdayPickerAllPicked,
		onUsernameChanged = textFieldValue.onChanged,
		onPasswordChanged = textFieldValue2.onChanged,
		onEmailChanged = textFieldValue3.onChanged,
		onGenderChanged = onGenderChanged or setGender,
		onUsernameFocused = onUsernameFocused,
		onPasswordFocused = onPasswordFocused,
		onPasswordVisibilityToggle = onPasswordVisibilityToggle,
		onSaveActivated = onSaveActivated,
	}
end

return useAccountUpgradeViewModel