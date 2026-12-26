local script = script
local PurchaseFlowUUIDTelemetry = require(script.PurchaseFlowUUIDTelemetry)
local FocusNavigationOptimizationTelemetry = require(script.FocusNavigationOptimizationTelemetry)

return {
	PurchaseFlowUUIDTelemetry = PurchaseFlowUUIDTelemetry,
	FocusNavigationOptimizationTelemetry = FocusNavigationOptimizationTelemetry,
}