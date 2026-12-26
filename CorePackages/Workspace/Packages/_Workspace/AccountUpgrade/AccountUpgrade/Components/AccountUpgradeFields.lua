local AccountUpgrade = script:FindFirstAncestor("AccountUpgrade")
local parent = AccountUpgrade.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local AuthCommon = require(parent.AuthCommon)
local AuthSignup = require(parent.AuthSignup)
local SharedFlags = require(parent.SharedFlags)
local UsernameFieldWithSuggestions = require(script.Parent.UsernameFieldWithSuggestions)
local AccountUpgradeFieldError = require(script.Parent.AccountUpgradeFieldError)
local AccountUpgradeField = require(AccountUpgrade.AccountUpgradeField)
local resolveFieldStates = require(AccountUpgrade.Utils.resolveFieldStates)

local GetFFlagAuthCollapsingValidatorFoundationInput = SharedFlags.GetFFlagAuthCollapsingValidatorFoundationInput

local CollapsingTextInputValidator = AuthSignup.Components.CollapsingTextInputValidator
local PasswordValidator = AuthSignup.Thunks.PasswordValidator

local View = Foundation.View
local Text = Foundation.Text
local Icon = Foundation.Icon
local InputLabel = Foundation.InputLabel
local TextInput = Foundation.TextInput
local Chip = Foundation.Chip

local InputSize = Foundation.Enums.InputSize
local InputLabelSize = Foundation.Enums.InputLabelSize
local ChipSize = Foundation.Enums.ChipSize
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize

local UIConstants = AuthCommon.Common.UIConstants
local UserGender = AuthCommon.Enums.UserGender
local formatBoldRichText = AuthCommon.Utils.formatBoldRichText

