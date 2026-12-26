local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local HttpService = game:GetService("HttpService")

local React = require(parent.React)

local ChatConversationTelemetryEvents = require(script.Parent.Parent.ChatConversationTelemetryEvents)
local ChatConversationTelemetryLayer = require(AppChat.Telemetry.Layers.ChatConversationTelemetryLayer)
local Enums = require(AppChat.MessageData.Enums)
local GetConversationMessageStore = require(AppChat.Stores.GetConversationMessageStore)
local ReactionTelemetryConstants = require(script.Parent.ReactionTelemetryConstants)
local useGetConversationFromId = require(AppChat.Hooks.useGetConversationFromId)
local useRecipientIds = require(AppChat.Hooks.useRecipientIds)
local createTelemetryEmitter = require(AppChat.Telemetry.createTelemetryEmitter)

local function encodeJson(value) -- 2 equivalent calls inferred from this helper
	local success, result = pcall(HttpService.JSONEncode, HttpService, value)
	return if success then result else nil
end

local function useReactionTelemetry(p: string, message_id: string)
	local context = React.useContext(ChatConversationTelemetryLayer.Context)
	local recipient_ids = encodeJson(useRecipientIds(useGetConversationFromId(p))) or "[]" -- inferred equivalent call

	return React.useCallback(
		function(event_type, component, emoji_id: string?, p)
			local message = GetConversationMessageStore(false).getMessage(message_id, false)
			local sender_user_id = if message then message.sender_user_id else nil
			local v = {
				event_id = HttpService:GenerateGUID(false),
				event_type = event_type,
				component = component,
				emoji_id = emoji_id,
				message_id = message_id,
				message_sender_user_id = if sender_user_id then tostring(sender_user_id) else nil,
				is_locked = message ~= nil and message.visibility == Enums.MessageVisibility.Hidden,
				recipient_ids = recipient_ids,
				extra_json = if p then encodeJson(p) else nil, -- inferred equivalent call
			}
			createTelemetryEmitter(context).emit(
				ChatConversationTelemetryEvents.FriendsChatReaction,
				v
			)
		end,
		{ context, message_id, recipient_ids }
	)
end

return useReactionTelemetry