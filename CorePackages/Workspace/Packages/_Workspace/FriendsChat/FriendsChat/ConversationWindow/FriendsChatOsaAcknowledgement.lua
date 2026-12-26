local Players = game:GetService("Players")

local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local AppChatNetworking = require(parent.AppChatNetworking)

local GetConversationStore = require(parent.AppChat.GetConversationStore)
local fetchConversationDetailsToSignals = require(parent.AppChat.fetchConversationDetailsToSignals)
local useIsGuiInChatVisible = require(parent.AppChat.useIsGuiInChatVisible)

local result = require(parent.ExpChatShared).Logger:new(script.Name)
local submissionKeySet = {}
local recordModalSequenceResponsesBySubmissionKey = {}
local counts = {}
local submissionKeySet2 = {}

local function getSubmissionKey(p: string): string -- 2 equivalent calls inferred from this helper
	local localPlayer = Players.LocalPlayer
	return `{if localPlayer then localPlayer.UserId else 0}:{p}`
end

local function hasSubmitted(p: string): boolean
	return submissionKeySet[getSubmissionKey(p)] == true -- inferred equivalent call
end

local function isRetryable(data): boolean -- 1 equivalent call inferred from this helper
	if typeof(data) ~= "table" then
		return true
	end
	local statusCode = data.StatusCode or data.statusCode or data.responseCode
	return statusCode == nil or statusCode <= 0 or statusCode == 408 or statusCode == 429 or statusCode >= 500
end

local function markAcknowledged(conversationId: string)
	local conversationStore = GetConversationStore(false)
	local conversation = conversationStore.getConversation(conversationId, false)
	if
		conversation
		and conversation.osaAcknowledgementStatus ~= AppChatNetworking.Constants.OsaAcknowledgementStatusResponse.Acknowledged
	then
		local clone = table.clone(conversation)
		clone.osaAcknowledgementStatus = AppChatNetworking.Constants.OsaAcknowledgementStatusResponse.Acknowledged
		conversationStore.upsertConversation(clone)
	end
end

local function useFriendsChatOsaAcknowledgement(data)
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return GetConversationStore(p).getConversation(data.conversationId, p)
		end)
	end, { data.conversationId })
	local signalState = SignalsReact.useSignalState(computed)
	local isUnacknowledged = signalState ~= nil
		and signalState.osaAcknowledgementStatus == AppChatNetworking.Constants.OsaAcknowledgementStatusResponse.Unacknowledged
	local source = if signalState then signalState.source else nil

	local isGuiInChatVisible = useIsGuiInChatVisible(data.guiObjectRef, { data.guiObjectRef.current })
	local state, setState = React.useState(0)

	React.useEffect(
		function()
			local conversationId = data.conversationId
			local submissionKey = getSubmissionKey(conversationId) -- inferred equivalent call
			if
				conversationId == ""
				or not isUnacknowledged
				or not isGuiInChatVisible
				or submissionKeySet[submissionKey]
				or submissionKeySet2[submissionKey]
			then
				return
			end

			local flag = false
			local function scheduleRetry(data)
				local count = counts[submissionKey] or 0
				if not isRetryable(data) or count >= 4 then -- inferred equivalent call
					submissionKeySet2[submissionKey] = true
					return
				end
				local duration = 2 ^ math.max(count - 1, 0) * 1
				task.delay(duration, function()
					if not flag then
						setState(function(x)
							return x + 1
						end)
					end
				end)
			end
			local recordModalSequenceResponse = recordModalSequenceResponsesBySubmissionKey[submissionKey]
			if recordModalSequenceResponse then
				recordModalSequenceResponse:catch(scheduleRetry)
				return function()
					flag = true
				end
			end

			local isFriends = source == "friends"
			local recordModalSequenceResponse2 = AppChatNetworking.http.RecordModalSequenceResponse(nil, {
				actionType = "record_has_seen",
				modalSequence = "conversation_inline_top_modal",
				modalVariant = "OsaContextCard",
				conversationId = if isFriends then nil else conversationId,
				friendId = if isFriends then data.userId else nil,
			})
			counts[submissionKey] = (counts[submissionKey] or 0) + 1
			recordModalSequenceResponsesBySubmissionKey[submissionKey] = recordModalSequenceResponse2

			recordModalSequenceResponse2:andThen(function()
				recordModalSequenceResponsesBySubmissionKey[submissionKey] = nil
				counts[submissionKey] = nil
				submissionKeySet[submissionKey] = true
				markAcknowledged(conversationId)
				if not isFriends then
					fetchConversationDetailsToSignals(conversationId)
						:andThen(function()
							markAcknowledged(conversationId)
						end)
						:catch(function(err)
							result:warning(
								`Failed to refresh conversation after Friends Chat OSA acknowledgement: {tostring(err)}`
							)
						end)
				end
			end)
				:catch(function(data)
					recordModalSequenceResponsesBySubmissionKey[submissionKey] = nil
					result:error(`Failed to record Friends Chat OSA acknowledgement: {tostring(data)}`)
					scheduleRetry(data)
				end)
			return function()
				flag = true
			end
		end,
		{ data.conversationId, data.userId, isUnacknowledged, isGuiInChatVisible, source, state }
	)
end

return {
	useAcknowledgement = useFriendsChatOsaAcknowledgement,
	hasSubmitted = hasSubmitted,
}