local PromptsServerDrivenUi = script:FindFirstAncestor("PromptsServerDrivenUi")
local parent = PromptsServerDrivenUi.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local SduiParseHelpers = SduiCoreSystem.SduiParseHelpers
local setMilestoneCount = require(PromptsServerDrivenUi.Actions.setMilestoneCount)

local function SduiSetMilestoneCountAction(p, _, value)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		value.dependencies.logger.reportError(
			SduiErrorType.InvalidActionParams,
			{ name = "SetMilestoneCount", message = "Missing actionParams" },
			value.appPage
		)
		return
	end

	local milestoneId = actionParams.milestoneId
	if typeof(milestoneId) ~= "string" or milestoneId == "" then
		value.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = "SetMilestoneCount",
			message = `Invalid or missing milestoneId: {milestoneId}`,
			propName = "milestoneId",
		}, value.appPage)
		return
	end

	local count = actionParams.count
	if typeof(count) ~= "number" or count < 0 or count > 2147483647 or count ~= math.floor(count) then
		value.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = "SetMilestoneCount",
			message = `Invalid or missing count: {count}`,
			propName = "count",
		}, value.appPage)
		return
	end

	setMilestoneCount(value.dependencies.networking, milestoneId, count):catch(function(err)
		value.dependencies.logger.reportError(SduiErrorType.ActionNetworkRequestFailed, {
			name = "SetMilestoneCount",
			message = "setMilestoneCount failed: " .. SduiParseHelpers.stringifyValue(err),
		}, value.appPage)
	end)
end

return SduiSetMilestoneCountAction