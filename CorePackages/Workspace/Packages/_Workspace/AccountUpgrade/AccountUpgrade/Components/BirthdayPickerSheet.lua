local AccountUpgrade = script:FindFirstAncestor("AccountUpgrade")
local parent = AccountUpgrade.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local AuthSignup = require(parent.AuthSignup)
local SharedFlags = require(parent.SharedFlags)

local useRequireManualSelection = require(AccountUpgrade.Hooks.useRequireManualSelection)
local FFlagAccountUpgradeOAuthTelemetry = require(AccountUpgrade.Flags.FFlagAccountUpgradeOAuthTelemetry)
local AccountUpgradeDialog = require(AccountUpgrade.SuccessModal.AccountUpgradeDialog)
local AccountUpgradeDialogActions = require(AccountUpgrade.SuccessModal.AccountUpgradeDialogActions)

local BirthdayPicker = AuthSignup.Components.BirthdayPicker
local useValidatedBirthday = AuthSignup.Hooks.useValidatedBirthday

local FIntSinglePageSignupMinimumAge = SharedFlags.FIntSinglePageSignupMinimumAge

local ButtonVariant = Foundation.Enums.ButtonVariant

local function BirthdayPickerDialog(props)
	local validatedBirthday, fn = useValidatedBirthday(FIntSinglePageSignupMinimumAge)

	local requireManualSelection = useRequireManualSelection()

	local onAllPicked = props.onAllPicked
	local ref = if FFlagAccountUpgradeOAuthTelemetry then React.useRef(false) else nil

	local updateBirthday = if FFlagAccountUpgradeOAuthTelemetry
		then React.useCallback(function(p: number?, p2: number?, p3: number?)
			fn(p, p2, p3)
			if onAllPicked and ref and not ref.current and p and p2 and p3 then
				ref.current = true
				onAllPicked()
			end
		end, { fn, onAllPicked, ref })
		else nil

	local onConfirm = props.onConfirm
	local onActivated = React.useCallback(function()
		if validatedBirthday ~= nil then
			onConfirm(validatedBirthday)
		end
	end, { validatedBirthday, onConfirm })

	local onClose = props.onClose
	local onClose2 = React.useCallback(function(_)
		onClose()
	end, { onClose })

	local localization = useLocalization({
		titleText = "Authentication.SignUp.Label.SelectBirthdaySentenceCase",
		confirmText = "Authentication.SignUp.Button.OKCaptialized",
	})

	local birthday = props.birthday
	local month = if birthday then birthday.Month else nil
	local day = if birthday then birthday.Day else nil
	local year = if birthday then birthday.Year else nil

	return React.createElement(AccountUpgradeDialog, {
		title = localization.titleText,
		onClose = onClose2,
		hasBackdrop = true,
		testId = "account-upgrade-birthday-dialog",
		children = {
			Picker = React.createElement(BirthdayPicker, {
				layoutOrder = 1,
				minAgeAllowed = FIntSinglePageSignupMinimumAge,
				requireManualSelection = requireManualSelection,
				updateBirthday = updateBirthday or fn,
				initialMonth = month,
				initialDay = day,
				initialYear = year,
			}),
		},

		actions = React.createElement(AccountUpgradeDialogActions, {
			LayoutOrder = 3,
			testId = "account-upgrade-birthday-dialog-actions",
			buttons = {
				{
					text = localization.confirmText,
					variant = ButtonVariant.Emphasis,
					onActivated = onActivated,
					isDisabled = validatedBirthday == nil,
				},
			},
		}),
	})
end

local function BirthdayPickerSheet(props)
	if not props.isOpen then
		return nil
	end

	return React.createElement(BirthdayPickerDialog, props)
end

return BirthdayPickerSheet