local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")

local SduiUsageRecorder = require(SduiCoreSystem.Analytics.SduiUsageRecorder)
local recordV1ComponentUsage = require(SduiCoreSystem.Analytics.recordV1ComponentUsage)

local function recordV1RegisteredTemplates(p: string, items)
	if not items then
		return
	end
	if not SduiUsageRecorder.isTypeSamplingEnabled() and not SduiUsageRecorder.isParamSamplingEnabled() then
		return
	end
	for _, item in items do
		pcall(recordV1ComponentUsage, p, item)
	end
end

return recordV1RegisteredTemplates