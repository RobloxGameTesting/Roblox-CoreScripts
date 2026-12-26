local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local React = require(parent.React)

local AuthAnalytics = require(parent.AuthAnalytics)
local authButtonClick = AuthAnalytics.Events.authButtonClick
local authFormInteraction = AuthAnalytics.Events.authFormInteraction
local authModalShown = AuthAnalytics.Events.authModalShown
local authMsgShown = AuthAnalytics.Events.authMsgShown
local authPageload = AuthAnalytics.Events.authPageload

local Types = require(AmpV2Wizard.Types)
local OdpAnalytics = require(AmpV2Wizard.OdpAnalytics)
local OdpAnalyticsConstants = require(AmpV2Wizard.OdpAnalyticsConstants)

local config = {
	WizardLaunch = "ampWizard",
	Prologue = "odpPrologue",
	RemoteParentRequest = "remoteParentEmailRequest",
}

local _ = {
	AskParent = "askParent",
	EmailModal = "emailModal",
	Email = "email",
	ErrorMessage = "errorMessage",
	RequestSent = "requestSent",
}

local _ = {
	Submit = "submit",
	Retry = "retry",
	Ok = "ok",
}

local _ = {
	OdpAndRemote = "odpAndRemote",
	RemoteOnly = "remoteOnly",
	OdpOnly = "odpOnly",
}

local _ = {
	WizardLaunch = "AMP wizard launch",
	Prologue = "Ask your parent - You need parent approval to {takeChildAction}.",
	AskInPerson = "Ask in person",
	AskViaEmail = "Send an email",
	AskParent = "Ask my parent",
	Close = "X icon",
	EmailScreen = "Enter parent's email - Ask your parents to help you with this step. We'll send an email to your parent to verify their age and link them to your account. Parents, after linking, you'll get access to parental controls and insights on your child's screen time, spending, and more.",
	ParentEmail = "Parent's email",
	SendEmail = "Send Email",
	RequestSent = "Email sent",
	Ok = "Email sent > OK",
	Retry = "Something went wrong > Retry",
	Cancel = "Something went wrong > Cancel",
}

local v = { btn = OdpAnalyticsConstants.Buttons.AskParent, associatedText = "Ask my parent" }
local cancel = { btn = OdpAnalyticsConstants.Buttons.Close, associatedText = "X icon" }

local dict = {
	odpAndRemote = {
		ODP = { btn = OdpAnalyticsConstants.Buttons.AskInPerson, associatedText = "Ask in person" },
		Remote = { btn = OdpAnalyticsConstants.Buttons.EmailParent, associatedText = "Send an email" },
		Cancel = cancel,
	},
	remoteOnly = { Remote = v, Cancel = cancel },
	odpOnly = { ODP = v, Cancel = cancel },
}

local function buildState(analyticsSessionId: string?, analyticsString: string?, surface: string?, p: string?) -- 2 equivalent calls inferred from this helper
	return OdpAnalytics.joinTokens({ analyticsSessionId, analyticsString, OdpAnalytics.childUserId(), surface, p })
end

local function getPrologueType(p: number, kind: string?): string
	if p == 1 then
		return kind == "ODP" and "odpOnly" or "remoteOnly"
	end
	return "odpAndRemote"
end

local function sendWizardLaunch(dict, p: string?, p2: string?, p3: string?, p4: string?, p5: string?)
	local v = if dict ~= nil then dict[OdpAnalyticsConstants.AGE_GROUP_KEY] else nil
	local joinedTokens = OdpAnalytics.joinTokens({
		p,
		v,
		OdpAnalytics.childUserId(),
		p2,
		p3,
		p4,
		p5,
	})
	authPageload("ampWizard", joinedTokens, nil, nil, nil, "AMP wizard launch")
end

local function createVpcEntryAnalytics(analyticsStrings, analyticsSessionId: string?, surface: string?, p: string?)
	local analyticsString =
		if analyticsStrings ~= nil then analyticsStrings[OdpAnalyticsConstants.AGE_GROUP_KEY] else nil
	local function prologueState(p: string) -- 2 equivalent calls inferred from this helper
		return OdpAnalytics.joinTokens({ buildState(analyticsSessionId, analyticsString, surface), p }) -- inferred equivalent call
	end
	local state = buildState(analyticsSessionId, analyticsString, surface, p) -- inferred equivalent call
	local function remoteButtonClick(a: string, b: string)
		authButtonClick("remoteParentEmailRequest", a, state, nil, nil, nil, nil, b)
	end

	return {
		prologueShown = function(p: string)
			authModalShown(
				"odpPrologue",
				prologueState(p), -- inferred equivalent call
				"askParent",
				nil,
				"Ask your parent - You need parent approval to {takeChildAction}."
			)
		end,
		prologueButtonClick = function(key: string, key2: string)
			local entry = dict[key2]
			local v = if entry ~= nil then entry[key] else nil
			if v == nil then
				return
			end
			authButtonClick(
				"odpPrologue",
				v.btn,
				prologueState(key2), -- inferred equivalent call
				nil,
				nil,
				nil,
				nil,
				v.associatedText
			)
		end,
		remoteEmailShown = function()
			authModalShown(
				"remoteParentEmailRequest",
				state,
				"emailModal",
				nil,
				"Enter parent's email - Ask your parents to help you with this step. We'll send an email to your parent to verify their age and link them to your account. Parents, after linking, you'll get access to parental controls and insights on your child's screen time, spending, and more."
			)
		end,
		remoteEmailEntered = function()
			authFormInteraction(
				"remoteParentEmailRequest",
				"email",
				state,
				nil,
				nil,
				"Parent's email"
			)
		end,
		remoteEmailSubmit = function()
			authButtonClick(config.RemoteParentRequest, "submit", state, nil, nil, nil, nil, "Send Email")
		end,
		remoteRequestSent = function()
			authMsgShown("remoteParentEmailRequest", state, "requestSent", nil, "Email sent")
		end,
		remoteRequestOk = function()
			authButtonClick(config.RemoteParentRequest, "ok", state, nil, nil, nil, nil, "Email sent > OK")
		end,
		remoteRequestError = function(value: string?)
			authMsgShown("remoteParentEmailRequest", state, "errorMessage", value or "unknown")
		end,
		remoteRequestRetry = function()
			authButtonClick(
				config.RemoteParentRequest, "retry", state, nil, nil, nil, nil, "Something went wrong > Retry"
			)
		end,
		remoteRequestCancel = function()
			local cancel = OdpAnalyticsConstants.Buttons.Cancel
			authButtonClick(
				config.RemoteParentRequest, cancel, state, nil, nil, nil, nil, "Something went wrong > Cancel"
			)
		end,
		remoteRequestClose = function()
			local close = OdpAnalyticsConstants.Buttons.Close
			authButtonClick(config.RemoteParentRequest, close, state, nil, nil, nil, nil, "X icon")
		end,
	}
end

local function useVpcEntryAnalytics(data, p: string?)
	local surface = data.analytics.surface
	return React.useMemo(function()
		return createVpcEntryAnalytics(data.analyticsStrings, data.analyticsSessionId, surface, p)
	end, { data.analyticsStrings, data.analyticsSessionId, surface, p })
end

return {
	getPrologueType = getPrologueType,
	sendWizardLaunch = sendWizardLaunch,
	createVpcEntryAnalytics = createVpcEntryAnalytics,
	useVpcEntryAnalytics = useVpcEntryAnalytics,
}