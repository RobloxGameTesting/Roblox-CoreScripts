local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local React = require(parent.React)

local Players = game:GetService("Players")

local AuthAnalytics = require(parent.AuthAnalytics)
local authButtonClick = AuthAnalytics.Events.authButtonClick
local authFormInteraction = AuthAnalytics.Events.authFormInteraction
local authModalShown = AuthAnalytics.Events.authModalShown
local authMsgShown = AuthAnalytics.Events.authMsgShown
local authPageload = AuthAnalytics.Events.authPageload

local Types = require(AmpV2Wizard.Types)
local OdpAnalyticsConstants = require(AmpV2Wizard.OdpAnalyticsConstants)

local function childUserId(): string -- 1 equivalent call inferred from this helper
	return tostring(Players.LocalPlayer and Players.LocalPlayer.UserId or 0)
end

local function joinTokens(items): string
	local texts = {}
	for _, item in items do
		if item ~= nil and item ~= "" then
			table.insert(texts, tostring(item))
		end
	end
	return table.concat(texts, " ")
end

local function buildState(p: string?, p2: string?, p3: string?) -- 9 equivalent calls inferred from this helper
	return joinTokens({ p, p2, childUserId(), p3 }) -- inferred equivalent call
end

local function requestDetails(p) -- 1 equivalent call inferred from this helper
	local requestDetails2 = if p ~= nil then p.requestDetails else nil
	return if type(requestDetails2) == "table" then requestDetails2 else nil
end

local function settingNameFromRequestDetails(details)
	if details == nil then
		return nil
	end
	local foundKey
	for k in details do
		if type(k) ~= "string" or k == "" or foundKey ~= nil then
			return nil
		end
		foundKey = k
	end
	return foundKey
end

local function buildParentalState(p: string, kind: string?, analyticsString: string?, p2, p3: string?, p4: string?)
	if kind == nil or kind == "" then
		return nil
	end
	local details = requestDetails(p2) -- inferred equivalent call
	if p == OdpAnalyticsConstants.Contexts.GameJoin then
		local universeId = if p2 ~= nil then p2.universeId else nil
		if universeId == nil or tostring(universeId) == "" then
			universeId = if details ~= nil then details.universeId else nil
		end
		if universeId == nil or tostring(universeId) == "" then
			return nil
		end
		return buildState(kind, analyticsString, joinTokens({ universeId, "odp", p3 }))
	elseif p == OdpAnalyticsConstants.Contexts.Settings then
		local foundKey = settingNameFromRequestDetails(details)
		if foundKey == nil then
			return nil
		end
		local state = buildState(kind, analyticsString, joinTokens({ p4, p3 })) -- inferred equivalent call
		return `unlockSetting {foundKey} odp {state}`
	end
	return nil
end

