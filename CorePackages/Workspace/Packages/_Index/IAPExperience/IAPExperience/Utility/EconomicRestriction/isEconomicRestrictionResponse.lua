return function(data): boolean
	return data ~= nil
		and type(data) == "table"
		and (
			data.failureReason ~= nil and data.expirationTimeInMinutes ~= nil
			or data.FailureReason ~= nil and data.ExpirationTimeInMinutes ~= nil
		)
end