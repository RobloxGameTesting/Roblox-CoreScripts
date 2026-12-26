local HttpService = game:GetService("HttpService")
local types = require(script.Parent.types)

local v = {
	name = "ask_for_logs",
	inputSchema = {
		type = "object",
		properties = {
			reason = { type = "string" },
		},
	},
}

local function valueLooksLikeToolName(text): boolean -- 4 equivalent calls inferred from this helper
	return typeof(text) == "string" and string.lower(text) == "ask_for_logs"
end

local function toolCallLooksLikeClientLogsRequest(toolCall) -- 1 equivalent call inferred from this helper
	if valueLooksLikeToolName(toolCall.kind) or valueLooksLikeToolName(toolCall.title) then -- inferred equivalent call
		return true
	end

	local rawInput = toolCall.rawInput
	if typeof(rawInput) == "table" then
		return valueLooksLikeToolName(rawInput.name) or valueLooksLikeToolName(rawInput.toolName) -- inferred equivalent call
	end

	return false
end

local function decodePersistedToolResultText(text: string) -- 1 equivalent call inferred from this helper
	local success, result = pcall(HttpService.JSONDecode, HttpService, text)
	if not success or typeof(result) ~= "table" then
		return nil
	end

	return if typeof(result.text) == "string" then result.text else nil
end

local function getPersistedToolResultText(toolCall): string?
	if toolCall.content == nil then
		return nil
	end

	local persistedToolResultTexts = {}
	for _, v in toolCall.content do
		if v.type ~= "content" or v.content == nil then
			continue
		end
		local content = v.content
		if content.type ~= "text" or typeof(content.text) ~= "string" then
			continue
		end
		local persistedToolResultText = decodePersistedToolResultText(content.text) -- inferred equivalent call
		if persistedToolResultText ~= nil and persistedToolResultText ~= "" then
			table.insert(persistedToolResultTexts, persistedToolResultText)
		end
	end

	return if #persistedToolResultTexts > 0 then table.concat(persistedToolResultTexts) else nil
end

local function findClientLogsRequestInTurnState(p, dict)
	local keys = {}
	for key in p.toolCalls do
		table.insert(keys, key)
	end
	table.sort(keys)

	for _, key in keys do
		if dict and dict[key] then
			continue
		end
		local toolCall = p.toolCalls[key]
		if
			toolCall.status ~= "completed"
			and toolCall.status ~= "failed"
			and toolCall.status ~= "cancelled"
			and getPersistedToolResultText(toolCall) == nil
			and toolCallLooksLikeClientLogsRequest(toolCall) -- inferred equivalent call
		then
			return key, toolCall.rawInput, toolCall.turnId, toolCall.referenceId
		end
	end

	return nil, nil, nil, nil
end

local function formatLogsContent(clientLogs, serverLogs)
	return {
		text = HttpService:JSONEncode({
			status = "ok",
			clientLogs = clientLogs,
			serverLogs = serverLogs,
		}),
	}
end

local function formatNotInGameContent()
	return {
		text = HttpService:JSONEncode({
			status = "not_in_game",
			message = "The user is not in the game.",
		}),
	}
end

local function formatStaleLogsContent()
	return {
		text = HttpService:JSONEncode({
			status = "stale",
			message = "The available logs are from an older saved version. Playtest the latest version first.",
		}),
	}
end

return {
	TOOL_NAME = "ask_for_logs",
	LOCAL_TOOL_DEFINITION = v,
	NOT_IN_GAME_MESSAGE = "The user is not in the game.",
	STALE_LOGS_MESSAGE = "The available logs are from an older saved version. Playtest the latest version first.",
	toolCallLooksLikeClientLogsRequest = toolCallLooksLikeClientLogsRequest,
	findClientLogsRequestInTurnState = findClientLogsRequestInTurnState,
	formatLogsContent = formatLogsContent,
	formatNotInGameContent = formatNotInGameContent,
	formatStaleLogsContent = formatStaleLogsContent,
}