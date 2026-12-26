local Workspace = game:GetService("Workspace")

return function(p): boolean
	if p ~= nil and p.Created ~= nil then
		local dateTime = DateTime.fromIsoDate(p.Created)
		if dateTime then
			local unixTimestampMillis = dateTime.UnixTimestampMillis
			local v = Workspace:GetServerTimeNow() * 1000

			if v - unixTimestampMillis > 604_800_000 then
				return true
			end
		end
	end

	return false
end