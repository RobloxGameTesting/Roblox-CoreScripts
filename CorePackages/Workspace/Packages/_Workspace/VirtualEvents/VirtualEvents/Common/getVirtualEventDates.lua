local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local GraphQLServer = require(VirtualEvents.Parent.GraphQLServer)

local function getVirtualEventDates(p)
	local dateTime
	if p.eventTime and p.eventTime.startUtc then
		dateTime = DateTime.fromIsoDate(p.eventTime.startUtc)
	end

	local dateTime2
	if p.eventTime and p.eventTime.endUtc then
		dateTime2 = DateTime.fromIsoDate(p.eventTime.endUtc)
	end

	return {
		startDate = dateTime or DateTime.now(),
		endDate = dateTime2 or DateTime.now(),
	}
end

return getVirtualEventDates