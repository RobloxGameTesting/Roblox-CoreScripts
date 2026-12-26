local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local findAnalyticsField = SduiCoreSystem.findAnalyticsField
local SduiBuilder = SduiCoreSystem.SduiBuilder
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType

local UnifiedLogging = require(parent.UnifiedLogging)
local sendSduiFeedImpressions = UnifiedLogging.sendSduiFeedImpressions

local function sendSduiFeedItemImpressions(p, dict, items, p2: string)
	local list = {}
	local texts = {}
	local texts2 = {}

	for _, item in items do
		if item <= 0 then
			continue
		end

		local v = dict and dict[item]
		if v == nil then
			p.dependencies.logger.reportError(SduiErrorType.FailedToLogFeedImpressions, {
				name = "sendSduiFeedItemImpressions",
				message = `feed item index {item} detected with no matching componentConfig`,
			}, p.appPage)
		else
			local analyticsField = findAnalyticsField("componentType", v.analyticsData)
				or SduiBuilder.getComponentType(v, p)
				or "unknown"

			local analyticsField2 = findAnalyticsField("collectionId", v.analyticsData)
			local text = if analyticsField2 ~= nil then tostring(analyticsField2) else ""

			table.insert(list, item)
			table.insert(texts, text)
			table.insert(texts2, tostring(analyticsField))
		end
	end
	if #list > 0 then
		sendSduiFeedImpressions(list, texts, texts2, p2)
	end
end

return sendSduiFeedItemImpressions