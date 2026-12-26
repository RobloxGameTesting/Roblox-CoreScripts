local AppChat = script:FindFirstAncestor("AppChat")
local Telemetry = AppChat.Telemetry
local createReactTelemetryLayer = require(Telemetry.createReactTelemetryLayer)
local AppTelemetryLayer = require(Telemetry.Layers.AppTelemetryLayer)

return createReactTelemetryLayer(AppTelemetryLayer.Context, {})