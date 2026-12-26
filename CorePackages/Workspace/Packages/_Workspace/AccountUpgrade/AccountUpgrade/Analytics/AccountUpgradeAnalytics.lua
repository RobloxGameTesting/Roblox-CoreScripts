local AccountUpgrade = script:FindFirstAncestor("AccountUpgrade")
local parent = AccountUpgrade.Parent

local AuthAnalytics = require(parent.AuthAnalytics)
local AuthCommon = require(parent.AuthCommon)
local LoggingProtocol = require(parent.LoggingProtocol)

local AccountUpgradeFlow = require(AccountUpgrade.AccountUpgradeFlow)
local AccountUpgradeSurface = require(AccountUpgrade.AccountUpgradeSurface)
local FFlagAccountUpgradeOAuthTelemetry = require(AccountUpgrade.Flags.FFlagAccountUpgradeOAuthTelemetry)

local UserGender = AuthCommon.Enums.UserGender
local EventStreamConstants = AuthAnalytics.EventStreamConstants
local TelemetryConfigs = AuthAnalytics.TelemetryConfigs
local authButtonClick = AuthAnalytics.Events.authButtonClick
local authFormInteraction = AuthAnalytics.Events.authFormInteraction
local authModalShown = AuthAnalytics.Events.authModalShown
local authPageload = AuthAnalytics.Events.authPageload
local default = LoggingProtocol.default

local ActionType = EventStreamConstants.ActionType
local Context = EventStreamConstants.Context
local Button = EventStreamConstants.Button
local Field = EventStreamConstants.Field
local State = EventStreamConstants.State

local dict = {
	[AccountUpgradeSurface.Dialog] = EventStreamConstants.Origin.AccountUpgradeOAuthDialog,
	[AccountUpgradeSurface.FullPage] = EventStreamConstants.Origin.AccountUpgradeOAuthFullPage,
}

local function getEventOrigin(p, key) -- 18 equivalent calls inferred from this helper
	if p == AccountUpgradeFlow.OAuth then
		return dict[key]
	end
	return p
end

local function logCounter(config, flow, surface, errorCode: string?) -- 9 equivalent calls inferred from this helper
	default:logRobloxTelemetryCounter(config, 1, {
		flow = flow,
		surface = surface,
		errorCode = errorCode,
	})
end

local AccountUpgradeAnalytics = {}

AccountUpgradeAnalytics.getEventOrigin = getEventOrigin

function AccountUpgradeAnalytics.reportOpened(flow, surface)
	if flow ~= AccountUpgradeFlow.OAuth then
		return
	end

	local flow2 = if FFlagAccountUpgradeOAuthTelemetry then flow else nil
	authPageload(Context.AccountUpgrade, flow2, nil, getEventOrigin(flow, surface)) -- inferred equivalent call
	logCounter(TelemetryConfigs.AccountUpgradePageMountConfig, flow, surface) -- inferred equivalent call
end

function AccountUpgradeAnalytics.reportCloseButtonClicked(flow, surface)
	if flow ~= AccountUpgradeFlow.OAuth then
		return
	end
	local eventOrigin = getEventOrigin(flow, surface) -- inferred equivalent call
	local flow2 = if FFlagAccountUpgradeOAuthTelemetry then flow else nil
	authButtonClick(Context.AccountUpgrade, Button.DismissCornerX, flow2, nil, nil, eventOrigin)
	authModalShown(Context.AccountUpgradeCloseWarning, flow2, nil, eventOrigin)
	logCounter(TelemetryConfigs.AccountUpgradeCloseButtonClickedConfig, flow, surface) -- inferred equivalent call
end

function AccountUpgradeAnalytics.reportCloseWarningBack(flow, surface)
	if flow ~= AccountUpgradeFlow.OAuth then
		return
	end
	local eventOrigin = getEventOrigin(flow, surface) -- inferred equivalent call
	local flow2 = if FFlagAccountUpgradeOAuthTelemetry then flow else nil
	authButtonClick(Context.AccountUpgradeCloseWarning, Button.Back, flow2, nil, nil, eventOrigin)
	logCounter(TelemetryConfigs.AccountUpgradeCloseWarningBackButtonClickedConfig, flow, surface) -- inferred equivalent call
end

function AccountUpgradeAnalytics.reportCloseWarningClose(flow, surface)
	if flow ~= AccountUpgradeFlow.OAuth then
		return
	end
	local eventOrigin = getEventOrigin(flow, surface) -- inferred equivalent call
	local flow2 = if FFlagAccountUpgradeOAuthTelemetry then flow else nil
	authButtonClick(Context.AccountUpgradeCloseWarning, Button.Close, flow2, nil, nil, eventOrigin)
	logCounter(TelemetryConfigs.AccountUpgradeCloseWarningCloseButtonClickedConfig, flow, surface) -- inferred equivalent call
end

function AccountUpgradeAnalytics.reportBirthdayActivated(p, p2)
	if p ~= AccountUpgradeFlow.OAuth then
		return
	end
	local eventOrigin = getEventOrigin(p, p2) -- inferred equivalent call
	authFormInteraction(Context.AccountUpgrade, Field.Birthday, ActionType.Focus, eventOrigin)
	authFormInteraction(Context.AccountUpgrade, Field.BirthdayPicker, State.BirthdayPickerOpened, eventOrigin)
end

function AccountUpgradeAnalytics.reportBirthdayConfirmed(p, p2)
	if p ~= AccountUpgradeFlow.OAuth then
		return
	end
	authButtonClick(Context.AccountUpgrade, Button.ConfirmBirthday, p, nil, nil, getEventOrigin(p, p2)) -- inferred equivalent call
end

