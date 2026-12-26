local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Promise = require(parent.Promise)

local createDataCache = require(DataHydration.createDataCache)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local ExperienceEventTypes = require(script.Parent.ExperienceEventTypes)
local ExperienceEventDerivedFields = require(script.Parent.ExperienceEventDerivedFields)
local ExperienceEventsUrlBuilder = require(script.Parent.ExperienceEventsUrlBuilder)
local createDataResolver = require(DataHydration.createDataResolver)
local DiscoveryUtils = require(parent.DiscoveryUtils)
local DiscoveryEventErrorLogger = DiscoveryUtils.DiscoveryEventErrorLogger
local logResponseError = DiscoveryUtils.logResponseError

local updateEventRsvp = require(script.Parent.updateEventRsvp)

local function createExperienceEventInfoStore()
	local dataCache = createDataCache()
	local dataResolver = createDataResolver({
		cache = dataCache,
		supportsMultiGet = false,
		fetchFn = function(_)
			return Promise.resolve({})
		end,
	})

	local function updateExperienceEventInfos(items)
		for k, item in items do
			items[k] = ExperienceEventDerivedFields.enrichWithTimestamps(item)
		end
		dataCache.updateItems(items)
	end

	local function patchRsvpStatus(eventId: string, flag: boolean)
		local cachedItem = dataResolver.getCachedItem(eventId)
		local data = cachedItem.data()

		local going
		if flag then
			going = ExperienceEventTypes.EventRsvpTypes.Going
		else
			going = ExperienceEventTypes.EventRsvpTypes.NotGoing
		end

		local result = updateEventRsvp(eventId, going)
			:andThen(function(p)
				if data then
					local rsvpCount = data.rsvpCount or 0
					local v = {
						id = data.id,
						title = data.title,
						subtitle = data.subtitle,
						eventStart = data.eventStart,
						eventEnd = data.eventEnd,
						userRsvp = flag,
						mediaAssetId = data.mediaAssetId,
						description = data.description,
						rsvpCount = rsvpCount + (flag and 1 or -1),
					}
					dataCache.updateItem(eventId, v)
				end
				return p and p.responseBody
			end)
			:catch(function(value)
				if data then
					dataCache.updateItem(eventId, data)
				end

				local statusCode = if type(value) == "table" and value.StatusCode then value.StatusCode else nil
				local statusMessage
				if type(value) == "table" and value.StatusMessage then
					statusMessage = value.StatusMessage
				elseif type(value) == "string" then
					statusMessage = value
				end

				logResponseError(ExperienceEventsUrlBuilder.RSVP_UPDATE_URL, { StatusCode = statusCode })

				DiscoveryEventErrorLogger.reportError("patchRsvpStatus", "Error updating event RSVP", {
					eventId = eventId,
					isRsvpGoing = flag,
					statusCode = statusCode,
					statusMessage = statusMessage,
				})
			end)

		return result
	end

	return {
		getExperienceEventInfo = dataResolver.getCachedItem,
		getExperienceEventInfos = dataResolver.getCachedItems,

		updateExperienceEventInfo = dataCache.updateItem,
		updateExperienceEventInfos = updateExperienceEventInfos,
		calculateDerivedField = ExperienceEventDerivedFields.calculateDerivedField,

		patchRsvpStatus = patchRsvpStatus,
		clear = dataResolver.clear,
		dispose = dataResolver.dispose,
	}
end

return createExperienceEventInfoStore