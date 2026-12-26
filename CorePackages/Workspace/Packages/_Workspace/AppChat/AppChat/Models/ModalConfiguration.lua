local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)

local ModalConfiguration = {}

ModalConfiguration.default = {
	modal_variant = "none",
	modal_layout = {
		id = "",
		seen_record_action = "none",
		dismissed_record_action = "none",
	},
}

local modal_layout = ModalConfiguration.default.modal_layout

ModalConfiguration.defaultChatLandingModal = {
	modal_variant = "none",
	modal_layout = modal_layout,
}

ModalConfiguration.defaultConversationTopModal = {
	modal_variant = "none",
	modal_layout = modal_layout,
}

ModalConfiguration.defaultConversationOverlay = {
	modal_variant = "none",
	modal_layout = modal_layout,
}

ModalConfiguration.defaultConversationBottomModal = {
	modal_variant = "none",
	modal_layout = modal_layout,
}

ModalConfiguration.defaultPendingStateModal = {
	modal_variant = "none",
	modal_layout = modal_layout,
}

return ModalConfiguration