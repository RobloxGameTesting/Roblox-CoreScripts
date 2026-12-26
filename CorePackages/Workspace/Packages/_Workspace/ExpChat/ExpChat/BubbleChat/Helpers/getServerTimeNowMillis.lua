local function getServerTimeNowMillis(): number
	return workspace:GetServerTimeNow() * 1000
end

return getServerTimeNowMillis