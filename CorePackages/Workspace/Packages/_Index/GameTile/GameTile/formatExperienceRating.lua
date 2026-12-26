local function formatExperienceRating(p: number, p2: number, value: string?, flag: boolean?): string
	if p + p2 == 0 then
		return value or "--"
	end
	local rounded = math.round(p / (p + p2) * 100)
	if flag then
		return `{rounded}%`
	end
	return tostring(rounded)
end

return formatExperienceRating