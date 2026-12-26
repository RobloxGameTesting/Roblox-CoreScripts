local function parseIsoDateUnixMillis(p: string?)
	if p == nil then
		return nil
	end
	local success, result = pcall(DateTime.fromIsoDate, p)
	return if success and result ~= nil then result.UnixTimestampMillis else nil
end

return parseIsoDateUnixMillis