local Gifting = script:FindFirstAncestor("Gifting")
local parent = Gifting.Parent

local t = require(parent.t)

local AmpRecourseAction = require(Gifting.Enums.AmpRecourseAction)
local FailureReason = require(Gifting.Enums.FailureReason)
local GiftModelUtils = require(Gifting.Models.GiftModelUtils)
local Types = require(Gifting.Types)

local function formatInvalidItems(invalidItems)
	if not t.table(invalidItems) then
		return nil
	end

	local result = {}
	for _, invalidItem in invalidItems do
		local formattedItem = if t.table(invalidItem) then GiftModelUtils.formatItem(invalidItem.item) else nil
		if formattedItem ~= nil then
			table.insert(result, {
				item = formattedItem,
				reason = invalidItem.reason,
			})
		end
	end
	return result
end

local GiftErrorModel = {}

function GiftErrorModel.format(data, status: number?, errorMessage: string?)
	return {
		failureReason = FailureReason.fromValue(data.failureReason),
		ampFeatureCheck = data.ampFeatureCheck,
		ampRecourseActions = AmpRecourseAction.fromValues(data.ampRecourseActions),
		invalidItems = formatInvalidItems(data.invalidItems),
		purchaseGiftRequest = data.purchaseGiftRequest,
		acceptGiftRequest = data.acceptGiftRequest,
		status = status,
		errorMessage = errorMessage,
	}
end

function GiftErrorModel.invalidRequest(errorMessage: string?)
	return {
		failureReason = FailureReason.InvalidInput,
		errorMessage = errorMessage,
	}
end

return GiftErrorModel