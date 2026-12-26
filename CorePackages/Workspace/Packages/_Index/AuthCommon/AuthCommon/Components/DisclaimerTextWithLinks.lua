local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local LegalTextWithLinks = require(script.Parent.LegalTextWithLinks)
local useOpenDisclaimerLinks = require(AuthCommon.Hooks.useOpenDisclaimerLinks)
local RegisterAuditContent = require(AuthCommon.Components.RegisterAuditContent)
local RegisterAdditionalAuditContent = require(AuthCommon.Components.RegisterAdditionalAuditContent)

local parameters = {
	startTermsTag = '<a href="terms">',
	endTermsTag = "</a>",
	startPrivacyTag = '<a href="privacy">',
	endPrivacyTag = "</a>",
}

local function DisclaimerTextWithLinks(props)
	local enableAuditContentCapture = props.enableAuditContentCapture == true

	local clone = table.clone(parameters)
	clone[1] = props.textKey
	local localization = useLocalization({
		text = clone,
		template = if enableAuditContentCapture then props.textKey else nil,
	})

	local openDisclaimerLinks = useOpenDisclaimerLinks({
		ctx = props.ctx,
		state = props.state,
		origin = props.origin,
	})
	local onLinkActivated = React.useCallback(function(kind: string)
		if kind == "terms" then
			openDisclaimerLinks.openTerms()
		elseif kind == "privacy" then
			openDisclaimerLinks.openPrivacy()
		end
	end, { openDisclaimerLinks })

	return React.createElement(React.Fragment, nil, {
		Text = React.createElement(LegalTextWithLinks, {
			text = localization.text,
			onLinkActivated = onLinkActivated,
			LayoutOrder = props.LayoutOrder,
		}),
		TextAuditContent = if enableAuditContentCapture
			then React.createElement(RegisterAuditContent, {
				translationKey = props.textKey,
				translatedSourceString = localization.template,
				parameters = parameters,
			})
			else nil,

		TermsLinkAuditContent = if enableAuditContentCapture
			then React.createElement(RegisterAdditionalAuditContent, {
				contentKey = "termsLink",
				value = UrlBuilder.static.about.terms(),
			})
			else nil,

		PrivacyLinkAuditContent = if enableAuditContentCapture
			then React.createElement(RegisterAdditionalAuditContent, {
				contentKey = "privacyLink",
				value = UrlBuilder.static.about.privacy(),
			})
			else nil,
	})
end

return DisclaimerTextWithLinks