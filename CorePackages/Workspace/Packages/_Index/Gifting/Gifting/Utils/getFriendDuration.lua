local function getFriendDuration(data, time: number)
	if not data then
		return nil
	end

	local result = os.time({
		year = data.year,
		month = data.month,
		day = data.day,
		hour = 0,
		min = 0,
		sec = 0,
	})
	local days = math.floor((time - result) / 86400)
	if days < 1 then
		return { value = 0, unit = "days" }
	end

	local result2 = os.date("!*t", time)
	local value = (result2.year - data.year) * 12 + (result2.month - data.month)
	if result2.day < data.day then
		value -= 1
	end

	if value >= 12 then
		return { value = math.floor(value / 12), unit = "years" }
	elseif value >= 1 then
		return { value = value, unit = "months" }
	end

	return { value = days, unit = "days" }
end

return getFriendDuration