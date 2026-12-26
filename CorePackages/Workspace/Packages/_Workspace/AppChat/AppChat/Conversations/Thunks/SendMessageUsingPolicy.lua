local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local RequestTimeDiag = require(parent.Analytics).RequestTimeDiag
local FFlagDisableLegacyReportToDiag = require(parent.SharedFlags.FFlagDisableLegacyReportToDiag)
local Constants = require(AppChat.Constants)
local Promise = require(parent.Promise)
local StatusCodes = require(parent.Http).StatusCodes

local responseStatus = require(parent.AppChatNetworking).Constants.ResponseStatus
local FFlagAppChatPerfTracking = require(AppChat.Flags.FFlagAppChatPerfTracking)
local FFlagAppChatMessageTTIMilestones = require(AppChat.Flags.FFlagAppChatMessageTTIMilestones)
local AppChatPerfTracker = require(AppChat.Telemetry.AppChatPerfTracker)
local result = require(AppChat.Logger):new(script.Name)

local function invokeSendMessage(object, p)
	local success, result2 = pcall(function()
		return object:sendMessage(p)
	end)
	if not success then
		result:error("sendPolicy:sendMessage threw synchronously: {}", tostring(result2))
		return Promise.reject({ sendMessageSyncError = tostring(result2) })
	end
	return result2
end

return function(object, _)
	local v = if FFlagDisableLegacyReportToDiag
		then nil
		else RequestTimeDiag:new(Constants.PerformanceMeasurement.LUA_CHAT_SEND_MESSAGE)

	return function(p)
		object:onBeforeSendingMessage(p)

		if FFlagAppChatPerfTracking and FFlagAppChatMessageTTIMilestones then
			local v2 = { conversationId = object.conversationId }
			AppChatPerfTracker.trackMilestone(
				AppChatPerfTracker.Events.MessageSendTTI,
				AppChatPerfTracker.Milestone.PrimaryDataStarted.Name,
				v2
			)
			AppChatPerfTracker.trackSubphase(
				AppChatPerfTracker.Events.MessageSendTTI,
				AppChatPerfTracker.Milestone.PrimaryDataStarted.Name,
				AppChatPerfTracker.Milestone.PrimaryDataStarted.Subphase.NetworkFetch,
				v2
			)
			AppChatPerfTracker.trackRequest(
				AppChatPerfTracker.Events.MessageSendTTI,
				AppChatPerfTracker.Milestone.PrimaryDataStarted.Name,
				"SendChatTextMessage",
				v2
			)
		end

		return invokeSendMessage(object, p)
			:andThen(function(err)
				if v then
					v:report()
				end

				if
					not err
					or not err.responseBody
					or err.responseCode ~= StatusCodes.OK
					or not err.responseBody.messages
					or #err.responseBody.messages == 0
					or err.responseBody.messages[1].status
						and err.responseBody.messages[1].status ~= ""
						and err.responseBody.messages[1].status ~= responseStatus.SUCCESS
				then
					return Promise.reject(err)
				end

				return err
			end)
			:andThen(function(p2)
				return object:onSuccess(p, p2)
			end)
			:catch(function(err)
				return object:onFailure(p, err)
			end)
	end
end