local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local React = require(parent.React)

local ConversationRecipient = require(script.Parent.Kinds.ConversationRecipient)
local GetExternalChatMessageSenderStore = require(parent.AppChat.GetExternalChatMessageSenderStore)
local LuauPolyfill = require(parent.LuauPolyfill)
local RecipientKind = require(script.Parent.Kinds.RecipientKind)
local Signals = require(parent.Signals)
local UserRecipient = require(script.Parent.Kinds.UserRecipient)

local kinds = table.freeze({
	conversation = ConversationRecipient.kind,
	user = UserRecipient.kind,
})

local v = table.freeze({})

local function getKind(p) -- 4 equivalent calls inferred from this helper
	return kinds[p.kind]
end

local function useEligibleRecipients(data)
	local recipients = React.useMemo(function()
		local result = {}
		for _, recipient in data.recipients do
			local list = result[recipient.kind] or {}
			table.insert(list, recipient)
			result[recipient.kind] = list
		end
		return result
	end, { data.recipients })

	local function getKindProps(key: string) -- 2 equivalent calls inferred from this helper
		return {
			recipients = recipients[key] or v,
			isActive = data.isActive,
			isGroupChatEnabled = data.isGroupChatEnabled,
			maxCount = data.maxCount,
		}
	end

	local conversation = kinds.conversation.useEligibility(getKindProps("conversation")) -- inferred equivalent call
	local user = kinds.user.useEligibility(getKindProps("user")) -- inferred equivalent call

	local function getEligibleRecipients()
		local byKind = {
			conversation = conversation,
			user = user,
		}
		local flag = not data.isActive
		for k, v in byKind do
			if recipients[k] and v.isLoading then
				flag = true
			end
		end
		if flag then
			return { recipients = {}, isLoading = true }
		end

		local recipients2 = {}
		for _, recipient in data.recipients do
			if byKind[recipient.kind].isEligible(recipient) then
				table.insert(recipients2, recipient)
				if #recipients2 >= data.maxCount then
					break
				end
			end
		end
		return { recipients = recipients2, isLoading = false }
	end

	return React.useMemo(getEligibleRecipients, {
		conversation,
		data.isActive,
		data.maxCount,
		data.recipients,
		recipients,
		user,
	})
end

local function canSend(p, p2)
	return getKind(p2).canSend(p, p2) -- inferred equivalent call
end

local function send(p, p2, p3: string)
	return getKind(p2).send(p, p2, p3) -- inferred equivalent call
end

local function getName(p, p2)
	return getKind(p).getName(p, p2) -- inferred equivalent call
end

local function getParticipantIds(p, p2: string)
	return getKind(p).getParticipantIds(p, p2) -- inferred equivalent call
end

return {
	canSend = canSend,
	fromConversation = ConversationRecipient.create,
	fromUserId = UserRecipient.create,
	getName = getName,
	getParticipantIds = getParticipantIds,
	send = send,
	useEligibleRecipients = useEligibleRecipients,
}