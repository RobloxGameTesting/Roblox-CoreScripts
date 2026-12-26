local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent
local LoggingProtocol = require(parent.LoggingProtocol)
local createTransferStore = require(CurrencyTransfers.Stores.createTransferStore)

local function logCurrencyTransferCounter(p, p2, items)
	local direction = p.getDirection(false)
	local transferOrigination = p.getTransferOrigination(false)

	local dict = {
		direction = if direction then tostring(direction) else "unknown",
		transferOrigination = if transferOrigination then tostring(transferOrigination) else "unknown",
	}
	if items then
		for k, item in items do
			dict[k] = item
		end
	end

	LoggingProtocol.default:logRobloxTelemetryCounter(p2, 1, dict)
end

return logCurrencyTransferCounter