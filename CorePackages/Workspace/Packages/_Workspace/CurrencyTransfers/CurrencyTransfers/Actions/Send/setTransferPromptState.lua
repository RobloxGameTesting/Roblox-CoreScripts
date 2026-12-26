local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local createTransferStore = require(CurrencyTransfers.Stores.createTransferStore)
local PromptState = require(CurrencyTransfers.Enums.PromptState)
local InitiateTransferModel = require(CurrencyTransfers.Models.InitiateTransferModel)

local byPromptState = {
	[PromptState.TransferRequested] = { PromptState.TransferStarted },
	[PromptState.TransferStarted] = { PromptState.TransferInput },
	[PromptState.TransferInput] = { PromptState.TransferConfirm, PromptState.TransferInsufficientBalance },
	[PromptState.TransferInsufficientBalance] = { PromptState.TransferInput, PromptState.TransferConfirm },

	[PromptState.TransferConfirm] = {
		PromptState.TransferInput,
		PromptState.TransferProcessing,
		PromptState.TransferConfirm,
		PromptState.TransferInsufficientBalance,
	},
	[PromptState.TransferProcessing] = { PromptState.TransferSuccess },
}

local function isValidPromptStateTransition(promptState, promptState2): boolean -- 1 equivalent call inferred from this helper
	local list = byPromptState[promptState]
	for _, item in ipairs(list) do
		if item == promptState2 then
			return true
		end
	end
	return false
end

local function setTransferPromptState(player, promptState)
	local setPromptState = player.setPromptState
	if not isValidPromptStateTransition(player.getPromptState(false), promptState) then -- inferred equivalent call
		setPromptState(PromptState.TransferError)
		return
	end

	setPromptState(promptState)
end

return setTransferPromptState