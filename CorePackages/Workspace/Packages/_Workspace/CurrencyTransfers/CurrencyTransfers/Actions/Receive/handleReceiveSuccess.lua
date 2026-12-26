local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local createTransferStore = require(CurrencyTransfers.Stores.createTransferStore)
local PromptState = require(CurrencyTransfers.Enums.PromptState)

local function handleReceiveSuccess(p)
	local setPromptState = p.setPromptState
	setPromptState(PromptState.ReceiveSuccess)
end

return handleReceiveSuccess