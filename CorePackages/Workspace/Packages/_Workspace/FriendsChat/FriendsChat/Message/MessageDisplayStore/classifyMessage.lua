local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local FFlagEnableExperienceInviteCard = require(parent.SharedFlags).FFlagEnableExperienceInviteCard

local function isPartySystemMessage(data): boolean
	local cards = data.cards
	if type(cards) ~= "table" then
		return false
	end
	for _, card in cards do
		if type(card) == "table" and type(card.components) == "table" then
			for _, component in card.components do
				if type(component) == "table" then
					local kind = component.type
					if kind == "group_up" or kind == "scheduled_group_up" then
						return true
					end
				end
			end
		end
	end

	return false
end

local function hasExperienceInviteComponent(data): boolean
	local cards = data.cards
	if type(cards) ~= "table" then
		return false
	end
	for _, card in cards do
		if type(card) == "table" and type(card.components) == "table" then
			for _, component in card.components do
				if type(component) == "table" and component.type == "experience_invite" then
					return true
				end
			end
		end
	end
	return false
end

local function getSystemMessageBody(data) -- 1 equivalent call inferred from this helper
	local cards = data.cards
	local card = if type(cards) == "table" then cards[1] else nil
	if type(card) == "table" and type(card.alt_text) == "string" and card.alt_text ~= "" then
		return card.alt_text
	end
	return data.content or ""
end

local function classifySystemMessage(data)
	return {
		kind = "systemMessage",
		body = getSystemMessageBody(data), -- inferred equivalent call
		variant = isPartySystemMessage(data) and "party"
			or FFlagEnableExperienceInviteCard and hasExperienceInviteComponent(data) and "experienceInvite"
			or "default",
	}
end

local function classifyMessage(data)
	if data.type == "system" or data.sender_user_id == nil then
		return { classifySystemMessage(data) }
	end

	local sender_user_id = data.sender_user_id

	local list = {}

	local replies_to = data.replies_to
	if type(replies_to) == "table" and replies_to.sender_user_id ~= nil then
		table.insert(list, {
			kind = "replyHeader",
			senderUserId = sender_user_id,
			repliedToUserId = replies_to.sender_user_id,
		})
	end

	local status = data.status
	local isModerated = status == "Moderated" or status == "Failed"

	if data.visibility == "hidden" then
		table.insert(list, { kind = "hiddenUser", senderUserId = sender_user_id })
	else
		table.insert(list, {
			kind = "userText",
			senderUserId = sender_user_id,
			body = data.content or "",
			moderated = isModerated,
			messageId = data.id,
		})
	end

	if isModerated then
		table.insert(list, { kind = "moderationNotice" })
	end
	return list
end

return classifyMessage