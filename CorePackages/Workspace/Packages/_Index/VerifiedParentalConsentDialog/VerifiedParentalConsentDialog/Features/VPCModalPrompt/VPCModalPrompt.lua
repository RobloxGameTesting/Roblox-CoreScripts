local VerifiedParentalConsentDialog = script:FindFirstAncestor("VerifiedParentalConsentDialog")
local parent = VerifiedParentalConsentDialog.Parent
local React = require(parent.React)

local UIBlox = require(parent.UIBlox)
local Images = UIBlox.App.ImageSet.Images
local useLocalization = require(parent.Localization).Hooks.useLocalization

local AlertPrompt = require(VerifiedParentalConsentDialog.Components.AlertPrompt)
local VPCModalType = require(VerifiedParentalConsentDialog.VPCModalType)

local function VPCModalPrompt(props)
	local messages = {
		EnablePurchase = {
			props.isActionable and "Common.VerifiedParentalConsent.Description.SpendingRestrictionWithSettings" or "Common.VerifiedParentalConsent.Description.SpendingRestrictionWithoutSettings",
		},
	}

	local localization = useLocalization({
		title = "Common.VerifiedParentalConsent.Label.AskParent",
		message = messages[props.modalType],
	})

	return React.createElement(AlertPrompt, {
		title = localization.title,
		titleIcon = Images["icons/graphic/lock_xxlarge"],
		bodyText = localization.message,
		onDismiss = props.onDismiss,
		isActionable = props.isActionable,
		screenSize = props.screenSize,
		onAction = props.onAction,
	})
end

return VPCModalPrompt