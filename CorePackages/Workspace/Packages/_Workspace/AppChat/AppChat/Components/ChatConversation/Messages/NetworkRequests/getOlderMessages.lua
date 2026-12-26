local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local AppChatNetworking = require(parent.AppChatNetworking)
local FFlagAppChatEnableReactions = require(parent.SharedFlags).FFlagAppChatEnableReactions

local FFlagAppChatPerfTracking = require(AppChat.Flags.FFlagAppChatPerfTracking)
local FFlagAppChatMessageTTIMilestones = require(AppChat.Flags.FFlagAppChatMessageTTIMilestones)
local FFlagAppChatIncrementalPaginationProjection = require(AppChat.Flags.FFlagAppChatIncrementalPaginationProjection)
local AppChatPerfTracker = require(AppChat.Telemetry.AppChatPerfTracker)
local GetConversationMessageViewModelStore = require(AppChat.Stores.GetConversationMessageViewModelStore)
local GetMessageReactionsStore = require(AppChat.Stores.GetMessageReactionsStore)

local function getOlderMessages(conversationId: string, _, p: string?)
	return function(object)
		local v = FFlagAppChatPerfTracking and FFlagAppChatMessageTTIMilestones and p == nil

		if v then
			local v2 = { conversationId = conversationId }
			AppChatPerfTracker.trackMilestone(
				AppChatPerfTracker.Events.ChatConversationTTI,
				AppChatPerfTracker.Milestone.PrimaryDataStarted.Name,
				v2
			)
			AppChatPerfTracker.trackSubphase(
				AppChatPerfTracker.Events.ChatConversationTTI,
				AppChatPerfTracker.Milestone.PrimaryDataStarted.Name,
				AppChatPerfTracker.Milestone.PrimaryDataStarted.Subphase.NetworkFetch,
				v2
			)
			AppChatPerfTracker.trackRequest(
				AppChatPerfTracker.Events.ChatConversationTTI,
				AppChatPerfTracker.Milestone.PrimaryDataStarted.Name,
				"GetOlderMessages",
				v2
			)
		end

		if FFlagAppChatIncrementalPaginationProjection then
			GetConversationMessageViewModelStore(false).conversationMessageListStore.setLoading(conversationId, true)
		end
		local result = object:dispatch(AppChatNetworking.rodux.GetOlderMessages.API(conversationId, p))

		if v then
			result = result:tap(function()
				local v = { conversationId = conversationId }
				AppChatPerfTracker.trackMilestone(
					AppChatPerfTracker.Events.ChatConversationTTI,
					AppChatPerfTracker.Milestone.PrimaryDataReady.Name,
					v
				)
				AppChatPerfTracker.trackSubphase(
					AppChatPerfTracker.Events.ChatConversationTTI,
					AppChatPerfTracker.Milestone.PrimaryDataReady.Name,
					AppChatPerfTracker.Milestone.PrimaryDataReady.Subphase.ResponseReceived,
					v
				)
			end)
		end

		if FFlagAppChatEnableReactions then
			result = result:andThen(function(p)
				if p.responseBody then
					GetMessageReactionsStore(false).ingestMessageReactions(p.responseBody.messages)
				end
				return p
			end)
		end

		if FFlagAppChatIncrementalPaginationProjection then
			result = result:finally(function()
				GetConversationMessageViewModelStore(false).conversationMessageListStore.setLoading(
					conversationId,
					false
				)
			end)
		end

		return result:catch(function(err)
			warn("AppChatNetworking failure in getOlderMessages, Status: " .. tostring(err))
		end)
	end
end

return getOlderMessages