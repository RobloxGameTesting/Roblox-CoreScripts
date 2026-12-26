local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AbuseVector = require(parent.UniversalFeatureRestrictions.AbuseVector)
local AppChatNetworking = require(parent.AppChatNetworking)
local partyChatTimeoutReceivedSignal = require(parent.InterventionShared).Signals.partyChatTimeoutReceivedSignal
local React = require(parent.React)
local showFeatureRestriction = require(parent.UniversalFeatureRestrictions.showFeatureRestriction)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch

local ChatModerationStatusRefreshCoordinator = require(AppChat.Stores.ChatModerationStatusRefreshCoordinator)
local getResponseBody = require(AppChat.Stores.Ingestion.getResponseBody)
local serializeChatTimeoutRange = require(AppChat.Utils.serializeChatTimeoutRange)

local FFlagAppChatReactiveFeatureRestrictions = require(parent.SharedFlags).FFlagAppChatReactiveFeatureRestrictions

local result = require(AppChat.Logger):new(script.Name)

local function usePartyChatReactiveFeatureRestriction(flag: boolean)
	local dispatch = useDispatch()

	React.useEffect(function()
		if not FFlagAppChatReactiveFeatureRestrictions or not flag then
			return nil
		end

		local flag2 = false

		local owner = ChatModerationStatusRefreshCoordinator.createOwner()
		local result2 = ChatModerationStatusRefreshCoordinator.enqueue(owner, function()
			return dispatch(AppChatNetworking.rodux.GetChatModerationStatuses.API())
		end)

		result2.promise:andThen(function(p)
			local responseBody = getResponseBody(p)
			local user_timeout_range = if responseBody then responseBody.user_timeout_range else nil
			local v = if user_timeout_range then serializeChatTimeoutRange(user_timeout_range) else nil

			if
				not flag2
				and ChatModerationStatusRefreshCoordinator.isLatestGeneration(result2.generation)
				and v ~= nil
				and v.requiresAcknowledgement == true
			then
				showFeatureRestriction(AbuseVector.PartyChat, {
					onAcknowledgementSuccess = function()
						partyChatTimeoutReceivedSignal:fire(nil)
					end,
				})
			end
		end)
			:catch(function()
				result:warning("Failed to refresh Party Chat moderation status on entry")
			end)

		return function()
			flag2 = true
			ChatModerationStatusRefreshCoordinator.cancelOwner(owner)
		end
	end, { dispatch, flag })
end

return usePartyChatReactiveFeatureRestriction