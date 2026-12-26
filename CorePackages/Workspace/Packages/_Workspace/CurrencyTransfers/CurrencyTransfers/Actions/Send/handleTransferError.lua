local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local createTransferStore = require(CurrencyTransfers.Stores.createTransferStore)
local PromptState = require(CurrencyTransfers.Enums.PromptState)
local ErrorTransferModel = require(CurrencyTransfers.Models.ErrorTransferModel)

local function handleTransferError(p, errorTransferModel)
	local setPromptState = p.setPromptState
	local setErrorTransferModel = p.setErrorTransferModel

	if errorTransferModel then
		setErrorTransferModel(errorTransferModel)
	else
		setErrorTransferModel(nil)
	end

	setPromptState(PromptState.TransferError)
end

return handleTransferError