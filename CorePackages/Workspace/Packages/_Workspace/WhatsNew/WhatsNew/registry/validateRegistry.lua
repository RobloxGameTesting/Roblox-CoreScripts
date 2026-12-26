local WhatsNew = script:FindFirstAncestor("WhatsNew")
local Constants = require(WhatsNew.Constants)
local Enums = require(WhatsNew.Enums)
local Types = require(WhatsNew.Types)
local FFlagWhatsNewSkipTextLengthValidation = require(WhatsNew.Flags.FFlagWhatsNewSkipTextLengthValidation)
local ScopeActions = require(script.Parent.ScopeActions)

local function appendError(list, p: string, p2: string) -- 14 equivalent calls inferred from this helper
	table.insert(list, `{p}:{p2}`)
end

local function isNonEmptyString(kind: string?): boolean -- 7 equivalent calls inferred from this helper
	return kind ~= nil and kind ~= ""
end

local function isoDateToUnix(time: string) -- 3 equivalent calls inferred from this helper
	local dateTime = DateTime.fromIsoDate(time)
	return dateTime and dateTime.UnixTimestamp or nil
end

local function getRegistryEntries(p, tourType) -- 3 equivalent calls inferred from this helper
	if tourType == Enums.TourType.WhatsNew then
		return p.whatsNew
	end
	return p.onboarding
end

local function validateConstants(p, errors)
	local constants = p.constants
	local state = {
		maxTourTips = constants.maxTourTips,
		maxOptOutCount = constants.maxOptOutCount,
	}

	if not FFlagWhatsNewSkipTextLengthValidation then
		local textMaxLength = constants.textMaxLength
		if textMaxLength ~= nil then
			state.textMaxLength = textMaxLength
		end
	end

	for k, value in state do
		if typeof(value) ~= "number" or value <= 0 then
			appendError(errors, Constants.ErrorCodes.INVALID_CONSTANTS, `{k}`) -- inferred equivalent call
		end
	end
end

local function validateScopeKeys(p, errors)
	for id, scopeTour in p.scopeTours do
		if scopeTour.id ~= id then
			appendError(errors, Constants.ErrorCodes.SCOPE_KEY_MISMATCH, `{id}->{scopeTour.id}`) -- inferred equivalent call
		end
	end
end

local function validateEntrySchedule(registryEntry, tourType, errors)
	local text = `{registryEntry.id} ({tourType})`
	local result
	local result2

	if isNonEmptyString(registryEntry.publishedTime) then -- inferred equivalent call
		result = isoDateToUnix(registryEntry.publishedTime) -- inferred equivalent call
		if result == nil then
			appendError(errors, Constants.ErrorCodes.INVALID_PUBLISHED_TIME, text) -- inferred equivalent call
		end
	else
		appendError(errors, Constants.ErrorCodes.MISSING_PUBLISHED_TIME, text) -- inferred equivalent call
	end

	if tourType == Enums.TourType.WhatsNew then
		if isNonEmptyString(registryEntry.disabledTime) then -- inferred equivalent call
			result2 = isoDateToUnix(registryEntry.disabledTime) -- inferred equivalent call
			if result2 == nil then
				appendError(errors, Constants.ErrorCodes.INVALID_DISABLED_TIME, text) -- inferred equivalent call
			end
		else
			appendError(errors, Constants.ErrorCodes.MISSING_DISABLED_TIME, text) -- inferred equivalent call
		end
	elseif isNonEmptyString(registryEntry.disabledTime) then -- inferred equivalent call
		result2 = isoDateToUnix(registryEntry.disabledTime) -- inferred equivalent call
		if result2 == nil then
			appendError(errors, Constants.ErrorCodes.INVALID_DISABLED_TIME, text) -- inferred equivalent call
		end
	end

	if result ~= nil and result2 ~= nil and result >= result2 then
		appendError(errors, Constants.ErrorCodes.INVALID_SCHEDULE_WINDOW, text) -- inferred equivalent call
	end
end

local function validateEntryScopes(p, errors)
	local function validateEntries(registryEntries, tourType)
		for _, registryEntry in registryEntries do
			if p.scopeTours[registryEntry.scopeId] == nil then
				appendError(errors, Constants.ErrorCodes.UNKNOWN_SCOPE, `{registryEntry.id} ({tourType})`) -- inferred equivalent call
			end

			if not FFlagWhatsNewSkipTextLengthValidation then
				local textMaxLength = p.constants.textMaxLength
				if textMaxLength ~= nil and textMaxLength < #registryEntry.text then
					appendError(errors, Constants.ErrorCodes.TEXT_TOO_LONG, `{registryEntry.id} ({tourType})`) -- inferred equivalent call
				end
			end

			if not isNonEmptyString(registryEntry.title) and not isNonEmptyString(registryEntry.text) then -- inferred equivalent call
				appendError(errors, Constants.ErrorCodes.EMPTY_ENTRY_LABELS, `{registryEntry.id} ({tourType})`) -- inferred equivalent call
			end

			validateEntrySchedule(registryEntry, tourType, errors)
		end
	end

	for _, tourType in Enums.TourTypeList do
		validateEntries(getRegistryEntries(p, tourType), tourType) -- inferred equivalent call
	end
end

local function validateUniqueEntryIds(p, errors)
	for _, tourType in Enums.TourTypeList do
		local idSet = {}
		for _, registryEntry in getRegistryEntries(p, tourType) do -- inferred equivalent call
			if idSet[registryEntry.id] then
				appendError(errors, Constants.ErrorCodes.DUPLICATE_ENTRY_ID, `{registryEntry.id} ({tourType})`) -- inferred equivalent call
			else
				idSet[registryEntry.id] = true
			end
		end
	end
end

local function scopeHasEntries(scopeId: string, p): boolean
	for _, tourType in Enums.TourTypeList do
		for _, registryEntry in getRegistryEntries(p, tourType) do -- inferred equivalent call
			if registryEntry.scopeId == scopeId then
				return true
			end
		end
	end

	return false
end

local function validateNestedScopeActions(p, errors)
	for k, scopeTour in p.scopeTours do
		if
			scopeTour.parentScopeId ~= nil
			and scopeHasEntries(k, p)
			and (not isNonEmptyString(scopeTour.openActionKey) or not isNonEmptyString(scopeTour.closeActionKey)) -- inferred equivalent call
		then
			appendError(errors, Constants.ErrorCodes.NESTED_MISSING_ACTION, k) -- inferred equivalent call
		end
	end
end

local function validateKnownActionKeys(p, scopeActions, errors)
	if scopeActions == nil then
		return
	end

	for _, registryActionKey in ScopeActions.collectRegistryActionKeys(p) do
		if not scopeActions:has(registryActionKey) then
			appendError(errors, Constants.ErrorCodes.UNKNOWN_ACTION_KEY, registryActionKey) -- inferred equivalent call
		end
	end
end

local function validateRegistry(p, options)
	local errors = {}
	local warnings = {}
	local options2 = options or {}

	validateConstants(p, errors)
	validateScopeKeys(p, errors)
	validateEntryScopes(p, errors)
	validateUniqueEntryIds(p, errors)
	validateNestedScopeActions(p, errors)
	validateKnownActionKeys(p, options2.scopeActions, errors)

	return {
		errors = errors,
		warnings = warnings,
	}
end

return validateRegistry