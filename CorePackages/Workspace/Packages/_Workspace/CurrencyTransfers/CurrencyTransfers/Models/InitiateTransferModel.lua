local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent
local types = require(CurrencyTransfers.types)
local t = require(parent.t)
local FFlagShowRemainingTransfersForNonPlus = require(CurrencyTransfers.Flags.FFlagShowRemainingTransfersForNonPlus)
local TransferBenefitSource = require(CurrencyTransfers.Enums.TransferBenefitSource)

local InitiateTransferModel = {}

function InitiateTransferModel.new(p)
	assert(InitiateTransferModel.isValid(p))

	InitiateTransferModel.__index = InitiateTransferModel

	setmetatable(p, InitiateTransferModel)

	return p
end

function InitiateTransferModel.mock(options)
	options = options or {}
	local robuxTransfer = options.robuxTransfer or {}
	local sender = robuxTransfer.sender or {
		targetDisplayName = "MockSender",
		targetId = 0,
		targetName = "mock",
		type = 1,
	}
	local recipient = robuxTransfer.recipient or {
		targetDisplayName = "MockRecipient",
		targetId = 0,
		targetName = "mock",
		type = 1,
	}
	local userRelationshipDetail = options.userRelationshipDetail or {
		mutualFriendsCount = 0,
		userAccountSinceYear = 0,
		areFriends = false,
	}
	local initiateTransferModel = InitiateTransferModel.new({
		transferRequestId = options.transferRequestId or "RXT-1234567890",
		robuxTransfer = {
			transferId = robuxTransfer.transferId or 1234567890,
			sender = sender,
			recipient = recipient,
		},
		userRelationshipDetail = userRelationshipDetail,
		senderRobuxBalance = options.senderRobuxBalance or 0,
	})

	return initiateTransferModel
end

function InitiateTransferModel.format(data)
	local robuxTransfer = data.robuxTransfer
	local sender = robuxTransfer.sender

	local sender2
	if sender then
		sender2 = {
			targetDisplayName = sender.targetDisplayName,
			targetId = sender.targetId,
			targetName = sender.targetName,
			type = sender.type,
		}
	else
		sender2 = { targetDisplayName = "", targetId = 0, targetName = "", type = 0 }
	end
	local initiateTransferModel = InitiateTransferModel.new({
		transferRequestId = data.transferRequestId,
		robuxTransfer = {
			transferId = robuxTransfer.transferId,
			sender = sender2,
			recipient = {
				targetDisplayName = robuxTransfer.recipient.targetDisplayName,
				targetId = robuxTransfer.recipient.targetId,
				targetName = robuxTransfer.recipient.targetName,
				type = robuxTransfer.recipient.type,
			},
		},
		senderRobuxBalance = data.senderRobuxBalance,
		minimumTransferAmount = data.minimumTransferAmount,
		maximumTransferAmount = data.maximumTransferAmount,
		userRelationshipDetail = {
			friendSinceYear = data.userRelationshipDetail.friendSinceYear,
			friendSinceDate = data.userRelationshipDetail.friendSinceDate,
			mutualFriendsCount = data.userRelationshipDetail.mutualFriendsCount,
			userAccountSinceYear = data.userRelationshipDetail.userAccountSinceYear,
			areFriends = data.userRelationshipDetail.areFriends,
		},
		transferBenefitSource =
			if FFlagShowRemainingTransfersForNonPlus then TransferBenefitSource.fromValue(data.benefitSource) else nil,

		numFreeTransfersRemaining = if FFlagShowRemainingTransfersForNonPlus and type(data.numFreeTransfersRemaining) == "number"
			then data.numFreeTransfersRemaining
			else nil,
	})

	return initiateTransferModel
end

InitiateTransferModel.isValid = t.strictInterface({
	transferRequestId = t.string,
	robuxTransfer = t.strictInterface({
		transferId = t.number,
		sender = t.strictInterface({
			targetDisplayName = t.string,
			targetId = t.number,
			targetName = t.string,
			type = t.number,
		}),
		recipient = t.strictInterface({
			targetDisplayName = t.string,
			targetId = t.number,
			targetName = t.string,
			type = t.number,
		}),
	}),
	userRelationshipDetail = t.strictInterface({
		friendSinceYear = t.optional(t.number),
		friendSinceDate = t.optional(t.strictInterface({
			year = t.number,
			month = t.number,
			day = t.number,
		})),
		mutualFriendsCount = t.number,
		userAccountSinceYear = t.number,
		areFriends = t.boolean,
	}),
	senderRobuxBalance = t.number,
	minimumTransferAmount = t.optional(t.number),
	maximumTransferAmount = t.optional(t.number),
	transferBenefitSource = t.optional(t.string),
	numFreeTransfersRemaining = t.optional(t.number),
})

return InitiateTransferModel