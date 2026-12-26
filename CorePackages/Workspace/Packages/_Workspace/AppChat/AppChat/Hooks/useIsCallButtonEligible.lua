local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local ConversationChannels = require(AppChat.Models.ConversationChannels)
local GetConversationStore = require(AppChat.Stores.GetConversationStore)
local fetchConversationDetailsToSignals = require(AppChat.Stores.Networking.fetchConversationDetailsToSignals)
local ConversationRoduxSeed = require(AppChat.Utils.ConversationRoduxSeed)
local Logger = require(AppChat.Logger)

local FFlagFriendsCallingClientGate_DEV = require(parent.SharedFlags).FFlagFriendsCallingClientGate_DEV

local function useIsCallButtonEligible(id: string?)
	if not FFlagFriendsCallingClientGate_DEV then
		return false
	end

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p): boolean
			if id == nil then
				return false
			end
			local conversation = GetConversationStore(false).getConversation(id, p)
			local conversation2 = if conversation ~= nil and conversation.id == id then conversation else nil

			if conversation2 == nil then
				return false
			end
			return conversation2.callButtonEligibility == ConversationChannels.CallButtonEligibility.Eligible
		end)
	end, { id or false })
	local computed2 = React.useMemo(function()
		return Signals.createComputed(function(p): boolean
			if id == nil then
				return false
			end
			local conversation = GetConversationStore(false).getConversation(id, p)
			local conversation2 = if conversation ~= nil and conversation.id == id then conversation else nil

			if ConversationRoduxSeed.isFriendsPlaceholderConversation(id, conversation2) then
				return false
			end
			return conversation2 == nil
		end)
	end, { id or false })
	local signalState = SignalsReact.useSignalState(computed)
	local signalState2 = SignalsReact.useSignalState(computed2)

	React.useEffect(function()
		if signalState2 and id then
			fetchConversationDetailsToSignals(id):catch(function(err)
				Logger:warning(`Failed to fetch call button eligibility for {id}: {tostring(err)}`)
			end)
		end
	end, { id or false, signalState2 })

	return signalState
end

return useIsCallButtonEligible