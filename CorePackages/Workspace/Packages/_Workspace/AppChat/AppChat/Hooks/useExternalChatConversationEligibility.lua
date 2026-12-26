local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local createCurrentTimeSignal = require(parent.SignalsUtils).createCurrentTimeSignal

local GetChatModerationStatusDataHydration = require(AppChat.Stores.GetChatModerationStatusDataHydration)
local GetConversationStore = require(AppChat.Stores.GetConversationStore)
local getConversationSendEligibilityStatus = require(AppChat.Utils.getConversationSendEligibilityStatus)

local function areResultsEqual(a, b): boolean
	if a.isLoading ~= b.isLoading or #a.eligibleConversations ~= #b.eligibleConversations then
		return false
	end

	for k, eligibleConversation in a.eligibleConversations do
		if eligibleConversation ~= b.eligibleConversations[k] then
			return false
		end
	end

	return true
end

local function useExternalChatConversationEligibility(data)
	local chatModerationStatusDataHydration = GetChatModerationStatusDataHydration()
	local currentTimeSignal = React.useMemo(function()
		return createCurrentTimeSignal(1)
	end, {})

	local computed = React.useMemo(
		function()
			return Signals.createComputed(function(scope)
				local eligibleConversations = {}
				if not data.isActive then
					return {
						eligibleConversations = eligibleConversations,
						isLoading = true,
					}
				end

				local currentTimestamp = currentTimeSignal(scope)
				for _, conversation in data.conversations do
					local conversationSendEligibilityStatus = getConversationSendEligibilityStatus({
						allowConversationStatusLoading = false,
						conversation = conversation,
						currentTimestamp = currentTimestamp,
						isAvailable = true,
						isGroupChatEnabled = data.isGroupChatEnabled,
						scope = scope,
						timeoutStore = chatModerationStatusDataHydration,
					})
					if conversationSendEligibilityStatus == "loading" then
						return {
							eligibleConversations = {},
							isLoading = true,
						}
					elseif conversationSendEligibilityStatus == "eligible" then
						table.insert(eligibleConversations, conversation)
						if #eligibleConversations >= data.maxConversationCount then
							break
						end
					end
				end

				return {
					eligibleConversations = eligibleConversations,
					isLoading = false,
				}
			end, areResultsEqual)
		end,
		{
			currentTimeSignal,
			data.conversations,
			data.isActive,
			data.isGroupChatEnabled,
			data.maxConversationCount,
			chatModerationStatusDataHydration,
		}
	)

	return SignalsReact.useSignalState(computed)
end

return useExternalChatConversationEligibility