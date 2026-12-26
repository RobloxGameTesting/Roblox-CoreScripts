local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)

local function isScalar(actionParam): boolean -- 1 equivalent call inferred from this helper
	local typeName = typeof(actionParam)
	return typeName == "string" or typeName == "number" or typeName == "boolean"
end

local function mergeScalars(dict, actionParams, options) -- 3 equivalent calls inferred from this helper
	if actionParams == nil then
		return
	end
	for k, actionParam in actionParams do
		if (not options or not options[k]) and isScalar(actionParam) then -- inferred equivalent call
			dict[k] = actionParam
		end
	end
end

local options = { eventName = true, eventFields = true }

local function SduiAnalyticsEventAction(p, p2, p3)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		return
	end

	local eventName = actionParams.eventName
	if typeof(eventName) ~= "string" or eventName == "" then
		return
	end

	local v = {}

	mergeScalars(v, p2.ancestorAnalyticsData) -- inferred equivalent call
	mergeScalars(v, p2.analyticsData) -- inferred equivalent call
	mergeScalars(v, actionParams, options)

	local eventFields = actionParams.eventFields
	if typeof(eventFields) == "table" then
		mergeScalars(v, eventFields) -- inferred equivalent call
	end

	p3.dependencies.eventIngest:sendEventDeferred(p3.appPage, eventName, v)
end

return SduiAnalyticsEventAction