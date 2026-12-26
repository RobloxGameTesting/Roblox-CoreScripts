local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local FFlagSduiErrorPaths = require(parent.SharedFlags).FFlagSduiErrorPaths

local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiConfigTypes = require(SduiCoreSystem.SduiConfigTypes)
local SduiErrors = require(SduiCoreSystem.SduiErrors)
local SduiLogger = require(SduiCoreSystem.SduiLogger)
local getSduiTelemetryHandlerNameRegistry = require(SduiCoreSystem.getSduiTelemetryHandlerNameRegistry)
local reportUnifiedLoggingAction = require(SduiCoreSystem.Analytics.reportUnifiedLoggingAction)

local function logActionTelemetry(kind: string?, p, p2, p3, p4)
	if kind and kind ~= "" then
		local telemetryHandler = getSduiTelemetryHandlerNameRegistry().getTelemetryHandler(kind)
		if telemetryHandler then
			telemetryHandler(p2, p3, p4)
		else
			local logger = FFlagSduiErrorPaths and p4.dependencies and p4.dependencies.logger or SduiLogger

			logger.reportError(SduiErrors.SduiErrorType.InvalidActionParams, {
				message = `Unknown telemetry handler name: {kind}`,
				name = p2.actionType,
			}, p4.appPage)
		end
	elseif p.telemetryHandler then
		p.telemetryHandler(p2, p3, p4)
	end

	if not p.skipUnifiedLogging and not p2.skipUnifiedLogging then
		if p3 == nil then
			local logger = FFlagSduiErrorPaths and p4.dependencies and p4.dependencies.logger or SduiLogger

			logger.reportError(SduiErrors.SduiErrorType.NilAnalyticsContext, {
				message = `Could not reportUnifiedLoggingAction. Missing analyticsContext {p2.actionType}`,
				name = p2.actionType,
			}, p4.appPage)
		else
			reportUnifiedLoggingAction(p4, p2, p3)
		end
	end
end

return logActionTelemetry