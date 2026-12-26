local AppChat = script:FindFirstAncestor("AppChat")
local Telemetry = AppChat.Telemetry
local createReactTelemetryLayer = require(Telemetry.createReactTelemetryLayer)
local AppTelemetryLayer = require(Telemetry.Layers.AppTelemetryLayer)

local reactTelemetryLayer = createReactTelemetryLayer(AppTelemetryLayer.Context, {})
return reactTelemetryLayer