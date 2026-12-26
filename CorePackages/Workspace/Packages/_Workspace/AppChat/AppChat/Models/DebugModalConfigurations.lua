local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)

local DebugModalConfigurations = {}

function DebugModalConfigurations.chatLandingAgeVerifiedTimedModal()
	return {
		modal_variant = AppChatNetworking.Constants.ChatLandingModalVariant.ChatLandingAgeVerifiedCommsTimedModal,
		modal_layout = {
			id = "asdf",
			header = {
				text = "FAE Title",
				additional_content = {
					{
						type = AppChatNetworking.Constants.ModalContentType.Countdown,
						text = "14 days left",
					},
				},
			},
			body = {
				text = "FAE debug Body",
				additional_content = {
					{
						type = AppChatNetworking.Constants.ModalContentType.Link,
						text = "Learn more",
					},
				},
			},
			buttons = {
				{
					text = "Continue",
					action = { type = "open_fae_upsell" },
				},

				{
					text = "View Details",
					action = { type = "open_fae_view_details" },
				},
			},
			dismissible = true,
			seen_record_action = "none",
			dismiss_record_action = "none",
			dismissed_record_action = "none",
		},
	}
end

function DebugModalConfigurations.faeUpsell()
	return {
		modal_variant = AppChatNetworking.Constants.ChatLandingModalVariant.AgeAssuranceUpsell,
		modal_layout = {
			id = "asdf",
			label = { text = "New" },
			header = { text = "FAE Title" },
			body = {
				text = "FAE debug Body",
				additional_content = {
					{
						type = AppChatNetworking.Constants.ModalContentType.Link,
						text = "Learn more",
					},
				},
			},
			buttons = {
				{ text = "Continue" },
			},
			seen_record_action = "none",
			dismiss_record_action = "none",
			dismissed_record_action = "none",
		},
	}
end

function DebugModalConfigurations.conversationOverlay(modal_variant)
	return {
		modal_variant = modal_variant,
		modal_layout = {
			id = "asdf",
			seen_record_action = "none",
			dismiss_record_action = "none",
			dismissed_record_action = "none",
		},
	}
end

function DebugModalConfigurations.conversationTopModal(modal_variant)
	return {
		modal_variant = modal_variant,
		modal_layout = {
			id = "",
			body = { text = "Add Trusted Connection" },
			buttons = {
				{ text = "Add" },
			},
			seen_record_action = "none",
			dismiss_record_action = "none",
			dismissed_record_action = "none",
		},
	}
end

return DebugModalConfigurations