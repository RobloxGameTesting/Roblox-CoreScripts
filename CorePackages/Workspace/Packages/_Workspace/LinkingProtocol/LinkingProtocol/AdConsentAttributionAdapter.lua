local StartAttributionOrchestrator = require(script.Parent.StartAttributionOrchestrator)

local AdConsentAttributionAdapter = {}

function AdConsentAttributionAdapter.toAdConsent(kind: string?): boolean?
	if kind == "Enabled" then
		return true
	elseif kind == "Disabled" then
		return false
	end
	return nil
end

function AdConsentAttributionAdapter.resolveAndPublish(p, p2, callback, p3: string?)
	local adConsent = AdConsentAttributionAdapter.toAdConsent(callback())
	StartAttributionOrchestrator.resolveAndPublish(p, p2, adConsent, p3)
end

return AdConsentAttributionAdapter