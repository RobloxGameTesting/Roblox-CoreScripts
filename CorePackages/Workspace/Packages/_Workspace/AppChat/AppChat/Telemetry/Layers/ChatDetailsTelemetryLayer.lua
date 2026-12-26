local AppChat = script:FindFirstAncestor("AppChat")
local Telemetry = AppChat.Telemetry
local createReactTelemetryLayer = require(Telemetry.createReactTelemetryLayer)
local ChatConversationTelemetryLayer = require(Telemetry.Layers.ChatConversationTelemetryLayer)

local reactTelemetryLayer = createReactTelemetryLayer(ChatConversationTelemetryLayer.Context, {})
return reactTelemetryLayer