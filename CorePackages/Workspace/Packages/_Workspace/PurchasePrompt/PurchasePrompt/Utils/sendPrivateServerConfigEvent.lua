local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local default = require(parent.LoggingProtocol).default

local VIPServerPostPurchaseTelemetry = require(PurchasePrompt.Events.VIPServerPostPurchaseTelemetry)
local types = require(PurchasePrompt.types)

local function sendPrivateServerConfigEvent(player)
	default:logRobloxTelemetryEvent(VIPServerPostPurchaseTelemetry.PrivateServerConfigEvent, {
		default.StandardizedFields.addOsInfo,
		Enum.TelemetryStandardizedField.AddSessionInfo,
	}, player)
end

return sendPrivateServerConfigEvent