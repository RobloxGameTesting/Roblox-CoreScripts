local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

math.randomseed(tick())

return function(p, p2, p3, p4)
	if 100 * math.random() > p4 then
		return
	end
	RbxAnalyticsService:ReportToDiagByCountryCode(p, p2, p3)
end