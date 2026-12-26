local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local createTransferStore = require(CurrencyTransfers.Stores.createTransferStore)
local PromptState = require(CurrencyTransfers.Enums.PromptState)

local function handleTransferSuccess(p)
	local setPromptState = p.setPromptState
	setPromptState(PromptState.TransferSuccess)
end

return handleTransferSuccess