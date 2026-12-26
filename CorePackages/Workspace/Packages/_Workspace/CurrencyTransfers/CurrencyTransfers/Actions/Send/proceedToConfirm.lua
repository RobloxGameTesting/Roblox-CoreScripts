local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local createTransferStore = require(CurrencyTransfers.Stores.createTransferStore)
local PromptState = require(CurrencyTransfers.Enums.PromptState)
local InitiateTransferModel = require(CurrencyTransfers.Models.InitiateTransferModel)
local setTransferPromptState = require(CurrencyTransfers.Actions.Send.setTransferPromptState)

local function proceedToConfirm(p, selectedAmount: number)
	local setSelectedAmount = p.setSelectedAmount
	setSelectedAmount(selectedAmount)
	setTransferPromptState(p, PromptState.TransferConfirm)
end

return proceedToConfirm