function AccountUpgradeAnalytics.reportBirthdayPickerClosed(p, p2)
	if p ~= AccountUpgradeFlow.OAuth then
		return
	end
	authFormInteraction(
		Context.AccountUpgrade,
		Field.BirthdayPicker,
		State.BirthdayPickerClosedWithoutConfirm,
		getEventOrigin(p, p2) -- inferred equivalent call
	)
end

function AccountUpgradeAnalytics.reportBirthdayPickerAllPicked(p, p2)
	if p ~= AccountUpgradeFlow.OAuth then
		return
	end
	authFormInteraction(
		Context.AccountUpgrade,
		Field.BirthdayPicker,
		State.BirthdayPickerAllPicked,
		getEventOrigin(p, p2) -- inferred equivalent call
	)
end

function AccountUpgradeAnalytics.reportUsernameFocused(p, p2)
	if p ~= AccountUpgradeFlow.OAuth then
		return
	end
	authFormInteraction(Context.AccountUpgrade, Field.Username, ActionType.Focus, getEventOrigin(p, p2)) -- inferred equivalent call
end

function AccountUpgradeAnalytics.reportUsernameSuggestionSelected(p, p2, p3: string)
	if p ~= AccountUpgradeFlow.OAuth then
		return
	end
	authButtonClick(
		Context.AccountUpgrade,
		Button.UsernameSuggestion,
		p3,
		nil,
		nil,
		getEventOrigin(p, p2) -- inferred equivalent call
	)
end

function AccountUpgradeAnalytics.reportGenderActivated(p, p2, p3: string)
	if p ~= AccountUpgradeFlow.OAuth then
		return
	end
	local v = if p3 == UserGender.Male then Button.GenderMale else Button.GenderFemale
	authButtonClick(Context.AccountUpgrade, v, p, nil, nil, getEventOrigin(p, p2)) -- inferred equivalent call
end

function AccountUpgradeAnalytics.reportLegalLinkActivated(p, p2, kind: string)
	if p ~= AccountUpgradeFlow.OAuth then
		return
	end
	local v = if kind == "terms" then Field.TermsOfService else Field.PrivacyPolicy
	authFormInteraction(Context.AccountUpgrade, v, p, getEventOrigin(p, p2)) -- inferred equivalent call
end

function AccountUpgradeAnalytics.reportSucceeded(flow, surface)
	if flow ~= AccountUpgradeFlow.OAuth then
		return
	end
	authPageload(Context.AccountUpgrade, State.UpgradeSuccess, nil, getEventOrigin(flow, surface)) -- inferred equivalent call
	logCounter(TelemetryConfigs.AccountUpgradeSuccessConfig, flow, surface) -- inferred equivalent call
end

function AccountUpgradeAnalytics.reportFirstFailure(flow, surface, p: number?)
	if flow ~= AccountUpgradeFlow.OAuth then
		return
	end
	authPageload(Context.AccountUpgrade, State.UpgradeFailure, nil, getEventOrigin(flow, surface)) -- inferred equivalent call

	logCounter( -- inferred equivalent call
		TelemetryConfigs.AccountUpgradeFailureConfig,
		flow,
		surface,
		if p ~= nil then tostring(p) else State.Unknown
	)
end

function AccountUpgradeAnalytics.reportMarketingConsentShown(p, p2, flag: boolean)
	if p ~= AccountUpgradeFlow.OAuth then
		return
	end
	authFormInteraction(
		Context.AccountUpgrade,
		Field.MarketingEmailConsent,
		ActionType.Shown,
		getEventOrigin(p, p2), -- inferred equivalent call
		flag
	)
end

function AccountUpgradeAnalytics.reportMarketingConsentToggled(p, p2, flag: boolean)
	if p ~= AccountUpgradeFlow.OAuth then
		return
	end
	authFormInteraction(
		Context.AccountUpgrade,
		Field.MarketingEmailConsent,
		ActionType.Click,
		getEventOrigin(p, p2), -- inferred equivalent call
		flag
	)
end

function AccountUpgradeAnalytics.reportMarketingConsentSubmitted(p, p2, flag: boolean)
	if p ~= AccountUpgradeFlow.OAuth then
		return
	end
	authFormInteraction(
		Context.AccountUpgrade,
		Field.MarketingEmailConsent,
		ActionType.Submit,
		getEventOrigin(p, p2), -- inferred equivalent call
		flag
	)
end

function AccountUpgradeAnalytics.reportMarketingConsentAutoOptIn(p, p2)
	if p ~= AccountUpgradeFlow.OAuth then
		return
	end
	authFormInteraction(
		Context.AccountUpgrade,
		Field.MarketingEmailAutoOptIn,
		ActionType.Submit,
		getEventOrigin(p, p2) -- inferred equivalent call
	)
end

function AccountUpgradeAnalytics.reportMarketingConsentWriteSucceeded(flow, surface)
	if flow ~= AccountUpgradeFlow.OAuth then
		return
	end
	logCounter(TelemetryConfigs.AccountUpgradeMarketingConsentWriteSuccessConfig, flow, surface) -- inferred equivalent call
end

function AccountUpgradeAnalytics.reportMarketingConsentWriteFailed(flow, surface, value: number?)
	if flow ~= AccountUpgradeFlow.OAuth then
		return
	end

	logCounter( -- inferred equivalent call
		TelemetryConfigs.AccountUpgradeMarketingConsentWriteFailureConfig,
		flow,
		surface,
		if value ~= nil then tostring(value) else State.Unknown
	)
end

function AccountUpgradeAnalytics.reportAgreementIdsMissing(flow, surface)
	if flow ~= AccountUpgradeFlow.OAuth then
		return
	end
	logCounter(TelemetryConfigs.AccountUpgradeAgreementIdsMissingConfig, flow, surface) -- inferred equivalent call
end

return AccountUpgradeAnalytics