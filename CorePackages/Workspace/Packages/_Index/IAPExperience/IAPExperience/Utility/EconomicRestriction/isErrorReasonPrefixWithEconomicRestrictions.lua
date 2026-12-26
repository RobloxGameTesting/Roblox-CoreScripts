local function isErrorReasonPrefixWithEconomicRestrictions(text: string): boolean
	return string.sub(text, 1, 20) == "EconomicRestrictions"
end

return isErrorReasonPrefixWithEconomicRestrictions