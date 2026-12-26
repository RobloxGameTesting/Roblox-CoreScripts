local AmpUpsell = script:FindFirstAncestor("AmpUpsell")
local parent = AmpUpsell.Parent

local React = require(parent.React)

local QRDeepLinkDialog = require(parent.IdentityVerification).QRDeepLinkDialog
local useLocalization = require(parent.Localization).Hooks.useLocalization

local AuthAnalytics = require(parent.AuthAnalytics)
local authButtonClick = AuthAnalytics.Events.authButtonClick

local function FAEWithQRCodeUpsell(props)
	local appsFlyerLink = props.appsFlyerLink
	local onCancel = props.onCancel
	local sessionId = props.sessionId
	local entryPointEventCtx = props.entryPointEventCtx

	local localization = useLocalization({
		title = "Amp.FAEUpsell.Modal.QRCode.Title",
		description = "Amp.FAEUpsell.Modal.QRCode.Description",
		footer = "Amp.FAEUpsell.Modal.QRCode.Footer",
	})

	local onClose = React.useCallback(function()
		authButtonClick(entryPointEventCtx, "closeFaeQR", sessionId)
		onCancel()
	end, { onCancel, sessionId, entryPointEventCtx })

	return React.createElement(QRDeepLinkDialog, {
		deeplink = appsFlyerLink,
		title = localization.title,
		description = localization.description,
		footer = localization.footer,
		onClose = onClose,
	})
end

return FAEWithQRCodeUpsell