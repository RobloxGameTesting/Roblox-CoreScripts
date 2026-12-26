local parent = script.Parent
local LinkingProtocolTypes = require(parent.LinkingProtocolTypes)
local AttributionTelemetry = require(parent.AttributionTelemetry)
local getFFlagAdConsentSkipOptOutAuthPublish = require(parent.Flags.getFFlagAdConsentSkipOptOutAuthPublish)

local StartAttributionOrchestrator = {}

local set = {
	AT = true,
	BE = true,
	BG = true,
	CY = true,
	CZ = true,
	DE = true,
	DK = true,
	EE = true,
	ES = true,
	FI = true,
	FR = true,
	GR = true,
	HR = true,
	HU = true,
	IE = true,
	IT = true,
	LT = true,
	LU = true,
	LV = true,
	MT = true,
	NL = true,
	PL = true,
	PT = true,
	RO = true,
	SE = true,
	SI = true,
	SK = true,
	IS = true,
	LI = true,
	NO = true,
	GB = true,
	CH = true,
}

local function isSubjectToGdpr(text: string?): boolean -- 1 equivalent call inferred from this helper
	if text == nil then
		return true
	end
	if string.match(text, "^%a%a$") == nil then
		return true
	end
	return set[string.upper(text)] == true
end

local function toDmaConsent(consented: boolean, text: string?) -- 1 equivalent call inferred from this helper
	return {
		isSubjectToGdpr = isSubjectToGdpr(text), -- inferred equivalent call
		consented = consented,
	}
end

function StartAttributionOrchestrator.computeDecision(consented: boolean?, text: string?)
	if consented == nil then
		return { applySharingFilter = true, dmaConsent = nil }
	end

	return {
		applySharingFilter = not consented,
		dmaConsent = toDmaConsent(consented, text), -- inferred equivalent call
	}
end

local function shouldPublish(kind, flag: boolean?): boolean -- 1 equivalent call inferred from this helper
	if getFFlagAdConsentSkipOptOutAuthPublish() and kind == "Auth" and flag == false then
		return false
	end
	return true
end

local function isAwaitingConsent(flag: boolean?): boolean -- 1 equivalent call inferred from this helper
	return flag == nil
end

function StartAttributionOrchestrator.resolveAndPublish(object, p, consented: boolean?, p2: string?)
	if not shouldPublish(p, consented) then -- inferred equivalent call
		return
	elseif isAwaitingConsent(consented) then -- inferred equivalent call
		return
	end

	local decision = StartAttributionOrchestrator.computeDecision(consented, p2)
	object:adConsentResolved(decision)
	AttributionTelemetry.logDecisionPublished(p, decision.applySharingFilter)
end

return StartAttributionOrchestrator