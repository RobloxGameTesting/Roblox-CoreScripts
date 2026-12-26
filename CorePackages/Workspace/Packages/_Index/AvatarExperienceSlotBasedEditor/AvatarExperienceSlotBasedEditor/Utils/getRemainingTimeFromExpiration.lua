local function convertSecondsToTimeFrames(unixTimestampDifference: number)
	if unixTimestampDifference >= 86400 then
		return { value = math.ceil(unixTimestampDifference / 86400), unit = "days" }
	elseif unixTimestampDifference >= 3600 then
		return { value = math.ceil(unixTimestampDifference / 3600), unit = "hours" }
	end
	return { value = math.ceil(unixTimestampDifference / 60), unit = "minutes" }
end

local function getRemainingTimeFromExpiration(p: string?, p2)
	if not p then
		return nil
	end

	local dateTime = DateTime.fromIsoDate(p)
	if not dateTime then
		return nil
	end

	local v = p2 or DateTime.now()
	local unixTimestampDifference = math.max(dateTime.UnixTimestamp - v.UnixTimestamp, 0)

	if unixTimestampDifference <= 0 then
		return nil
	end

	return convertSecondsToTimeFrames(unixTimestampDifference)
end

return getRemainingTimeFromExpiration