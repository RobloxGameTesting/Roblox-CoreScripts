local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")

local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)

local function findAnalyticsFieldInAncestors(key: string, p, p2)
	if not p then
		return nil
	end
	assert(p, "analyticsContext must exist")
	if p.analyticsData and p.analyticsData[key] ~= nil then
		return p.analyticsData[key]
	end
	if p.ancestorAnalyticsData and p.ancestorAnalyticsData[key] ~= nil then
		return p.ancestorAnalyticsData[key]
	end
	if p2 ~= nil then
		return p2
	end
	return nil
end

return findAnalyticsFieldInAncestors