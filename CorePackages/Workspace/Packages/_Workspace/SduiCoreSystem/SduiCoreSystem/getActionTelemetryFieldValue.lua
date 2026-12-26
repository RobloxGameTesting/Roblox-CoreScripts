local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")

local findAnalyticsFieldInAncestors = require(SduiCoreSystem.findAnalyticsFieldInAncestors)
local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiConfigTypes = require(SduiCoreSystem.SduiConfigTypes)

local function getActionTelemetryFieldValue(p, p2, key: string, p3)
	local analyticsFieldInAncestors = findAnalyticsFieldInAncestors(key, p2)
	if analyticsFieldInAncestors ~= nil then
		return analyticsFieldInAncestors
	end

	if p then
		local actionParams = p.actionParams
		if actionParams and actionParams[key] ~= nil then
			return actionParams[key]
		end
	end

	return p3
end

return getActionTelemetryFieldValue