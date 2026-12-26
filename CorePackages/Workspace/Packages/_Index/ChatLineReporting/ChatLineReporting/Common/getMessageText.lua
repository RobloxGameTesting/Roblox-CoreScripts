function getMessageText(flag: boolean?, value: string?, value2: string?): string
	if value == nil or value == "" then
		return value2 or ""
	elseif flag then
		return value or ""
	end

	return value2 or ""
end

return getMessageText