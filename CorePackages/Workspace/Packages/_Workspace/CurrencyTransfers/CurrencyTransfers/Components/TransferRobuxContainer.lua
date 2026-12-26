local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local PromptState = require(CurrencyTransfers.Enums.PromptState)
local TransferRobuxInputSheet = require(CurrencyTransfers.Components.Send.TransferRobuxInputSheet)
local TransferRobuxConfirmSheet = require(CurrencyTransfers.Components.Send.TransferRobuxConfirmSheet)
local TransferRobuxErrorSheet = require(CurrencyTransfers.Components.Send.TransferRobuxErrorSheet)
local InsufficientBalanceSheet = require(CurrencyTransfers.Components.Send.InsufficientBalanceSheet)
local TransferRobuxSuccessToast = require(CurrencyTransfers.Components.Send.TransferRobuxSuccessToast)
local TransferRobuxSuccessModal = require(CurrencyTransfers.Components.Send.TransferRobuxSuccessModal)
local TransferBlockSheet = require(CurrencyTransfers.Components.Send.TransferBlockSheet)
local ReceiveRobuxSuccessToast = require(CurrencyTransfers.Components.Receive.ReceiveRobuxSuccessToast)
local ReceiveBlockSheet = require(CurrencyTransfers.Components.Receive.ReceiveBlockSheet)
local ReceiveErrorSheet = require(CurrencyTransfers.Components.Receive.ReceiveErrorSheet)

local GetFFlagCurrencyTransferSuccessModal = require(CurrencyTransfers.Flags.GetFFlagCurrencyTransferSuccessModal)

local useTransferStore = require(CurrencyTransfers.Hooks.useTransferStore)

local function TransferRobuxContainer(_)
	local transferStore = useTransferStore()
	local signalState = SignalsReact.useSignalState(transferStore.getPromptState)

	if signalState == PromptState.TransferInput then
		return React.createElement(TransferRobuxInputSheet, {})
	elseif signalState == PromptState.TransferInsufficientBalance then
		return React.createElement(InsufficientBalanceSheet, {})
	elseif signalState == PromptState.TransferConfirm then
		return React.createElement(TransferRobuxConfirmSheet, {})
	elseif signalState == PromptState.TransferSuccess then
		if GetFFlagCurrencyTransferSuccessModal() then
			return React.createElement(TransferRobuxSuccessModal, {})
		end
		return React.createElement(TransferRobuxSuccessToast, {})
	elseif signalState == PromptState.TransferError then
		return React.createElement(TransferRobuxErrorSheet, {})
	elseif signalState == PromptState.TransferBlocked then
		return React.createElement(TransferBlockSheet)
	elseif signalState == PromptState.ReceiveSuccess then
		return React.createElement(ReceiveRobuxSuccessToast, {})
	elseif signalState == PromptState.ReceiveBlocked then
		return React.createElement(ReceiveBlockSheet)
	elseif signalState == PromptState.ReceiveError then
		return React.createElement(ReceiveErrorSheet, {})
	end

	return nil
end

return TransferRobuxContainer