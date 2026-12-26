local LocalizationService = game:GetService("LocalizationService")
local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)
local createCurrentTimeSignal = require(parent.SignalsUtils).createCurrentTimeSignal

local UrlBuilder = require(parent.UrlBuilder)
local urlBuilder = UrlBuilder.UrlBuilder

local ExperienceEventTypes = require(script.Parent.ExperienceEventTypes)

local defineFastInt = game:DefineFastInt("EventStatusCheckIntervalSec", 30)

local function parseIsoDateTime(p: string?) -- 3 equivalent calls inferred from this helper
	if not p then
		return nil
	end
	local success, result = pcall(DateTime.fromIsoDate, p)
	if not success or result == nil then
		return nil
	end
	return result
end

local function enrichWithTimestamps(state)
	local isoDateTime = parseIsoDateTime(state.eventStart) -- inferred equivalent call
	local isoDateTime2 = parseIsoDateTime(state.eventEnd) -- inferred equivalent call
	state.eventStartTimestamp = if isoDateTime then isoDateTime.UnixTimestamp else nil
	state.eventEndTimestamp = if isoDateTime2 then isoDateTime2.UnixTimestamp else nil
	return state
end

local function deriveFormattedStartDate(p, object)
	local isoDateTime = parseIsoDateTime(p.eventStart) -- inferred equivalent call
	if not isoDateTime then
		return nil
	end
	local robloxLocaleId = LocalizationService.RobloxLocaleId
	local now = DateTime.now()
	local localTime = isoDateTime:ToLocalTime()
	local localTime2 = now:ToLocalTime()
	local text = localTime.Year ~= localTime2.Year and "ll" or "ddd, MMM DD"

	local formattedLocalTime = isoDateTime:FormatLocalTime(text, robloxLocaleId)
	local formattedLocalTime2 = isoDateTime:FormatLocalTime("LT", robloxLocaleId)

	return object:Format("Feature.VirtualEvents.Label.DateAtTime")
		:gsub("{date}", formattedLocalTime)
		:gsub("{time}", formattedLocalTime2)
end

local EventStatus = ExperienceEventTypes.EventStatus

local function deriveFormattedRelativeTime(p, p2, object)
	local eventStartTimestamp = p.eventStartTimestamp
	local eventEndTimestamp = p.eventEndTimestamp
	if not eventStartTimestamp and not eventEndTimestamp then
		return nil
	end
	local result = createCurrentTimeSignal(defineFastInt)(p2)

	if eventStartTimestamp and eventStartTimestamp > result then
		local seconds = eventStartTimestamp - result

		if seconds >= 604800 then
			return deriveFormattedStartDate(p, object)
		end

		local days = math.floor(seconds / 86400)
		if days >= 2 then
			return object:Format("Feature.VirtualEvents.Label.InDays"):gsub("{number}", tostring(days))
		elseif days == 1 then
			return object:Format("Feature.VirtualEvents.Label.StartsInOneDay")
		end

		local hours = math.floor(seconds / 3600)
		if hours >= 2 then
			return object:Format("Feature.VirtualEvents.Label.StartsInHours"):gsub("{number}", tostring(hours))
		elseif hours == 1 then
			return object:Format("Feature.VirtualEvents.Label.StartsInOneHour")
		end

		local rounded = math.floor(seconds / 60)
		if rounded >= 2 then
			return object:Format("Feature.VirtualEvents.Label.StartsInMinutes")
				:gsub("{number}", tostring(rounded))
		elseif rounded == 1 then
			return object:Format("Feature.VirtualEvents.Label.StartsInOneMin")
		end

		return object:Format("Feature.VirtualEvents.Label.StartsNow")
	end

	if eventEndTimestamp and eventEndTimestamp <= result then
		return object:Format("Feature.VirtualEvents.Label.Ended")
	end

	return object:Format("Feature.VirtualEvents.Label.HappeningNow")
end

local function deriveEventStatus(p, p2)
	local eventStartTimestamp = p.eventStartTimestamp
	if not eventStartTimestamp then
		return EventStatus.Upcoming
	end
	local eventEndTimestamp = p.eventEndTimestamp
	local result = createCurrentTimeSignal(defineFastInt)(p2)
	if eventStartTimestamp > result then
		if eventStartTimestamp - result <= 14400 then
			return EventStatus.UpcomingImminent
		end
		return EventStatus.Upcoming
	end
	if eventEndTimestamp and eventEndTimestamp <= result then
		return EventStatus.Elapsed
	end
	if eventEndTimestamp and eventEndTimestamp - result <= 14400 then
		return EventStatus.ElapsedImminent
	end
	return EventStatus.Ongoing
end

local function deriveIsActive(a, b): boolean -- 1 equivalent call inferred from this helper
	local eventStatus = deriveEventStatus(a, b)
	return eventStatus == EventStatus.Ongoing or eventStatus == EventStatus.ElapsedImminent
end

local function deriveShareUrl(p)
	local id = p.id
	if not id then
		return nil
	end
	return urlBuilder.virtualevents.appsflyer({ eventId = tostring(id) })
end

local function calculateDerivedField(kind: string, p, p2, object)
	if not p then
		return nil
	end
	if kind == "formattedStartDate" then
		return deriveFormattedStartDate(p, object)
	elseif kind == "eventStatus" then
		return deriveEventStatus(p, p2)
	elseif kind == "isActive" then
		return deriveIsActive(p, p2) -- inferred equivalent call
	elseif kind == "formattedRelativeTime" then
		return deriveFormattedRelativeTime(p, p2, object)
	elseif kind == "shareUrl" then
		return deriveShareUrl(p)
	end
	return nil
end

return {
	enrichWithTimestamps = enrichWithTimestamps,
	calculateDerivedField = calculateDerivedField,
}