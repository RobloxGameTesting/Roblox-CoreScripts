local function comparator(a, b): boolean
	if a.eventDate == "" or a.eventDate == nil or b.eventDate == "" or b.eventDate == nil then
		return true
	end

	local dateTime = DateTime.fromIsoDate(a.eventDate) or nil
	local dateTime2 = DateTime.fromIsoDate(b.eventDate) or nil

	if dateTime == nil or dateTime2 == nil then
		return true
	end
	return dateTime.UnixTimestampMillis > dateTime2.UnixTimestampMillis
end

return function(p)
	local success, result = pcall(function()
		local clone = table.clone(p)
		table.sort(clone, comparator)
		return clone
	end)

	if success then
		return result
	end
	return p
end