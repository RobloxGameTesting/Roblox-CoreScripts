local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent
local SharedFlags = require(parent.SharedFlags)

local createTransferStore = require(CurrencyTransfers.Stores.createTransferStore)
local getTransferRequestByIdRequest = require(CurrencyTransfers.NetworkRequests.getTransferRequestByIdRequest)
local PromptState = require(CurrencyTransfers.Enums.PromptState)
local TransferRetryOrigin = require(CurrencyTransfers.Enums.TransferRetryOrigin)
local CurrencyTransferTelemetry = require(CurrencyTransfers.Events.CurrencyTransferTelemetry)
local RobuxTransferFlowEventName = require(CurrencyTransfers.Enums.RobuxTransferFlowEventName)
local logCurrencyTransferCounter = require(CurrencyTransfers.Utils.logCurrencyTransferCounter)
local logRobuxTransferFlowEvent = require(CurrencyTransfers.Utils.logRobuxTransferFlowEvent)

local function handleTransferBlock(
	data,
	ampRecourseActions,
	ampFeatureCheck: string?,
	transferRetryOrigin,
	flag: boolean?
)
	local setPromptState = data.setPromptState
	local setAmpRecourseActions = data.setAmpRecourseActions
	local setAmpFeatureCheck = data.setAmpFeatureCheck
	local setTransferRetryOrigin = data.setTransferRetryOrigin
	local setFreeTransfersExhausted = data.setFreeTransfersExhausted
	local setRecipient = data.setRecipient
	local getRecipient = data.getRecipient
	local getTransferRequestId = data.getTransferRequestId

	local function applyBlockState()
		logCurrencyTransferCounter(data, CurrencyTransferTelemetry.CurrencyTransferAmpRecourseRequiredCounter)
		if SharedFlags.FFlagEnableRobuxTransferFlowEventIngest then
			logRobuxTransferFlowEvent(data, RobuxTransferFlowEventName.amp_recourse_required)
		end
		if ampRecourseActions then
			setAmpRecourseActions(ampRecourseActions)
		end
		if ampFeatureCheck then
			setAmpFeatureCheck(ampFeatureCheck)
		end
		if transferRetryOrigin then
			setTransferRetryOrigin(transferRetryOrigin)
		end
		setFreeTransfersExhausted(flag == true)
		setPromptState(PromptState.TransferBlocked)
	end

	if getRecipient(false) then
		applyBlockState()
		return
	end

	local transferRequestId = getTransferRequestId(false)
	if not transferRequestId then
		applyBlockState()
		return
	end

	getTransferRequestByIdRequest({ transferRequestId = transferRequestId }, nil, data.getNetworkImpl())
		:andThen(function(p)
			if p and p.transfer and p.transfer.recipient then
				setRecipient(p.transfer.recipient)
			end
			applyBlockState()
		end)
		:catch(function()
			applyBlockState()
		end)
end

return handleTransferBlock