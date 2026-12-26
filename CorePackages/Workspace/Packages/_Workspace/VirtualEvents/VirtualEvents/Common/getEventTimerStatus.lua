local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local GraphQLServer = require(VirtualEvents.Parent.GraphQLServer)
local VirtualEventsState = require(VirtualEvents.Parent.VirtualEventsState)
local getVirtualEventDates = require(VirtualEvents.Common.getVirtualEventDates)

local function getEventTimerStatus(p, value): string
	local virtualEventDates = getVirtualEventDates(p)

	local unixTimestampDifference = virtualEventDates.startDate.UnixTimestamp - value.UnixTimestamp
	local unixTimestampDifference2 = virtualEventDates.endDate.UnixTimestamp - value.UnixTimestamp

	if value.UnixTimestamp >= virtualEventDates.startDate.UnixTimestamp then
		if value.UnixTimestamp < virtualEventDates.endDate.UnixTimestamp then
			if unixTimestampDifference2 <= 14400 then
				return "ElapsedImminent"
			end
			return "Ongoing"
		end

		return "Elapsed"
	end

	if unixTimestampDifference > 0 and unixTimestampDifference <= 14400 then
		return "UpcomingImminent"
	end
	return "Upcoming"
end

return getEventTimerStatus