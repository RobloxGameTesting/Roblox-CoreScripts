local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local GraphQLServer = require(VirtualEvents.Parent.GraphQLServer)
local getVirtualEventDates = require(VirtualEvents.Common.getVirtualEventDates)

local function getSecondsLeftInEvent(seconds, value)
	local virtualEventDates = getVirtualEventDates(seconds)

	if value.UnixTimestamp < virtualEventDates.startDate.UnixTimestamp then
		return math.huge
	elseif value.UnixTimestamp > virtualEventDates.endDate.UnixTimestamp then
		return 0
	end
	local unixTimestampDifference = virtualEventDates.endDate.UnixTimestamp - virtualEventDates.startDate.UnixTimestamp
	local unixTimestampDifference2 = value.UnixTimestamp - virtualEventDates.startDate.UnixTimestamp

	return unixTimestampDifference - unixTimestampDifference2
end

return getSecondsLeftInEvent