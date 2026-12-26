local AccountUpgrade = script:FindFirstAncestor("AccountUpgrade")
local parent = AccountUpgrade.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local registerAuditContent = require(parent.AuthCommon).Components.RegisterAuditContent
local legalTextWithLinks = require(parent.AuthCommon).Components.LegalTextWithLinks
local AccountUpgradeFields = require(script.Parent.AccountUpgradeFields)
local AccountUpgradeFieldError = require(script.Parent.AccountUpgradeFieldError)
local BirthdayPickerSheet = require(script.Parent.BirthdayPickerSheet)
local CloseConfirmationDialog = require(script.Parent.CloseConfirmationDialog)
local MarketingConsentCheckbox = require(script.Parent.MarketingConsentCheckbox)
local AccountUpgradeDialog = require(AccountUpgrade.SuccessModal.AccountUpgradeDialog)
local AccountUpgradeDialogActions = require(AccountUpgrade.SuccessModal.AccountUpgradeDialogActions)
local AccountUpgradeField = require(AccountUpgrade.AccountUpgradeField)
local FFlagAccountUpgradeOAuthTelemetry = require(AccountUpgrade.Flags.FFlagAccountUpgradeOAuthTelemetry)

local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize

local function noop() end

local function createAuditContent(auditContent)
	local children = {}
	for _, props in auditContent do
		children[props.translationKey] = React.createElement(registerAuditContent, props)
	end
	return React.createElement(React.Fragment, nil, children)
end

local function AccountUpgradeView(props)
	local isDisabled = not props.isSaveEnabled and not props.isSubmitting
	local hasFieldState = props.fieldStates[AccountUpgradeField.Birthday] ~= nil

	local onClose = props.onClose
	local callback = React.useCallback(function(_)
		if onClose then
			onClose()
		end
	end, { onClose })
	local onSignOut = props.onSignOut

	local content = React.createElement(View, {
		tag = {
			["col size-full-0 auto-y"] = true,
			["padding-top-xsmall"] = props.subtitleText ~= nil,
		},
		testId = "AccountUpgradeContent",
	}, {
		Body = React.createElement(
			View,
			{ tag = "col gap-xlarge size-full-0 auto-y", LayoutOrder = 1, testId = "AccountUpgradeBody" },
			{
				Fields = React.createElement(AccountUpgradeFields, {
					form = props,
					LayoutOrder = 1,
				}),
				Actions = React.createElement(
					View,
					{ tag = "col gap-large size-full-0 auto-y", LayoutOrder = 2 },
					{
						MarketingConsent = if props.marketingConsentText ~= nil
							then React.createElement(MarketingConsentCheckbox, {
								text = props.marketingConsentText,
								isChecked = props.isMarketingConsentChecked == true,
								isDisabled = props.isSubmitting or props.isMarketingConsentDisabled == true,
								onToggled = props.onMarketingConsentToggled or noop,
								size = InputSize.Small,
								LayoutOrder = 1,
							})
							else nil,

						Submit = React.createElement(
							View,
							{ tag = "col gap-small size-full-0 auto-y", LayoutOrder = 2 },
							{
								Buttons = React.createElement(AccountUpgradeDialogActions, {
									LayoutOrder = 1,
									buttons = {
										{
											text = props.saveText,
											variant =
												if isDisabled then ButtonVariant.Standard else ButtonVariant.Emphasis,
											onActivated = props.onSaveActivated,
											isDisabled = isDisabled,
											isLoading = props.isSubmitting,
										},
									},
								}),
								Error = React.createElement(AccountUpgradeFieldError, {
									text = props.submitError,
									LayoutOrder = 2,
									testId = "AccountUpgradeSubmitError",
								}),
								LegalText = if props.legalText
									then React.createElement(legalTextWithLinks, {
										text = props.legalText,
										onLinkActivated = props.onLegalLinkActivated,
										LayoutOrder = 3,
										testId = "AccountUpgradeLegalText",
									})
									else nil,
							}
						),
					}
				),
			}
		),

		AuditContent = if props.auditContent then createAuditContent(props.auditContent) else nil,
	})

	return React.createElement(AccountUpgradeDialog, {
		title = props.titleText,
		subtitle = props.subtitleText,
		onClose = if onClose and not props.confirmsClose then callback else nil,
		onCloseActivated = if props.confirmsClose then onClose else nil,
		hasBackdrop = props.hasBackdrop,
		fitsContent = props.fitsDialogToContent,
		isFocusable = not (props.isBirthdayPickerOpen or props.isCloseConfirmationOpen),
		children = {
			Content = content,
			BirthdayPicker = if hasFieldState
				then React.createElement(BirthdayPickerSheet, {
					isOpen = props.isBirthdayPickerOpen,
					birthday = props.birthday,
					onClose = props.onBirthdayPickerClosed,
					onConfirm = props.onBirthdayConfirmed,
					onAllPicked = if FFlagAccountUpgradeOAuthTelemetry then props.onBirthdayPickerAllPicked else nil,
				})
				else nil,

			CloseConfirmation = if props.isCloseConfirmationOpen and onSignOut
				then React.createElement(CloseConfirmationDialog, {
					onBack = props.onCloseConfirmationBack,
					onSignOut = onSignOut,
				})
				else nil,
		},
	})
end

return AccountUpgradeView