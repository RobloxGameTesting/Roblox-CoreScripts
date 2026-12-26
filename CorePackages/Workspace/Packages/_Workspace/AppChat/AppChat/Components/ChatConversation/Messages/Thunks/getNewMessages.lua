local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local Promise = require(parent.Promise)
local FFlagDisableLegacyReportToDiag = require(parent.SharedFlags.FFlagDisableLegacyReportToDiag)
local FFlagAppChatEnableReactions = require(parent.SharedFlags).FFlagAppChatEnableReactions

local Constants = require(AppChat.Constants)
local reportToDiagByCountryCode = require(AppChat.Utils.reportToDiagByCountryCode)
local result = require(AppChat.Logger):new(script.Name)
local FFlagAppChatPerfTracking = require(AppChat.Flags.FFlagAppChatPerfTracking)
local FFlagAppChatMessageTTIMilestones = require(AppChat.Flags.FFlagAppChatMessageTTIMilestones)
local AppChatPerfTracker = require(AppChat.Telemetry.AppChatPerfTracker)
local GetMessageReactionsStore = require(AppChat.Stores.GetMessageReactionsStore)

local function fn(x) -- 1 equivalent call inferred from this helper
	local elapsed = tick() - x
	reportToDiagByCountryCode(
		Constants.PerformanceMeasurement.LUA_CHAT_RECEIVE_MESSAGE,
		"MessageReceivedTime",
		elapsed
	)
end

return function(conversationId: string, flag: boolean, p: number)
	result:info("Getting new messages for {}", conversationId)
	return function(object)
		local list = {}
		local state = object:getState()
		local conversation = state.ChatAppReducer.Conversations[conversationId]
		if not conversation then
			table.insert(
				list,
				object:dispatch(AppChatNetworking.rodux.GetConversationDetails.API(conversationId)):catch(function(err)
					result:error(`AppChatNetworking failure in GetConversationDetails: {tostring(err)}`)
				end)
			)
		end

		local v = FFlagAppChatPerfTracking and FFlagAppChatMessageTTIMilestones and not flag

		if v then
			local v2 = { conversationId = conversationId }
			AppChatPerfTracker.trackMilestone(
				AppChatPerfTracker.Events.MessageReceiveTTI,
				AppChatPerfTracker.Milestone.PrimaryDataStarted.Name,
				v2
			)
			AppChatPerfTracker.trackSubphase(
				AppChatPerfTracker.Events.MessageReceiveTTI,
				AppChatPerfTracker.Milestone.PrimaryDataStarted.Name,
				AppChatPerfTracker.Milestone.PrimaryDataStarted.Subphase.NetworkFetch,
				v2
			)
			AppChatPerfTracker.trackRequest(
				AppChatPerfTracker.Events.MessageReceiveTTI,
				AppChatPerfTracker.Milestone.PrimaryDataStarted.Name,
				"GetNewerMessages",
				v2
			)
		end

		table.insert(
			list,
			object:dispatch(AppChatNetworking.rodux.GetNewerMessages.API(conversationId))
				:andThen(function(p2)
					if not FFlagDisableLegacyReportToDiag then
						fn(p) -- inferred equivalent call
					end
					if v then
						local v2 = { conversationId = conversationId }
						AppChatPerfTracker.trackMilestone(
							AppChatPerfTracker.Events.MessageReceiveTTI,
							AppChatPerfTracker.Milestone.PrimaryDataReady.Name,
							v2
						)
						AppChatPerfTracker.trackSubphase(
							AppChatPerfTracker.Events.MessageReceiveTTI,
							AppChatPerfTracker.Milestone.PrimaryDataReady.Name,
							AppChatPerfTracker.Milestone.PrimaryDataReady.Subphase.ResponseReceived,
							v2
						)
					end
					if FFlagAppChatEnableReactions and p2.responseBody then
						GetMessageReactionsStore(false).ingestMessageReactions(p2.responseBody.messages)
					end
				end)
				:catch(function(err)
					result:error(`AppChatNetworking failure in GetNewerMessages: {tostring(err)}`)
				end)
		)

		return Promise.allSettled(list)
	end
end