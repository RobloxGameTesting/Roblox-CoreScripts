local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")

local Players = game:GetService("Players")

local createTransferStore = require(CurrencyTransfers.Stores.createTransferStore)
local TransferDirection = require(CurrencyTransfers.Enums.TransferDirection)

local function buildRobuxTransferFlowPayload(data, event_name: string)
	local localPlayer = Players.LocalPlayer
	local userId = if localPlayer then localPlayer.UserId else 0

	local direction = data.getDirection(false)
	local sender_user_id = 0
	local recipient_user_id = 0
	if direction == TransferDirection.Send then
		sender_user_id = userId
		local recipient = data.getRecipient(false)
		recipient_user_id = if recipient then recipient.targetId else data.getRecipientUserId(false)
	elseif direction == TransferDirection.Receive then
		recipient_user_id = userId
		local sender = data.getSender(false)
		sender_user_id = if sender then sender.targetId else 0
	end

	local transferRequestId = data.getTransferRequestId(false)
	local selectedAmount = data.getSelectedAmount(false)
	local robuxTransfer = data.getRobuxTransfer(false)
	local transfer_amount = selectedAmount
	if transfer_amount == nil and robuxTransfer then
		transfer_amount = robuxTransfer.transferAmount
	end

	local universe_id
	local gameId = game.GameId
	if gameId > 0 then
		universe_id = gameId
	end

	local transferOrigination = data.getTransferOrigination(false)
	local transfer_direction = if direction then tostring(direction) else ""
	local transfer_origination = if transferOrigination then tostring(transferOrigination) else ""

	local robuxTransferFlowPayload = {
		transfer_request_id = transferRequestId or "",
		transfer_client_session_id = data.getTransferClientSessionId(false),
		event_name = event_name,
		sender_user_id = sender_user_id,
		recipient_user_id = recipient_user_id,
		transfer_amount = transfer_amount,
		transfer_prompt_state = tostring(data.getPromptState(false)),
		transfer_origination = transfer_origination,
		transfer_direction = transfer_direction,
		ingest_timestamp_milliseconds = DateTime.now().UnixTimestampMillis,
	}

	if direction == TransferDirection.Send and data.getBalanceReceivedFromApi(false) then
		robuxTransferFlowPayload.user_balance = data.getRobuxBalanceAmount(false)
	end

	if universe_id ~= nil then
		robuxTransferFlowPayload.universe_id = universe_id
	end

	return robuxTransferFlowPayload
end

return buildRobuxTransferFlowPayload