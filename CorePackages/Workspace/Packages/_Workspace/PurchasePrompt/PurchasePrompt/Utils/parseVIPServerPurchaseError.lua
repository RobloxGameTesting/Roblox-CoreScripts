local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)

local byCode = {
	[30] = PurchaseError.VIPServerTooManyFreeServersOnGame,
	[31] = PurchaseError.VIPServerTooManyTotalActiveFreeServers,
}

local function parseVIPServerPurchaseError(player)
	local errors = if type(player) == "table" then player.errors else nil
	local code = errors and errors[1] and errors[1].code
	return code and byCode[code] or player
end

return parseVIPServerPurchaseError