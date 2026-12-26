return function(p, data, userId: number?)
	local textSource = p.TextSource
	if not textSource then
		return false
	end

	if userId and textSource.UserId == userId then
		return false
	end

	local username = string.lower(textSource.Username or "")
	local displayName = string.lower(textSource.DisplayName or "")
	return username ~= "" and data.isUsernameMuted(username)
		or displayName ~= "" and data.isDisplayNameMuted(displayName)
		or data.isUserIdMuted(textSource.UserId)
end