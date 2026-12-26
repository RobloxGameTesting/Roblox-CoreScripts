local AccountUpgrade = script:FindFirstAncestor("AccountUpgrade")
local parent = AccountUpgrade.Parent

local React = require(parent.React)

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local useFocusRoot = FocusNavigationUtils.useFocusRoot

local Foundation = require(parent.Foundation)
local Dialog = Foundation.Dialog
local View = Foundation.View
local Text = Foundation.Text
local Icon = Foundation.Icon
local IconSize = Foundation.Enums.IconSize
local IconVariant = Foundation.Enums.IconVariant
local ButtonVariant = Foundation.Enums.ButtonVariant
local DialogSize = Foundation.Enums.DialogSize
local Orientation = Foundation.Enums.Orientation

local useLocalization = require(parent.Localization).Hooks.useLocalization
local useMobilePage = require(AccountUpgrade.MobilePage.useMobilePage)
local FFlagLuaAppSsoLinkCandidate = require(AccountUpgrade.Flags.FFlagLuaAppSsoLinkCandidate)

local v = table.freeze({})

local function CloseConfirmationDialog(props)
	local tokens = Foundation.Hooks.useTokens()
	local mobilePage = useMobilePage()
	local ref = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isAutoFocusRoot = true,
	})
	local v2 = if FFlagLuaAppSsoLinkCandidate then props else v
	local testId = v2.testId or "account-upgrade-close-dialog"

	local localization = useLocalization({
		titleText = if v2.titleText then nil else v2.titleKey or "Authentication.SignUp.Header.CancelAccountCreation",
		bodyText = if v2.bodyText then nil else v2.bodyKey or "Authentication.SignUp.Subtitle.YoureAlmostThereClose",
		continueSetupText =
			if v2.primaryText then nil else v2.primaryKey or "Authentication.SignUp.Action.ContinueSetup",
		cancelText = if v2.secondaryText then nil else v2.secondaryKey or "Authentication.SignUp.Action.Cancel",
	})
	local texts = {
		titleText = v2.titleText or localization.titleText,
		bodyText = v2.bodyText or localization.bodyText,
		continueSetupText = v2.primaryText or localization.continueSetupText,
		cancelText = v2.secondaryText or localization.cancelText,
	}

	local state, setState = React.useState(false)
	local ref2 = React.useRef(false)
	local onSignOut = props.onSignOut
	local onActivated = React.useCallback(function()
		if ref2.current then
			return
		end
		ref2.current = true
		setState(true)
		onSignOut()
	end, { onSignOut })

	local onBack = props.onBack
	local onActivated2 = React.useCallback(function()
		if not ref2.current then
			onBack()
		end
	end, { onBack })

	local testId2 = `{testId}--title`
	local title
	if v2.icon then
		title = React.createElement(
			View,
			{ tag = "row align-y-center gap-small size-full-0 auto-y", LayoutOrder = 1 },
			{
				Icon = React.createElement(Icon, {
					name = v2.icon,
					variant = IconVariant.Filled,
					size = IconSize.Large,
					style = tokens.Color.System.Warning,
					LayoutOrder = 1,
					testId = `{testId}--icon`,
				}),
				Title = React.createElement(Text, {
					Text = texts.titleText,
					tag = "fill auto-y text-heading-small text-wrap text-align-x-left content-emphasis",
					LayoutOrder = 2,
					testId = testId2,
				}),
			}
		)
	else
		title = React.createElement(Text, {
			Text = texts.titleText,
			tag = "size-full-0 auto-y text-heading-small text-wrap text-align-x-left content-emphasis",
			LayoutOrder = 1,
			testId = testId2,
		})
	end

	local actions = {
		{
			text = texts.continueSetupText,
			variant = ButtonVariant.Emphasis,
			onActivated = onActivated2,
			isDisabled = state,
		},
		{
			text = texts.cancelText,
			variant = ButtonVariant.Standard,
			onActivated = onActivated,
			isLoading = state,
		},
	}

	return React.createElement(Dialog.Root, {
		ref = ref,
		size = DialogSize.Small,
		disablePortal = false,
		hasBackdrop = true,

		testId = testId,
	}, {
		Header = React.createElement(View, {
			tag = "col gap-xsmall size-full-0 auto-y",
			padding = {
				top = UDim.new(0, tokens.Size.Size_450),
				bottom = UDim.new(0, tokens.Padding.Large),
			},
			LayoutOrder = 1,
			testId = `{testId}--header`,
		}, {
			Title = title,
			Body = React.createElement(Dialog.Text, {
				Text = texts.bodyText,
				LayoutOrder = 2,
			}),
		}),
		Actions = React.createElement(Dialog.Actions, {
			LayoutOrder = 3,
			actions = actions,
			orientation = if mobilePage then Orientation.Vertical else Orientation.Horizontal,
		}),
	})
end

return CloseConfirmationDialog