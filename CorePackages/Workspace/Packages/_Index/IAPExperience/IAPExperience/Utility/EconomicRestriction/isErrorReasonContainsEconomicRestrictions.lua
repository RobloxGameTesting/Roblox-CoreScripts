local function isErrorReasonContainsEconomicRestrictions(text: string): boolean
	return string.find(text, "EconomicRestrictions") ~= nil
end

return isErrorReasonContainsEconomicRestrictions