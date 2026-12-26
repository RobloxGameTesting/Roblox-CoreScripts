local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent
local default = require(parent.LoggingProtocol).default

local SubscriptionPurchaseFlowTelemetry = require(RobloxSubscriptionPurchaseApp.Events.SubscriptionPurchaseFlowTelemetry)

function sendSubscriptionPurchaseFlowEvent(player)
	default:logRobloxTelemetryEvent(SubscriptionPurchaseFlowTelemetry.SubscriptionPurchaseFlowEvent, {
		default.StandardizedFields.addOsInfo,
		Enum.TelemetryStandardizedField.AddSessionInfo,
	}, player)
end

return sendSubscriptionPurchaseFlowEvent