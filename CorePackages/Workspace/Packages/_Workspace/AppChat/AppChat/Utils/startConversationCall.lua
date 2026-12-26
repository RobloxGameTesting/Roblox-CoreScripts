local Players = game:GetService("Players")

local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local SharedFlags = require(parent.SharedFlags)
local FFlagFriendsCallingClientGate_DEV = SharedFlags.FFlagFriendsCallingClientGate_DEV
local startCall = require(parent.FriendsCalling.startCall)
local FriendsCallingTelemetrySurface = require(parent.FriendsCalling.FriendsCallingTelemetrySurface)

local getOtherParticipants = require(AppChat.Conversations.getOtherParticipants)
local GetConversationStore = require(AppChat.Stores.GetConversationStore)
local ConversationRoduxSeed = require(AppChat.Utils.ConversationRoduxSeed)

local function toStartCallParams(conversationId: string)
	local conversation = GetConversationStore(false).getConversation(conversationId, false)
	if ConversationRoduxSeed.isFriendsPlaceholderConversation(conversationId, conversation) then
		local userId = Players.LocalPlayer.UserId
		return { participantIds = { tonumber(getOtherParticipants(conversation, userId)[1]) } }
	end
	return { conversationId = conversationId }
end

local function startConversationCall(conversationId: string, p)
	if not FFlagFriendsCallingClientGate_DEV then
		return
	end
	local startCallParams = toStartCallParams(conversationId)
	local v = { conversationId = conversationId }
	startCall(startCallParams, p or FriendsCallingTelemetrySurface.Chat, v)
end

return startConversationCall