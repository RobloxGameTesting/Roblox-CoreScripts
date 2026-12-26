local InterstitialAdPlayer = script:FindFirstAncestor("InterstitialAdPlayer")
local parent = InterstitialAdPlayer.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local Responsive = require(parent.Responsive)

local Button = Foundation.Button
local Dialog = Foundation.Dialog
local Text = Foundation.Text
local View = Foundation.View
local ButtonVariant = Foundation.Enums.ButtonVariant
local DialogSize = Foundation.Enums.DialogSize
local InputSize = Foundation.Enums.InputSize
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local useFocusRoot = FocusNavigationUtils.useFocusRoot
local useLocalization = Localization.Hooks.useLocalization

local defineFastFlag = game:DefineFastFlag("LuaAppInterstitialAdLocalizedCopy", false)
local text = if defineFastFlag
	then nil
	else 'You are seeing this ad based on non-personalized factors that may include device info, location, and age to serve you appropriate content. To change your Ad Preferences, visit the "Privacy & Content Maturity" page under account settings.'
local text2 = if defineFastFlag
	then nil
	else "This may disconnect you from current experience and prevent you from rejoining the same server with your friends later."

local function WhyThisAdDialog(props)
	local name = if props.payerName ~= "" then props.payerName else props.advertiserName
	local localization = useLocalization(if defineFastFlag then {
		Title = "CoreScripts.Ads.Label.WhyThisAd",
		LearnMore = "InGame.CommonUI.Badge.Popup.LearnMoreLink",
		Disclosure = "CoreScripts.Ads.Label.InterstitialAdDisclosure",
		PaidForBy = { "CoreScripts.Ads.Label.InterstitialAdPaidForBy", PayerName = name },
		LeaveWarning = "CoreScripts.Ads.Label.InterstitialLeaveWarning",
	} else {
		Title = "CoreScripts.Ads.Label.WhyThisAd",
		LearnMore = "InGame.CommonUI.Badge.Popup.LearnMoreLink",
	})
	local ref = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isAutoFocusRoot = true,
	})

	local isDirectional = Responsive.usePreferredInput() == Responsive.Input.Directional
	local flag = props.learnMoreUrl ~= ""

	local text3
	if defineFastFlag then
		text3 = if name ~= "" then `{localization.Disclosure} {localization.PaidForBy}` else localization.Disclosure
	elseif name ~= "" then
		text3 = `{text} This sponsorship was paid for by {name}.`
	else
		text3 = text
	end

	return React.createElement(Dialog.Root, {
		ref = ref,
		size = DialogSize.Small,
		disablePortal = false,
		hasBackdrop = true,
		onClose = if isDirectional then nil else props.onClose,
	}, {
		Title = React.createElement(Dialog.Title, { text = localization.Title }),
		Content = React.createElement(Dialog.Content, nil, {
			Column = React.createElement(View, { tag = "col gap-large size-full-0 auto-y" }, {
				Body = React.createElement(Dialog.Text, { LayoutOrder = 1, Text = text3 }),

				LearnMore = if flag
					then React.createElement(View, {
						LayoutOrder = 2,
						tag = "col gap-medium size-full-0 auto-y",
					}, {
						Button = React.createElement(Button, {
							LayoutOrder = 1,
							text = localization.LearnMore,
							icon = "arrow-up-right-from-square",
							variant = ButtonVariant.Utility,
							size = InputSize.Medium,
							onActivated = function()
								props.onLearnMore(props.learnMoreUrl)
							end,
						}),
						LeaveWarning = React.createElement(Text, {
							LayoutOrder = 2,
							tag = "size-full-0 auto-y text-body-small text-wrap text-align-x-left content-default",
							Text = if defineFastFlag then localization.LeaveWarning else text2,
						}),
					})
					else nil,
			}),
		}),
	})
end

return WhyThisAdDialog