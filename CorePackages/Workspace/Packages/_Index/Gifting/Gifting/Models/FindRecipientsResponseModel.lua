local Gifting = script:FindFirstAncestor("Gifting")
local parent = Gifting.Parent

local t = require(parent.t)

local UserRelationship = require(Gifting.Enums.UserRelationship)
local GiftModelUtils = require(Gifting.Models.GiftModelUtils)
local Types = require(Gifting.Types)

local interface = t.interface({ userId = t.number })

local function formatRecipientResult(options)
	local success, result = interface(options)
	if not success then
		return nil, `recipient: {result}`
	end

	local userRelationship = UserRelationship.fromValue(options.userRelationship)
	if userRelationship == nil then
		return nil, GiftModelUtils.invalidField("recipient.userRelationship", options.userRelationship)
	end

	return {
		userId = options.userId,
		username = options.username or "",
		displayName = options.displayName or "",
		thumbnailUrl = options.thumbnailUrl or "",
		userRelationship = userRelationship,
	}
end

local FindRecipientsResponseModel = {}

function FindRecipientsResponseModel.format(self)
	local recipients, v = GiftModelUtils.formatList("recipients", self.recipients or {}, formatRecipientResult)
	if recipients == nil then
		return nil, v
	end

	return {
		recipients = recipients,
		nextCursor = self.nextCursor,
	}
end

return FindRecipientsResponseModel