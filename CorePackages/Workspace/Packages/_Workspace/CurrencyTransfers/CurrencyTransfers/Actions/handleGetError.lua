local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local createTransferStore = require(CurrencyTransfers.Stores.createTransferStore)
local PromptState = require(CurrencyTransfers.Enums.PromptState)
local TransferDirection = require(CurrencyTransfers.Enums.TransferDirection)
local ErrorTransferModel = require(CurrencyTransfers.Models.ErrorTransferModel)

local function handleGetError(data, errorTransferModel)
	local setPromptState = data.setPromptState
	local setErrorTransferModel = data.setErrorTransferModel
	local getDirection = data.getDirection

	if errorTransferModel then
		setErrorTransferModel(errorTransferModel)
	else
		setErrorTransferModel(nil)
	end

	local direction = getDirection(false)
	if direction == TransferDirection.Receive then
		setPromptState(PromptState.ReceiveError)
	else
		setPromptState(PromptState.TransferError)
	end
end

return handleGetError