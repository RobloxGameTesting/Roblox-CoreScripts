local function calculateCountdownTime(seconds: number)
	seconds += 59

	local days = 0
	local hours = 0
	local minutes = 0
	if seconds >= 86400 then
		days = math.floor(seconds / 86400)
		seconds -= days * 86400
	end
	if seconds >= 3600 then
		hours = math.floor(seconds / 3600)
		seconds -= hours * 3600
	end
	if seconds > 0 then
		minutes = math.floor(seconds / 60)
	end

	return {
		days = days,
		hours = hours,
		minutes = minutes,
	}
end

return calculateCountdownTime