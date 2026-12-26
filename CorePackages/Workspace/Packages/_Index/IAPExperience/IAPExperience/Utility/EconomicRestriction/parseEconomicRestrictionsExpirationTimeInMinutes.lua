local function parseEconomicRestrictionsExpirationTimeInMinutes(data)
	if not data then
		return nil
	end

	return data.ExpirationTimeInMinutes or data.expirationTimeInMinutes or data.timeoutMinutes
end

return parseEconomicRestrictionsExpirationTimeInMinutes