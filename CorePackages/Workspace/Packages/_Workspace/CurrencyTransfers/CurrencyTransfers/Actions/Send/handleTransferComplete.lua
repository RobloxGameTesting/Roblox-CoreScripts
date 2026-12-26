local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local createTransferStore = require(CurrencyTransfers.Stores.createTransferStore)
local PromptState = require(CurrencyTransfers.Enums.PromptState)
local TransferOrigination = require(CurrencyTransfers.Enums.TransferOrigination)

local GetFFlagCurrencyTransferSignalRecipientOnComplete = require(CurrencyTransfers.Flags.GetFFlagCurrencyTransferSignalRecipientOnComplete)

local function handleTransferComplete(data)
	local transferOrigination = data.getTransferOrigination(false)
	local setPromptState = data.setPromptState
	local triggerOnClose = data.triggerOnClose

	if transferOrigination == TransferOrigination.InExperience then
		local localPlayer = Players.LocalPlayer
		if localPlayer then
			pcall(function()
				MarketplaceService:SignalRobuxTransferCompleted(localPlayer.UserId)
			end)
		end

		if GetFFlagCurrencyTransferSignalRecipientOnComplete() then
			local recipient = data.getRecipient(false)
			if recipient then
				pcall(function()
					MarketplaceService:SignalRobuxTransferCompleted(recipient.targetId)
				end)
			end
		end
	end

	setPromptState(PromptState.TransferComplete)
	triggerOnClose()
end

return handleTransferComplete