local function createOdpAnalytics(analyticsStrings, analyticsSessionId: string?)
	local analyticsString =
		if analyticsStrings ~= nil then analyticsStrings[OdpAnalyticsConstants.AGE_GROUP_KEY] else nil
	local analyticsString2 =
		if analyticsStrings ~= nil then analyticsStrings[OdpAnalyticsConstants.ASK_COPY_VARIANT_KEY] else nil
	local analyticsString3 =
		if analyticsStrings ~= nil then analyticsStrings[OdpAnalyticsConstants.PARENT_SUPERVISION_STATE_KEY] else nil
	local analyticsString4 =
		if analyticsStrings ~= nil then analyticsStrings[OdpAnalyticsConstants.INTRO_COPY_VARIANT_KEY] else nil
	local function agreementState(p: string?) -- 5 equivalent calls inferred from this helper
		return buildState(
			analyticsSessionId,
			analyticsString,
			p or analyticsString4 or OdpAnalyticsConstants.DEFAULT_INTRO_COPY_VARIANT
		)
	end

	local analyticsString5 =
		if analyticsStrings ~= nil then analyticsStrings[OdpAnalyticsConstants.PIN_PURPOSE_KEY] else nil
	local analyticsString6
	if analyticsStrings ~= nil then
		analyticsString6 = analyticsStrings[OdpAnalyticsConstants.REVERIFY_REASON_KEY]
	end
	local reverifyVariant =
		if analyticsString6 ~= nil then OdpAnalyticsConstants.ReverifyVariants[analyticsString6] else nil

	local function pinEntryState(p: string?) -- 5 equivalent calls inferred from this helper
		local v
		if analyticsString5 == nil or analyticsString5 == "" then
			v = p
		elseif p == nil then
			v = analyticsString5
		else
			v = `{analyticsString5} {p}`
		end
		return buildState(analyticsSessionId, analyticsString, v)
	end

	return {
		handoffShown = function()
			authPageload(OdpAnalyticsConstants.Contexts.Handoff, buildState(analyticsSessionId, analyticsString))
		end,
		handoffContinue = function()
			authButtonClick(
				OdpAnalyticsConstants.Contexts.Handoff,
				OdpAnalyticsConstants.Buttons.ContinueAsParent,
				buildState(analyticsSessionId, analyticsString)
			)
		end,
		handoffBack = function()
			authButtonClick(
				OdpAnalyticsConstants.Contexts.Handoff,
				OdpAnalyticsConstants.Buttons.Back,
				buildState(analyticsSessionId, analyticsString)
			)
		end,
		agreementShown = function(p: string?)
			authPageload(
				OdpAnalyticsConstants.Contexts.Intro,
				agreementState(p), -- inferred equivalent call
				nil,
				nil,
				nil,
				OdpAnalyticsConstants.AssociatedText.AgreementScreen
			)
		end,
		agreementContinue = function(p: string?)
			authButtonClick(
				OdpAnalyticsConstants.Contexts.Intro,
				OdpAnalyticsConstants.Buttons.Continue,
				agreementState(p), -- inferred equivalent call
				nil,
				nil,
				nil,
				nil,
				OdpAnalyticsConstants.AssociatedText.AgreementContinue
			)
		end,
		agreementBack = function(p: string?)
			authButtonClick(
				OdpAnalyticsConstants.Contexts.Intro,
				OdpAnalyticsConstants.Buttons.Back,
				agreementState(p), -- inferred equivalent call
				nil,
				nil,
				nil,
				nil,
				OdpAnalyticsConstants.AssociatedText.AgreementBack
			)
		end,
		agreementTerms = function(p: string?)
			authButtonClick(
				OdpAnalyticsConstants.Contexts.Intro,
				OdpAnalyticsConstants.Buttons.Terms,
				agreementState(p), -- inferred equivalent call
				nil,
				nil,
				nil,
				nil,
				OdpAnalyticsConstants.AssociatedText.AgreementTerms
			)
		end,
		agreementPrivacy = function(p: string?)
			authButtonClick(
				OdpAnalyticsConstants.Contexts.Intro,
				OdpAnalyticsConstants.Buttons.Privacy,
				agreementState(p), -- inferred equivalent call
				nil,
				nil,
				nil,
				nil,
				OdpAnalyticsConstants.AssociatedText.AgreementPrivacy
			)
		end,
		verificationMethodSelectorShown = function(p: string?)
			authPageload(
				OdpAnalyticsConstants.Contexts.VerifyMethod,
				buildState(analyticsSessionId, analyticsString), -- inferred equivalent call
				nil,
				nil,
				p,
				OdpAnalyticsConstants.AssociatedText.VerificationMethodSelector
			)
		end,
		verificationMethodSelected = function(p: string)
			authFormInteraction(
				OdpAnalyticsConstants.Contexts.VerifyMethod,
				OdpAnalyticsConstants.Fields.VerifyMethod,
				buildState(analyticsSessionId, analyticsString, p), -- inferred equivalent call
				nil,
				nil,
				OdpAnalyticsConstants.AssociatedText.VerificationMethodOptions
			)
		end,
		verificationMethodContinue = function(p: string)
			authButtonClick(
				OdpAnalyticsConstants.Contexts.VerifyMethod,
				OdpAnalyticsConstants.Buttons.Continue,
				buildState(analyticsSessionId, analyticsString, p), -- inferred equivalent call
				nil,
				nil,
				nil,
				nil,
				OdpAnalyticsConstants.AssociatedText.VerificationMethodContinue
			)
		end,
		verificationMethodBack = function()
			authButtonClick(
				OdpAnalyticsConstants.Contexts.VerifyMethod,
				OdpAnalyticsConstants.Buttons.Back,
				buildState(analyticsSessionId, analyticsString), -- inferred equivalent call
				nil,
				nil,
				nil,
				nil,
				OdpAnalyticsConstants.AssociatedText.VerificationMethodBack
			)
		end,
		verificationFailed = function(p: string, err: string?)
			authModalShown(
				OdpAnalyticsConstants.Contexts.VerifyMethod,
				buildState(analyticsSessionId, analyticsString, p), -- inferred equivalent call
				OdpAnalyticsConstants.Fields.VerificationFailed,
				nil,
				OdpAnalyticsConstants.AssociatedText.VerificationFailed,
				err
			)
		end,
		prologueShown = function(p: string, p2: string?, p3)
			if p ~= OdpAnalyticsConstants.Contexts.GameJoin then
				return
			end
			local parentalState = buildParentalState(p, p2, analyticsString, p3, analyticsString2, nil)
			if parentalState ~= nil then
				authModalShown(
					p,
					parentalState,
					OdpAnalyticsConstants.Fields.AskParent,
					nil,
					OdpAnalyticsConstants.AssociatedText.AskParent
				)
			end
		end,
		prologueButtonClick = function(p: string, p2: string?, p3, kind: string)
			local isSettings = p == OdpAnalyticsConstants.Contexts.Settings
			local v
			if kind == "ODP" then
				v = OdpAnalyticsConstants.Buttons.AskInPerson
			elseif kind == "Remote" then
				v = if isSettings
					then OdpAnalyticsConstants.Buttons.EmailParent
					else OdpAnalyticsConstants.Buttons.AskParent
			elseif kind == "Cancel" then
				v = if isSettings
					then OdpAnalyticsConstants.Buttons.Cancel
					else OdpAnalyticsConstants.Buttons.CancelAskParent
			end

			if v == nil then
				return
			end
			local v2
			if kind == "ODP" then
				v2 = OdpAnalyticsConstants.AssociatedText.AskInPerson
			elseif kind == "Remote" then
				v2 = OdpAnalyticsConstants.AssociatedText.EmailParent
			else
				v2 = OdpAnalyticsConstants.AssociatedText.Cancel
			end
			local parentalState = buildParentalState(
				p,
				p2,
				analyticsString,
				p3,
				if not isSettings and kind ~= "Cancel" then analyticsString2 else nil,
				if isSettings and kind == "ODP" then analyticsString3 else nil
			)
			if parentalState ~= nil then
				authButtonClick(p, v, parentalState, nil, nil, nil, nil, v2)
			end
		end,

		remoteRequestSent = function(p: string?, p2: string?, p3)
			if p == nil then
				return
			end
			local parentalState = buildParentalState(p, p2, analyticsString, p3, nil, nil)
			if parentalState ~= nil then
				authMsgShown(
					p,
					parentalState,
					OdpAnalyticsConstants.Fields.RequestSentToast,
					nil,
					OdpAnalyticsConstants.AssociatedText.RequestSent
				)
			end
		end,
		pinEntryShown = function()
			authPageload(
				OdpAnalyticsConstants.Contexts.PinEntry,
				pinEntryState(nil), -- inferred equivalent call
				nil,
				nil,
				nil,
				if analyticsString5 ~= nil and analyticsString5 ~= "" then OdpAnalyticsConstants.AssociatedText.PinEntryShown else nil
			)
		end,
		pinEntryDigitsChanged = function(p: number)
			authFormInteraction(
				OdpAnalyticsConstants.Contexts.PinEntry,
				OdpAnalyticsConstants.Fields.PinEntry,
				pinEntryState(tostring(p)), -- inferred equivalent call
				nil,
				nil,
				OdpAnalyticsConstants.AssociatedText.PinEntry
			)
		end,
		pinEntryRevealToggled = function(flag: boolean)
			authFormInteraction(
				OdpAnalyticsConstants.Contexts.PinEntry,
				OdpAnalyticsConstants.Fields.PinShowToggle,
				pinEntryState(if flag then OdpAnalyticsConstants.PinRevealStates.Shown else OdpAnalyticsConstants.PinRevealStates.Hidden), -- inferred equivalent call
				nil,
				nil,
				if flag then OdpAnalyticsConstants.AssociatedText.PinShowToggle else OdpAnalyticsConstants.AssociatedText.PinHideToggle
			)
		end,
		pinEntryForgotPin = function()
			authButtonClick(
				OdpAnalyticsConstants.Contexts.PinEntry,
				OdpAnalyticsConstants.Buttons.ForgotPin,
				pinEntryState(nil), -- inferred equivalent call
				nil,
				nil,
				nil,
				nil,
				OdpAnalyticsConstants.AssociatedText.ForgotPin
			)
		end,
		pinEntryIncorrect = function()
			authMsgShown(
				OdpAnalyticsConstants.Contexts.PinEntry,
				pinEntryState(nil), -- inferred equivalent call
				OdpAnalyticsConstants.Fields.PinIncorrect
			)
		end,
		reverifyShown = function()
			if reverifyVariant == nil then
				return
			end
			authModalShown(
				OdpAnalyticsConstants.Contexts.PinRecovery,
				buildState(analyticsSessionId, analyticsString), -- inferred equivalent call
				reverifyVariant.field,
				nil,
				reverifyVariant.associatedText
			)
		end,
		reverifyButtonClick = function(key: string)
			local button = if reverifyVariant ~= nil then reverifyVariant.buttons[key] else nil
			if button == nil then
				return
			end
			authButtonClick(
				OdpAnalyticsConstants.Contexts.PinRecovery,
				button.btn,
				buildState(analyticsSessionId, analyticsString), -- inferred equivalent call
				nil,
				nil,
				nil,
				nil,
				button.associatedText
			)
		end,
		reverifyClose = function()
			if reverifyVariant == nil then
				return
			end
			authButtonClick(
				OdpAnalyticsConstants.Contexts.PinRecovery,
				OdpAnalyticsConstants.Buttons.Close,
				buildState(analyticsSessionId, analyticsString), -- inferred equivalent call
				nil,
				nil,
				nil,
				nil,
				OdpAnalyticsConstants.AssociatedText.PinRecoveryClose
			)
		end,
	}
end

local function useOdpAnalytics(p)
	return React.useMemo(function()
		return createOdpAnalytics(p.analyticsStrings, p.analyticsSessionId)
	end, { p.analyticsStrings, p.analyticsSessionId })
end

return {
	childUserId = childUserId,
	joinTokens = joinTokens,
	createOdpAnalytics = createOdpAnalytics,
	useOdpAnalytics = useOdpAnalytics,
}