local function formatNumberWithShortUnits(value: number)
	local v = math.abs(value)

	local text
	if v >= 1_000_000_000 then
		text = ("%.0fB"):format(math.floor(value / 1_000_000_000))
	elseif v >= 1_000_000 then
		text = if v >= 100_000_000
			then ("%.0fM"):format(math.floor(value / 1_000_000))
			else ("%.1fM"):format(value / 1_000_000)
	elseif v >= 1000 then
		text = if v >= 100_000 then ("%.0fK"):format(math.floor(value / 1000)) else ("%.1fK"):format(value / 1000)
	else
		text = tostring(value)
	end

	local match, match2 = text:match("(%d+)%.0(%w+)")
	if match and match2 then
		text = match .. match2
	end

	return text
end

return formatNumberWithShortUnits