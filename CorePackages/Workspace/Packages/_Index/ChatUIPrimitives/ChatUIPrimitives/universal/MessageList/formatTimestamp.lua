local function formatTimestamp(p: number, p2: number?, value: string?)
	local difference = math.abs(p - (p2 or DateTime.now().UnixTimestampMillis))

	local text = "LT"
	if difference >= 31_536_000_000 then
		text = "MMM D, YYYY, LT"
	elseif difference >= 432_000_000 then
		text = "MMM D, LT"
	elseif difference >= 86_400_000 then
		text = "dddd LT"
	end

	return DateTime.fromUnixTimestampMillis(p):FormatLocalTime(text, value or "en-us")
end

return formatTimestamp