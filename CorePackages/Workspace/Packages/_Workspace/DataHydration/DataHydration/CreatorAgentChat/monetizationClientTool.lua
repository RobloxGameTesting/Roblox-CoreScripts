local HttpService = game:GetService("HttpService")

local types = require(script.Parent.types)

local function valueIs(text, p: string): boolean -- 4 equivalent calls inferred from this helper
	return typeof(text) == "string" and string.lower(text) == p
end

local function toolCallLooksLikeRequest(toolCall, p: string)
	if valueIs(toolCall.kind, p) or valueIs(toolCall.title, p) then -- inferred equivalent call
		return true
	end
	local rawInput = toolCall.rawInput
	if typeof(rawInput) == "table" then
		return valueIs(rawInput.name, p) or valueIs(rawInput.toolName, p) -- inferred equivalent call
	end
	return false
end

local function hasPersistedToolResult(toolCall): boolean
	if toolCall.content == nil then
		return false
	end
	for _, v in toolCall.content do
		local content = v.content
		if v.type ~= "content" or content == nil then
			continue
		end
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

local function parseInteger(value): number? -- 2 equivalent calls inferred from this helper
	local number = tonumber(value)
	if number == nil or number % 1 ~= 0 then
		return nil
	end
	return number
end

local function parsePositiveSafeInteger(value)
	local integer = parseInteger(value) -- inferred equivalent call
	if integer == nil or integer < 1 or integer > 9007199254740991 then
		return nil
	end
	return integer
end

local function parsePrice(p, p2: number, p3: number)
	if p == nil then
		return nil, nil
	end
	local integer = parseInteger(p) -- inferred equivalent call
	if integer == nil or integer < p2 or integer > p3 then
		return nil, ("priceInRobux must be a whole number from %.0f through %.0f."):format(p2, p3)
	end
	return integer, nil
end

local function parseAction(p, texts)
	if typeof(p) ~= "table" or typeof(p.action) ~= "string" then
		return nil, "An action is required."
	end

	local action = string.lower(p.action)
	for _, text in texts do
		if string.lower(text) == action then
			return text, nil
		end
	end
	return nil, ("Unsupported action '%s'."):format(p.action)
end

local function checkStringFields(dict, items): string?
	for _, item in items do
		if dict[item] ~= nil and typeof(dict[item]) ~= "string" then
			return ("%s must be a string."):format(item)
		end
	end
	return nil
end

local function createRequestFinder(p: string)
	return function(a, b)
		return findRequestInTurnState(a, p, b)
	end
end

local function parseCreateAndGoLive(p, kind: string): (boolean?, string?)
	if p == nil then
		return nil, nil
	end
	if kind ~= "create" or typeof(p) ~= "boolean" then
		return nil, "createAndGoLive must be a boolean on create."
	end
	return if p then true else nil, nil
end

local function formatResultContent(p)
	local action
	if typeof(p) == "table" and typeof(p.action) == "string" then
		action = p.action
	else
		action = "unknown"
	end

	local kind = if typeof(p) == "table" and typeof(p.kind) == "string" then p.kind else nil
	local success, result = pcall(HttpService.JSONEncode, HttpService, p)
	local v, v2

	if not success or #result > 524288 then
		v = {
			text = HttpService:JSONEncode({
				status = "error",
				kind = kind,
				action = action,
				detailCode = success and "result_too_large" or "result_serialization_failed",
				message = success and "The client tool result exceeded the response size limit."
					or "The client tool result could not be serialized.",
			}),
		}

		v2 = true
	else
		v = { text = result }
		v2 = false
	end

	return v, v2
end

local function formatRejectionContent(action: string, feedbackText: string?, kind: string?)
	return {
		text = HttpService:JSONEncode({
			status = "cancelled",
			kind = kind,
			action = action,
			accepted = false,
			message = "The creator declined the change.",
			feedbackText = feedbackText,
		}),
	}
end

local function getActionKind(kind: string): string
	return kind == "list" and "read" or "mutation"
end

return {
	MAXIMUM_SAFE_INTEGER = 9007199254740991,
	toolCallLooksLikeRequest = toolCallLooksLikeRequest,
	findRequestInTurnState = findRequestInTurnState,
	parsePositiveSafeInteger = parsePositiveSafeInteger,
	parsePrice = parsePrice,
	parseCreateAndGoLive = parseCreateAndGoLive,
	parseAction = parseAction,
	checkStringFields = checkStringFields,
	createRequestFinder = createRequestFinder,
	formatResultContent = formatResultContent,
	formatRejectionContent = formatRejectionContent,
	getActionKind = getActionKind,
}