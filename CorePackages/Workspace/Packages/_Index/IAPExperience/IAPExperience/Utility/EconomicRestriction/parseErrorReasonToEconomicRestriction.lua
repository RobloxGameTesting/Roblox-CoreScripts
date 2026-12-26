local function parseErrorReasonToEconomicRestriction(text: string)
	local parts = string.split(text, "/")

	local len = #parts
	return {
		timeoutMinutes = parts[len],
		violationType = parts[len - 1],
	}
end

return parseErrorReasonToEconomicRestriction