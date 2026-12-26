local DomLocators = {}

local function coerceToString(item): string -- 1 equivalent call inferred from this helper
	if item == nil then
		return ""
	end
	return tostring(item)
end

function DomLocators.sanitizeSegment(item)
	local result = coerceToString(item) -- inferred equivalent call
	result = result:gsub("%s+", "_")

	result = result:gsub("[^%w_]", "")
	return result
end

function DomLocators.build(items): string
	local list = {}
	for _, item in items do
		local result = DomLocators.sanitizeSegment(item)
		if result ~= "" then
			table.insert(list, result)
		end
	end
	return table.concat(list, "-")
end

function DomLocators.chatLandingTopBarIconButton(p: string)
	return DomLocators.build({
		"chat",
		"chatLanding",
		"topBar",
		"button",
		p,
	})
end

function DomLocators.appChatLoadingOverlayBackButton()
	return DomLocators.build({
		"chat",
		"loadingOverlay",
		"button",
		"back",
	})
end

function DomLocators.chatLandingConversationListHeader(p: string)
	return DomLocators.build({
		"chat",
		"chatLanding",
		"conversationList",
		"conversationListHeader",
		p,
	})
end

function DomLocators.chatLandingConversationEntry(entry: string)
	return DomLocators.build({
		"chat",
		"chatLanding",
		"conversationList",
		"conversationEntry",
		entry,
	})
end

function DomLocators.chatLandingConversationEntrySquadButton(p: string)
	return DomLocators.build({
		"chat",
		"chatLanding",
		"conversationList",
		"conversationEntry",
		"button",
		`squad_{p}`,
	})
end

function DomLocators.chatDetailsTopBarActionButton(p: string)
	return DomLocators.build({
		"chat",
		"chatDetails",
		"topBar",
		"button",
		p,
	})
end

function DomLocators.chatDetailsListActionButton(p: string)
	return DomLocators.build({
		"chat",
		"chatDetails",
		"detailsList",
		"button",
		p,
	})
end

function DomLocators.chatDetailsParticipantMoreButton(p: string)
	return DomLocators.build({
		"chat",
		"chatDetails",
		"detailsList",
		"participantList",
		"participantEntry",
		"button",
		`{p}_moreDetails`,
	})
end

function DomLocators.chatConversationTopBarButton(p: string)
	return DomLocators.build({
		"chat",
		"chatConversation",
		"topBar",
		"button",
		p,
	})
end

function DomLocators.chatConversationSystemMessageCard(list)
	return DomLocators.build({
		"chat",
		"chatConversation",
		"messageList",
		"systemMessageCard",
		if type(list) == "table" then table.concat(list, "_") else list,
	})
end

function DomLocators.chatConversationSystemMessage(message: string)
	return DomLocators.build({
		"chat",
		"chatConversation",
		"messageList",
		"systemMessageText",
		message,
	})
end

function DomLocators.selectChatMembersUserCellWithCheckbox(p: string, flag: boolean)
	return DomLocators.build({
		"chat",
		"selectChatMembers",
		"friendsList",
		"userCellWithCheckbox",
		"checkbox",
		`{p}_{flag and "checked" or "unchecked"}`,
	})
end

function DomLocators.selectChatMembersSearchInput(p: string?)
	return DomLocators.build({
		"chat",
		"selectChatMembers",
		"searchBar",
		"textInput",
		p,
	})
end

function DomLocators.selectChatMembersTopBarActionButton(p: string)
	return DomLocators.build({
		"chat",
		"selectChatMembers",
		"topBar",
		"button",
		p,
	})
end

return DomLocators