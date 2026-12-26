local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local PlaceVersionHistory = require(parent.DataHydration.PlaceVersionHistory)
local RobloxAppLocales = require(parent.RobloxAppLocales)

local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local VersionHistoryConstants = require(script.Parent.VersionHistoryConstants)

local PublishStatus = PlaceVersionHistory.PublishStatus
local SaveType = PlaceVersionHistory.SaveType

local function toNumber(version) -- 1 equivalent call inferred from this helper
	if type(version) == "number" then
		return version
	elseif type(version) == "string" then
		return tonumber(version)
	end

	return nil
end

local function getVersionNumber(value)
	local number = toNumber(value.version) -- inferred equivalent call
	assert(number ~= nil, `Place version must be numeric: {value.version}`)

	return number
end

local function formatVersionNumber(p: number, object)
	return object:Format(
		if p < 10 then LocalizationStrings.VERSION_HISTORY_VERSION_PADDED else LocalizationStrings.VERSION_HISTORY_VERSION_COMPACT,
		{ VERSION_NUMBER = p }
	)
end

local function formatDate(p: string, p2: string)
	local dateTime = DateTime.fromIsoDate(p)
	if dateTime == nil then
		return ""
	end
	return dateTime:FormatUniversalTime("MMM D", p2)
end

local function getCreatedDateParts(text: string?)
	assert(type(text) == "string" and text ~= "", "Place version createdTime must not be empty")

	local match, match2, match3 = string.match(text, "^(%d%d%d%d)%-(%d%d)%-(%d%d)")
	local v = if match2 then tonumber(match2) else nil
	local v2 = if match3 then tonumber(match3) else nil
	assert(
		match ~= nil and v ~= nil and v2 ~= nil,
		`Place version createdTime must be an ISO date: {text}`
	)

	return v, v2, match
end

local function getBadgeKind(data): string?
	if data.publishStatus == PublishStatus.Live then
		return "published"
	elseif data.publishStatus == PublishStatus.PreviouslyPublished then
		return "previouslyPublished"
	elseif data.parentAssetVersionId ~= nil then
		return "restored"
	elseif data.saveType == SaveType.AutoSave then
		return "autosaved"
	end
	return nil
end

local function shouldShowEntry(p: string?, flag: boolean): boolean
	return not flag or p ~= VersionHistoryConstants.AUTOSAVED_BADGE_TEXT
end

return {
	formatDate = formatDate,
	formatVersionNumber = formatVersionNumber,
	getBadgeKind = getBadgeKind,
	getCreatedDateParts = getCreatedDateParts,
	getVersionNumber = getVersionNumber,
	shouldShowEntry = shouldShowEntry,
}