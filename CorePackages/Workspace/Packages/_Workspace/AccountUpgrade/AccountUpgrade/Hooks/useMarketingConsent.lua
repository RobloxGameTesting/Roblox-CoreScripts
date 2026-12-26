local AccountUpgrade = script:FindFirstAncestor("AccountUpgrade")
local parent = AccountUpgrade.Parent

local React = require(parent.React)
local Promise = require(parent.Promise)
local LegallySensitiveContent = require(parent.LegallySensitiveContent)

local AccountUpgradeAnalytics = require(AccountUpgrade.Analytics.AccountUpgradeAnalytics)
local AccountUpgradeFlow = require(AccountUpgrade.AccountUpgradeFlow)
local AccountUpgradeSurface = require(AccountUpgrade.AccountUpgradeSurface)
local FlowSpec = require(AccountUpgrade.FlowSpec)
local MarketingConsentOptInMethod = require(AccountUpgrade.MarketingConsentOptInMethod)
local getMarketingConsentOptInMethod = require(AccountUpgrade.Eligibility.getMarketingConsentOptInMethod)
local sendMarketingConsent = require(AccountUpgrade.Utils.sendMarketingConsent)
local FIntAccountUpgradeMarketingConsentMinimumAge = require(AccountUpgrade.Flags.FIntAccountUpgradeMarketingConsentMinimumAge)

local ConsentName = LegallySensitiveContent.ConsentName

local function noop() end

local function useMarketingConsent(data)
	local flow = data.flow
	local surface = data.surface
	local birthday = data.birthday
	local showsMarketingConsent = data.spec.showsMarketingConsent == true

	local legallySensitiveContentAndActions, current = LegallySensitiveContent.useLegallySensitiveContentAndActions(
		ConsentName.allowMarketingEmailCheckboxAccountUpgrade,
		"email-marketing-checkbox-during-account-upgrade"
	)
	local _, current2 = LegallySensitiveContent.useLegallySensitiveContentAndActions(
		ConsentName.allowMarketingEmailAutoOptInAccountUpgrade,
		"email-marketing-auto-opt-in-during-account-upgrade"
	)

	local ref = React.useRef(current)
	ref.current = current
	local ref2 = React.useRef(current2)
	ref2.current = current2

	local state, setState = React.useState(nil)
	React.useEffect(function()
		if not showsMarketingConsent then
			return nil
		end
		local promise = Promise.try(getMarketingConsentOptInMethod):andThen(setState, function()
			setState(MarketingConsentOptInMethod.None)
		end)
		return function()
			promise:cancel()
		end
	end, { showsMarketingConsent })

	local isAutoOptIn = showsMarketingConsent and state == MarketingConsentOptInMethod.AutoOptIn
	local flag = birthday ~= nil and birthday:GetAgeInYears() < FIntAccountUpgradeMarketingConsentMinimumAge
	local flag2 = birthday ~= nil and not flag

	local consent = legallySensitiveContentAndActions.wordsOfConsent.consent

	local v = showsMarketingConsent
		and state == MarketingConsentOptInMethod.Checkbox
		and consent ~= nil
		and consent ~= ""
	local v2 = v and not flag

	local state2, setState2 = React.useState(false)
	if not v2 and state2 then
		setState2(false)
	end

	React.useEffect(function()
		if v then
			AccountUpgradeAnalytics.reportMarketingConsentShown(flow, surface, false)
		end
	end, { v, flow, surface })

	local onToggled = React.useCallback(function()
		if not v2 then
			return
		end
		local flag = not state2
		setState2(flag)
		AccountUpgradeAnalytics.reportMarketingConsentToggled(flow, surface, flag)
	end, { v2, state2, flow, surface })

	local submit = React.useCallback(
		function()
			Promise.try(function()
				if not flag2 then
					return
				end

				if isAutoOptIn then
					sendMarketingConsent(ref2.current.getBase64EncodedAuditHeader, flow, surface)
					AccountUpgradeAnalytics.reportMarketingConsentAutoOptIn(flow, surface)
				elseif v then
					if state2 then
						sendMarketingConsent(ref.current.getBase64EncodedAuditHeader, flow, surface)
					end
					AccountUpgradeAnalytics.reportMarketingConsentSubmitted(flow, surface, state2)
				end
			end):catch(noop)
		end,
		{
			flag2,
			isAutoOptIn,
			v,
			state2,
			flow,
			surface,
		}
	)

	return {
		text = if v then consent else nil,
		isChecked = v2 and state2,
		isDisabled = v and not v2,
		onToggled = onToggled,
		submit = submit,
	}
end

return useMarketingConsent