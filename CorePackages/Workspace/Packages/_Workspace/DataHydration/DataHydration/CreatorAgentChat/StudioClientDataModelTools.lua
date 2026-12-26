local HttpService = game:GetService("HttpService")

local types = require(script.Parent.types)

local v = {
	name = "search_client_datamodel",
	inputSchema = {
		type = "object",
		properties = {
			path = { type = "string" },
			instance_type = { type = "string" },
			keywords = { type = "string" },
			max_depth = { type = "integer" },
			head_limit = { type = "integer" },
		},
	},
}

local v2 = {
	name = "inspect_client_instance",
	inputSchema = {
		type = "object",
		properties = {
			path = { type = "string" },
		},
		required = { "path" },
	},
}

local function valueLooksLikeToolName(text, p: string): boolean -- 4 equivalent calls inferred from this helper
	return typeof(text) == "string" and string.lower(text) == p
end

local function toolCallLooksLikeRequest(toolCall, p: string)
	if valueLooksLikeToolName(toolCall.kind, p) or valueLooksLikeToolName(toolCall.title, p) then -- inferred equivalent call
		return true
	end

	local rawInput = toolCall.rawInput
	if typeof(rawInput) == "table" then
		return valueLooksLikeToolName(rawInput.name, p) or valueLooksLikeToolName(rawInput.toolName, p) -- inferred equivalent call
	end

	return false
end

local function hasPersistedToolResult(toolCall): boolean
	if toolCall.content == nil then
		return false
	end

	for _, v in toolCall.content do
		if v.type ~= "content" or v.content == nil then
			continue
		end
		local content = v.content
		if content.type ~= "text" or typeof(content.text) ~= "string" then
			continue
		end

		local success, result = pcall(HttpService.JSONDecode, HttpService, content.text)
		if success and typeof(result) == "table" and typeof(result.text) == "string" and result.text ~= "" then
			return true
		end
	end

	return false
end

local function findRequestInTurnState(p, p2: string, dict)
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
			(toolCall.status == nil or toolCall.status == "pending" or toolCall.status == "in_progress")
			and not hasPersistedToolResult(toolCall)
			and toolCallLooksLikeRequest(toolCall, p2)
		then
			return key, toolCall.rawInput, toolCall.turnId, toolCall.referenceId
		end
	end

	return nil, nil, nil, nil
end

local function findSearchRequestInTurnState(a, b)
	return findRequestInTurnState(a, "search_client_datamodel", b)
end

local function findInspectRequestInTurnState(a, b)
	return findRequestInTurnState(a, "inspect_client_instance", b)
end

local function formatResultContent(p)
	local success, result = pcall(HttpService.JSONEncode, HttpService, p)
	if not success then
		return {
			text = HttpService:JSONEncode({
				status = "serialization_failed",
				message = "The client tool result could not be serialized.",
			}),
		}
	end
	if #result > 524288 then
		return {
			text = HttpService:JSONEncode({
				status = "result_too_large",
				message = "The client tool result exceeded the response size limit.",
			}),
		}
	end
	return { text = result }
end

return {
	SEARCH_TOOL_NAME = "search_client_datamodel",
	INSPECT_TOOL_NAME = "inspect_client_instance",
	SEARCH_LOCAL_TOOL_DEFINITION = v,
	INSPECT_LOCAL_TOOL_DEFINITION = v2,
	toolCallLooksLikeRequest = toolCallLooksLikeRequest,
	findSearchRequestInTurnState = findSearchRequestInTurnState,
	findInspectRequestInTurnState = findInspectRequestInTurnState,
	formatResultContent = formatResultContent,
}