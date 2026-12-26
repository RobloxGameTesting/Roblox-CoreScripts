local function determineAppealsState(data)
	local dateTime = if data.beginDate and data.beginDate ~= "" then DateTime.fromIsoDate(data.beginDate) else nil
	local dateTime2 = if data.endDate and data.endDate ~= "" then DateTime.fromIsoDate(data.endDate) else nil

	if dateTime and dateTime2 then
		local v = dateTime2.UnixTimestamp - dateTime.UnixTimestamp > 1800 or data.acknowledgeable
		return {
			isAppealable = v or data.onAppeal ~= nil,
			shouldOpenAppealsPortal = v,
		}
	end

	return {
		isAppealable = data.onAppeal ~= nil or data.acknowledgeable,
		shouldOpenAppealsPortal = data.acknowledgeable,
	}
end

return determineAppealsState