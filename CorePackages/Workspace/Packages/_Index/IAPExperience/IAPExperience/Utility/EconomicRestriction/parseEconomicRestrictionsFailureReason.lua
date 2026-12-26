local function parseEconomicRestrictionsFailureReason(data)
	if not data then
		return nil
	end

	return data.FailureReason or data.failureReason or data.violationType
end

return parseEconomicRestrictionsFailureReason