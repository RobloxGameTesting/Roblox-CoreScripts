local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local default = require(parent.LoggingProtocol).default

local UnifiedPurchaseTelemetry = require(PurchasePrompt.Events.UnifiedPurchaseTelemetry)

function sendUnifiedPurchaseEventLog(player)
	default:logRobloxTelemetryEvent(UnifiedPurchaseTelemetry.UnifiedProductPurchaseFlowEvent, {
		Enum.TelemetryStandardizedField.AddOsInfo,
		Enum.TelemetryStandardizedField.AddSessionInfo,
	}, player)
end

return sendUnifiedPurchaseEventLog