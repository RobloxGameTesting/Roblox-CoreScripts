local AppChatNetworking = script:FindFirstAncestor("AppChatNetworking")
local Packages = script:FindFirstAncestor("Packages")
local CHAT_PLATFORM_BASE_URL = require(AppChatNetworking.url.CHAT_PLATFORM_BASE_URL)
local SharedTypes = require(AppChatNetworking.responses.SharedTypes)
local result = require(Packages.Loggers).Logger:new(script.Name)

local RoduxNetworking = require(script.Parent.RoduxNetworking)

return RoduxNetworking.POST(
	script.Name,
	function(
		callback,
		action_type,
		modal_sequence: string,
		modal_id: string,
		modal_variant: string,
		conversation_id,
		friend_id
	)
		if conversation_id and friend_id then
			result:warn("Both conversation ID and friend ID provided to RecordModalSequenceResponse.")
		end

		local v = {
			action_type = action_type,
			modal_sequence = modal_sequence,
			modal_id = modal_id,
			modal_variant = modal_variant,
			conversation_id = conversation_id,
			friend_id = friend_id,
		}

		return callback(CHAT_PLATFORM_BASE_URL)
			:path("v1")
			:path("record-modal-sequence-response")
			:body(v)
	end
)