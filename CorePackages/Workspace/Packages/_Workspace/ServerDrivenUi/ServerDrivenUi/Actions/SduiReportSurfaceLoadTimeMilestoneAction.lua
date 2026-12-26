local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local SduiActionType = SduiCoreSystem.SduiActionType
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local getSduiClientPageScope = SduiSharedUtilities.getSduiClientPageScope
local SduiSurfaceLoadTimeTracker = SduiSharedUtilities.SduiSurfaceLoadTimeTracker

local milestone = require(parent.TimeToInteractiveTracker).TimeToInteractiveTracker.Milestone

local function SduiReportSurfaceLoadTimeMilestoneAction(p, _, data, _)
	local logger = data.dependencies and data.dependencies.logger
	local configKey = data.configKey
	local actionParams = p and p.actionParams
	if not actionParams or not configKey then
		if logger then
			logger.reportError(SduiErrorType.InvalidActionParams, {
				name = SduiActionType.ReportSurfaceLoadTimeMilestone,
				message = "Missing actionParams",
			}, data.appPage)
		end
		return
	end

	local sduiClientPageScope = getSduiClientPageScope(configKey)
	local result = sduiClientPageScope.get(SduiSurfaceLoadTimeTracker.SURFACE_LOAD_TIME_PAGE_SCOPE_KEY)
	if not result then
		if logger then
			logger.reportError(SduiErrorType.InvalidActionParams, {
				name = SduiActionType.ReportSurfaceLoadTimeMilestone,
				message = `No surface load timer in page scope for configKey={configKey}`,
			}, data.appPage)
		end
		return
	end

	local actionParamsMilestone = actionParams.milestone
	if typeof(actionParamsMilestone) ~= "string" then
		if logger then
			logger.reportError(SduiErrorType.InvalidActionParams, {
				name = SduiActionType.ReportSurfaceLoadTimeMilestone,
				message = `Missing or invalid milestone param, got {typeof(actionParamsMilestone)}`,
			}, data.appPage)
		end
		return
	end

	local metadata = if typeof(actionParams.metadata) == "table" then actionParams.metadata else nil

	if actionParamsMilestone == milestone.SurfaceReady then
		result.trackSurfaceReady(metadata)
	else
		result.trackOnce(actionParamsMilestone)
	end
end

return SduiReportSurfaceLoadTimeMilestoneAction