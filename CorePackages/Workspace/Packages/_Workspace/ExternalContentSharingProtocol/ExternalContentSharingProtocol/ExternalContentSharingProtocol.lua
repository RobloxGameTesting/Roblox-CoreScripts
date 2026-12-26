local parent = script.Parent
local parent2 = parent.Parent

local MessageBus = require(parent2.MessageBus).MessageBus
local t = require(parent2.t)
local ExternalContentSharingProtocolTypes = require(script.Parent.ExternalContentSharingProtocolTypes)
local MessageBus2 = require(parent2.MessageBus)

local validateParams = t.strictInterface({
	text = t.string,
	context = t.optional(t.string),
})

local validateParams2 = t.strictInterface({
	url = t.string,
	context = t.optional(t.string),
})

local validateParams3 = t.strictInterface({
	context = t.optional(t.string),
	image = t.string,
	shareSheetTitle = t.optional(t.string),
	url = t.optional(t.string),
})

local validateParams4 = t.strictInterface({
	context = t.optional(t.string),
	shareSheetTitle = t.optional(t.string),
	url = t.optional(t.string),
	video = t.string,
})

local validateParams5 = t.strictInterface({
	text = t.string,
	context = t.optional(t.string),
})

local ExternalContentSharingProtocol = {
	EXTERNAL_CONTENT_SHARING_SHARE_TEXT_DESCRIPTOR = {
		mid = MessageBus.getMessageId("ExternalContentSharing", "shareText"),
		validateParams = validateParams,
	},
	EXTERNAL_CONTENT_SHARING_SHARE_URL_DESCRIPTOR = {
		mid = MessageBus.getMessageId("ExternalContentSharing", "shareUrl"),
		validateParams = validateParams2,
	},
	EXTERNAL_CONTENT_SHARING_SHARE_IMAGE_DESCRIPTOR = {
		mid = MessageBus.getMessageId("ExternalContentSharing", "shareImage"),
		validateParams = validateParams3,
	},
	EXTERNAL_CONTENT_SHARING_SHARE_VIDEO_DESCRIPTOR = {
		mid = MessageBus.getMessageId("ExternalContentSharing", "shareVideo"),
		validateParams = validateParams4,
	},
	EXTERNAL_CONTENT_SHARING_SET_CLIPBOARD_TEXT_DESCRIPTOR = {
		mid = MessageBus.getMessageId("ExternalContentSharing", "setClipboardText"),
		validateParams = validateParams5,
	},
}
ExternalContentSharingProtocol.__index = ExternalContentSharingProtocol

function ExternalContentSharingProtocol.new(messageBus)
	return setmetatable({
		messageBus = messageBus or MessageBus,
	}, ExternalContentSharingProtocol)
end

function ExternalContentSharingProtocol:shareText(p)
	self.messageBus.publish(self.EXTERNAL_CONTENT_SHARING_SHARE_TEXT_DESCRIPTOR, p)
end

function ExternalContentSharingProtocol:shareUrl(p)
	self.messageBus.publish(self.EXTERNAL_CONTENT_SHARING_SHARE_URL_DESCRIPTOR, p)
end

function ExternalContentSharingProtocol:shareImage(p)
	self.messageBus.publish(self.EXTERNAL_CONTENT_SHARING_SHARE_IMAGE_DESCRIPTOR, p)
end

function ExternalContentSharingProtocol:shareVideo(p)
	self.messageBus.publish(self.EXTERNAL_CONTENT_SHARING_SHARE_VIDEO_DESCRIPTOR, p)
end

function ExternalContentSharingProtocol:setClipboardText(clipboardText)
	self.messageBus.publish(self.EXTERNAL_CONTENT_SHARING_SET_CLIPBOARD_TEXT_DESCRIPTOR, clipboardText)
end

ExternalContentSharingProtocol.default = ExternalContentSharingProtocol.new()

return ExternalContentSharingProtocol