local function AccountUpgradeFields(props)
	local form = props.form
	local isLarge = props.size == InputSize.Large
	local v = if isLarge then InputSize.Large else InputSize.Medium
	local v2 = if isLarge then InputLabelSize.Large else InputLabelSize.Medium
	local size = if isLarge then ChipSize.Large else ChipSize.Medium
	local tokens = Foundation.Hooks.useTokens()
	local isFemale = form.gender == UserGender.Female
	local isMale = form.gender == UserGender.Male

	local fFlagAuthCollapsingValidatorFoundationInput = GetFFlagAuthCollapsingValidatorFoundationInput()

	local color3 = tokens.Color.Content.Default.Color3
	local fieldStates = form.fieldStates
	local boldLabels = props.boldLabels == true or form.boldFieldLabels == true
	local function labelText(label: string) -- 3 equivalent calls inferred from this helper
		return if boldLabels then formatBoldRichText(label) else label
	end

	return React.createElement(View, {
		tag = "col gap-large size-full-0 auto-y",
		LayoutOrder = props.LayoutOrder,
	}, {
		BirthdayField = if fieldStates[AccountUpgradeField.Birthday] ~= nil
			then React.createElement(
				View,
				{ tag = "col gap-small size-full-0 auto-y", LayoutOrder = 1 },
				{
					Label = React.createElement(InputLabel, {
						Text = labelText(form.birthdayLabel), -- inferred equivalent call
						RichText = boldLabels,
						isRequired = true,
						size = v2,
						LayoutOrder = 1,
						testId = "AccountUpgradeBirthdayLabel",
					}),

					BirthdayButton = React.createElement(View, {
						tag = {
							["row flex-between align-y-center padding-medium stroke-standard stroke-position-inner radius-medium stroke-emphasis"] = true,
							["size-full-1000"] = not isLarge,
							["size-full-1200"] = isLarge,
						},
						onActivated = form.onBirthdayActivated,
						LayoutOrder = 2,
						testId = "AccountUpgradeBirthdayField",
					}, {
						Text = React.createElement(Text, {
							Text = if form.birthdayText ~= "" then form.birthdayText else form.birthdayPlaceholder,
							tag = {
								["auto-xy text-align-x-left"] = true,
								["text-body-medium"] = not isLarge,
								["text-body-large"] = isLarge,
								["content-emphasis"] = form.birthdayText ~= "",
								["content-muted"] = form.birthdayText == "",
							},
							LayoutOrder = 1,
						}),
						CalendarIcon = React.createElement(Icon, {
							name = IconName.Calendar,
							size = IconSize.Small,
							style = tokens.Color.Content.Muted,
							LayoutOrder = 2,
							testId = "AccountUpgradeBirthdayIcon",
						}),
					}),
				}
			)
			else nil,

		UsernameField = if fieldStates[AccountUpgradeField.Username] ~= nil
			then React.createElement(UsernameFieldWithSuggestions, {
				LayoutOrder = 2,
				titleTextKey = form.usernameTitleTextKey,
				isTitleBold = boldLabels,
				inputSize = v,
				titleSize = v2,
				summaryErrorTextKey = form.usernameSummaryErrorTextKey,
				isPrerequisiteMet = form.isUsernamePrerequisiteMet,
				validatorAdditionalProps = form.usernameValidatorAdditionalProps,
				placeholderText = form.usernamePlaceholder,
				username = form.username,
				prefilledUsername = form.prefilledUsername,
				suggestions = form.usernameSuggestions,
				suggestionPrompt = form.usernameSuggestionPrompt,
				eventContext = form.usernameSuggestionEventContext,
				onSuggestionSelected = form.onUsernameSuggestionSelected,
				pillClicked = form.pillClicked,
				updatePillClicked = form.updatePillClicked,
				resetPillClicked = form.resetPillClicked,
				onTextChanged = form.onUsernameChanged,
				onTextValidated = form.onUsernameValidated,
				onFocused = form.onUsernameFocused,
				onIssueConditionChanged = form.onUsernameIssueConditionChanged,
				useFoundationTextInput = fFlagAuthCollapsingValidatorFoundationInput,
				contentGap = tokens.Gap.Small,
				colorContentOverride = color3,
			})
			else nil,

		PasswordField = if fieldStates[AccountUpgradeField.Password] ~= nil
			then React.createElement(
				View,
				{ tag = "col size-full-0 auto-y", LayoutOrder = 3, testId = "AccountUpgradePasswordField" },
				{
					Validator = React.createElement(CollapsingTextInputValidator, {
						layoutOrder = 1,
						titleTextKey = form.passwordTitleTextKey,
						summaryErrorTextKey = form.passwordSummaryErrorTextKey,
						prerequisiteMet = form.isPasswordPrerequisiteMet,
						placeholderText = form.passwordPlaceholder,
						textInputType =
							if form.hidePassword then Enum.TextInputType.Password else Enum.TextInputType.PasswordShown,
						returnKeyType = Enum.ReturnKeyType.Next,
						validator = PasswordValidator,
						validatorAdditionalProps = form.passwordValidatorAdditionalProps,
						onInputTextChanged = form.onPasswordChanged,
						onInputTextValidated = form.onPasswordValidated,
						textBoxFocusedCallback = form.onPasswordFocused,
						useFoundationTextInput = fFlagAuthCollapsingValidatorFoundationInput,
						useFoundationTitle = true,
						foundationInputSize = v,
						foundationTitleSize = v2,
						foundationTitleIsRequired = true,
						foundationTitleIsBold = boldLabels,
						foundationIconTrailing = {
							name = if form.hidePassword
								then UIConstants.HIDE_PASSWORD_ICON
								else UIConstants.SHOW_PASSWORD_ICON,
							onActivated = form.onPasswordVisibilityToggle,
						},
						paddingTopOverride = 0,
						contentGapOverride = tokens.Gap.Small,
						useTrailingPadding = true,
						colorContentOverride = color3,
					}),
				}
			)
			else nil,

		EmailField = if fieldStates[AccountUpgradeField.Email] ~= nil
			then React.createElement(
				View,
				{ tag = "col gap-small size-full-0 auto-y", LayoutOrder = 4 },
				{
					Label = React.createElement(InputLabel, {
						Text = labelText(form.emailLabel), -- inferred equivalent call
						RichText = boldLabels,
						size = v2,
						LayoutOrder = 1,
						testId = "AccountUpgradeEmailLabel",
					}),
					Input = React.createElement(TextInput, {
						text = form.email,
						placeholder = form.emailPlaceholder,
						textInputType = Enum.TextInputType.Email,
						onChanged = form.onEmailChanged,
						hasError = form.emailError ~= nil and form.emailError ~= "",
						label = "",
						width = UDim.new(1, 0),
						size = v,
						LayoutOrder = 2,
						testId = "AccountUpgradeEmailInput",
					}),
					Error = React.createElement(AccountUpgradeFieldError, {
						text = form.emailError,
						LayoutOrder = 3,
					}),
				}
			)
			else nil,

		GenderField = if fieldStates[AccountUpgradeField.Gender] ~= nil
			then React.createElement(
				View,
				{ tag = "col gap-small size-full-0 auto-y", LayoutOrder = 5 },
				{
					Label = React.createElement(InputLabel, {
						Text = labelText(form.genderLabel), -- inferred equivalent call
						RichText = boldLabels,
						size = v2,
						LayoutOrder = 1,
						testId = "AccountUpgradeGenderLabel",
					}),
					Options = React.createElement(
						View,
						{ tag = "row gap-small size-full-0 auto-y", LayoutOrder = 2 },
						{
							Female = React.createElement(Chip, {
								text = form.femaleText,
								leading = IconName.HeadFemale,
								size = size,
								isChecked = isFemale,
								onActivated = function()
									form.onGenderChanged(if isFemale then UserGender.Unknown else UserGender.Female)
								end,
								LayoutOrder = 1,
								testId = "AccountUpgradeGenderFemale",
							}),
							Male = React.createElement(Chip, {
								text = form.maleText,
								leading = IconName.HeadMale,
								size = size,
								isChecked = isMale,
								onActivated = function()
									form.onGenderChanged(if isMale then UserGender.Unknown else UserGender.Male)
								end,
								LayoutOrder = 2,
								testId = "AccountUpgradeGenderMale",
							}),
						}
					),
				}
			)
			else nil,
	})
end

return AccountUpgradeFields