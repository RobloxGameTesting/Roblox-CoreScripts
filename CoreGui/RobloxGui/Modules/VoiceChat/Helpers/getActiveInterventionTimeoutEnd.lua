local function getActiveInterventionTimeoutEnd(p, seconds: number)
	local timeoutDurationSeconds = p.timeoutDurationSeconds
	if timeoutDurationSeconds == nil or timeoutDurationSeconds < 0 then
		return false, nil
	end

	if timeoutDurationSeconds == 0 then
		return true, nil
	end

	local timeoutStartTime = p.timeoutStartTime
	local dateTime = if timeoutStartTime and timeoutStartTime ~= "" then DateTime.fromIsoDate(timeoutStartTime) else nil
	local sum = (if dateTime then dateTime.UnixTimestamp else seconds) + timeoutDurationSeconds
	if sum <= seconds then
		return false, nil
	end

	return true, sum
end

return getActiveInterventionTimeoutEnd