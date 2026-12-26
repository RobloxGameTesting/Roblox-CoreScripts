local HttpService = game:GetService("HttpService")

local Debug = require(script.Parent.debug)
local types = require(script.Parent.types)

local texts = {
	"studio_save_and_publish",
	"cas_save_and_publish",
	"save_and_publish",
}

local set = {}
for _, text in texts do
	local text2 = string.gsub(text, "[_%-%s]", "")
	set[string.lower(text2)] = true
end

local set2 = {
	save_and_publish = true,
	cas_save_and_publish = true,
	studio_save_and_publish = true,
}

local function normalizeToolIdentifier(text: string): string -- 1 equivalent call inferred from this helper
	local text2 = string.gsub(text, "[_%-%s]", "")
	return string.lower(text2)
end

local function identifierMatchesPublish(value: string): boolean -- 1 equivalent call inferred from this helper
	local toolIdentifier = normalizeToolIdentifier(value) -- inferred equivalent call
	if set[toolIdentifier] then
		return true
	end
	return string.find(toolIdentifier, "publishplace", 1, true) ~= nil
end

local function valueLooksLikePublishTool(value) -- 3 equivalent calls inferred from this helper
	return typeof(value) == "string" and value ~= "" and identifierMatchesPublish(value) -- inferred equivalent call
end

local function isSaveAndPublishValue(text): boolean -- 3 equivalent calls inferred from this helper
	if typeof(text) ~= "string" then
		return false
	end
	return set2[string.lower(text)] == true
end

local function toolCallMatchesPublishPlace(toolCall): boolean
	if valueLooksLikePublishTool(toolCall.kind) or valueLooksLikePublishTool(toolCall.title) then -- inferred equivalent call
		return true
	end

	local rawInput = toolCall.rawInput
	if typeof(rawInput) ~= "table" then
		return false
	end

	for _, key in { "tool", "name", "action", "command", "toolName" } do
		if valueLooksLikePublishTool(rawInput[key]) then -- inferred equivalent call
			return true
		end
	end

	return false
end

local function isSaveAndPublishToolCall(toolCall): boolean
	if isSaveAndPublishValue(toolCall.title) or isSaveAndPublishValue(toolCall.kind) then -- inferred equivalent call
		return true
	end

	local rawInput = toolCall.rawInput
	if typeof(rawInput) ~= "table" then
		return false
	end
	for _, key in { "tool", "name", "action", "command", "toolName" } do
		if isSaveAndPublishValue(rawInput[key]) then -- inferred equivalent call
			return true
		end
	end
	return false
end

local function includesPublishPlaceTool(p): boolean
	for _, toolCall in p.toolCalls do
		if toolCall.status ~= "failed" and toolCallMatchesPublishPlace(toolCall) then
			return true
		end
	end
	return false
end

local function parsePublishedVersionNumber(text: string): number? -- 1 equivalent call inferred from this helper
	local result = string.match(text, "^%s*Saved as version%s+(%d+)%s*%.?%s*$")
	if result == nil then
		return nil
	end
	return tonumber(result)
end

local keys = { "version", "versionNumber", "publishedVersionNumber" }
local set3 = { failed = true, failure = true, error = true }

local function decodeJson(value: string) -- 1 equivalent call inferred from this helper
	local success, result = pcall(HttpService.JSONDecode, HttpService, value)
	if not success or typeof(result) ~= "table" then
		return nil
	end
	return result
end

local function readVersionField(p): number?
	if typeof(p) ~= "table" then
		return nil
	end
	if typeof(p.status) == "string" and set3[string.lower(p.status)] then
		return nil
	end
	for _, key in keys do
		local entry = p[key]
		local v = if typeof(entry) == "number" or typeof(entry) == "string" then tonumber(entry) else nil
		if v ~= nil and v >= 1 and v % 1 == 0 then
			return v
		end
	end
	return nil
end

local function getValuePublishedVersionNumber(value, flag: boolean)
	if typeof(value) == "table" then
		return readVersionField(value)
	end
	if typeof(value) ~= "string" then
		return nil
	end
	local json = decodeJson(value) -- inferred equivalent call
	local versionField = readVersionField(json)
	if versionField ~= nil then
		return versionField
	end

	local isString = json ~= nil and json.type == "text" and typeof(json.text) == "string"
	local text = if isString then json.text elseif flag then value else nil
	if text == nil then
		return nil
	end
	return parsePublishedVersionNumber(text) -- inferred equivalent call
end

local function getToolCallPublishedVersionNumber(toolCall, flag: boolean)
	local content = toolCall.content
	if typeof(content) == "table" then
		for _, v in content do
			local v2 = if typeof(v.content) == "table" then v.content else v
			local valuePublishedVersionNumber = getValuePublishedVersionNumber(v2.text, flag) or readVersionField(v2)
			if valuePublishedVersionNumber ~= nil then
				return valuePublishedVersionNumber
			end
		end
	end

	return getValuePublishedVersionNumber(toolCall.rawOutput, flag)
end

local function getLatestSuccessfulResult(p, _)
	if p == nil then
		return nil
	end

	local v
	for toolCallId, toolCall in p.toolCalls do
		if toolCall.status ~= "completed" or not isSaveAndPublishToolCall(toolCall) then
			continue
		end
		local toolCallPublishedVersionNumber = getToolCallPublishedVersionNumber(toolCall, true)
		if toolCallPublishedVersionNumber == nil then
			Debug.log("warn", "completed save_and_publish result is not parseable", {
				toolCallId = toolCall.toolCallId,
				title = toolCall.title,
				status = toolCall.status,
				contentBlockCount = if typeof(toolCall.content) == "table" then #toolCall.content else 0,
				hasRawOutput = toolCall.rawOutput ~= nil,
			})
		else
			v = {
				toolCallId = toolCallId,
				publishedVersionNumber = toolCallPublishedVersionNumber,
				rollbackTargetVersionNumber =
					if toolCallPublishedVersionNumber > 1 then toolCallPublishedVersionNumber - 1 else nil,
			}
		end
	end
	return v
end

return {
	PUBLISH_PLACE_TOOL_IDENTIFIERS = texts,
	includesPublishPlaceTool = includesPublishPlaceTool,
	toolCallMatchesPublishPlace = toolCallMatchesPublishPlace,
	getLatestSuccessfulResult = getLatestSuccessfulResult,
}