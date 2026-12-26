local WhatsNew = script:FindFirstAncestor("WhatsNew")
local Enums = require(WhatsNew.Enums)
local Types = require(WhatsNew.Types)

local DeriveResolvedFields = {}

local function clientGatesPass(p, p2) -- 1 equivalent call inferred from this helper
	if p == Enums.TourType.Onboarding then
		return p2.onboardingEligible
	end
	return true
end

local function isNonEmptyString(kind: string?): boolean -- 2 equivalent calls inferred from this helper
	return kind ~= nil and kind ~= ""
end

local function isoDateToUnix(time: string) -- 2 equivalent calls inferred from this helper
	local dateTime = DateTime.fromIsoDate(time)
	return dateTime and dateTime.UnixTimestamp or nil
end

function DeriveResolvedFields.isEntryInScopeSubtree(p, p2: string, byScopeId): boolean
	local scopeId = p.scopeId
	while scopeId ~= nil do
		if scopeId == p2 then
			return true
		end
		local entry = byScopeId[scopeId]
		if entry == nil then
			return false
		end
		scopeId = entry.parentScopeId
	end
	return false
end

function DeriveResolvedFields.isEntryExpired(data, p, p2): boolean
	local v = if data.publishedTime ~= nil then isoDateToUnix(data.publishedTime) else nil -- inferred equivalent call

	if v ~= nil and v > p2.currentTime then
		return true
	end

	if p == Enums.TourType.Onboarding then
		return false
	end

	if data.disabledTime ~= nil then
		local result = isoDateToUnix(data.disabledTime) -- inferred equivalent call
		if result ~= nil and result <= p2.currentTime then
			return true
		end
	end

	return false
end

function DeriveResolvedFields.deriveEntryDisplay(data, p, p2)
	local entryExpired = DeriveResolvedFields.isEntryExpired(data, p, p2)
	local entry = p2.storage[data.id]
	local seen = if entry then entry.seen else nil
	local clientGatesPass2 = clientGatesPass(p, p2) -- inferred equivalent call
	return {
		id = data.id,
		scopeId = data.scopeId,
		title = data.title,
		text = data.text,
		icon = data.icon,
		enabled = data.enabled,
		publishedTime = data.publishedTime,
		disabledTime = data.disabledTime,
		expired = entryExpired,
		seen = seen,
		optOutCount = if entry then entry.optOutCount else 0,
		adopted = if entry then entry.adopted else false,
		toShow = data.enabled and not entryExpired and seen == nil and clientGatesPass2,
	}
end

function DeriveResolvedFields.getLabels(options, p)
	if p == Enums.TourType.Onboarding then
		return {
			title = options.onboardingTitle or "",
			text = options.onboardingText or "",
		}
	end

	return {
		title = options.updatesTitle or "",
		text = options.updatesText or "",
	}
end

function DeriveResolvedFields.hasLabels(p)
	return isNonEmptyString(p.title) or isNonEmptyString(p.text) -- inferred equivalent call
end

function DeriveResolvedFields.countScopeSteps(p)
	local sum = 0
	for _, tourTip in p.tourTips do
		sum += tourTip.stepCount
	end
	return sum
end

return DeriveResolvedFields