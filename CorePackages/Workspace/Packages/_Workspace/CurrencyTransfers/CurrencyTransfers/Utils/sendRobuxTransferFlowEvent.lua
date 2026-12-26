local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent
local default = require(parent.LoggingProtocol).default

local RobuxTransferFlowTelemetry = require(CurrencyTransfers.Events.RobuxTransferFlowTelemetry)

function sendRobuxTransferFlowEvent(p)
	default:logRobloxTelemetryEvent(RobuxTransferFlowTelemetry.RobuxTransferFlowEvent, {
		default.StandardizedFields.addOsInfo,
		Enum.TelemetryStandardizedField.AddSessionInfo,
	}, p, "RobuxTransferFlow")
end

return sendRobuxTransferFlowEvent