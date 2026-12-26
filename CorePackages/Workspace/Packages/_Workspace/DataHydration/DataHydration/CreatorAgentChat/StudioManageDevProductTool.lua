local HttpService = game:GetService("HttpService")

local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local FFlagBuildExperienceRemoveDevProductPriceCap = require(parent.SharedFlags).FFlagBuildExperienceRemoveDevProductPriceCap
local types = require(script.Parent.types)
local FFlagCreatorAgentChatMonetizationToolHelpers = require(script.Parent.FFlagCreatorAgentChatMonetizationToolHelpers)

local monetizationClientTool =
	if FFlagCreatorAgentChatMonetizationToolHelpers then require(script.Parent.monetizationClientTool) else nil

local actionSet = {
	create = true,
	list = true,
	update = true,
	activate = true,
	deactivate = true,
}

local v = {
	name = "manage_developer_product",
	inputSchema = {
		type = "object",
		additionalProperties = false,
		required = { "action" },
		properties = {
			action = { type = "string", enum = { "create", "list", "update", "activate", "deactivate" } },
			name = { type = "string" },
			description = { type = "string" },
			priceInRobux = {
				type = "integer",
				minimum = 1,
				maximum = if FFlagBuildExperienceRemoveDevProductPriceCap then nil else 100,
			},
			productId = { type = "integer" },
			imageAssetId = { type = "integer", minimum = 1 },
		},
	},
}

local function valueLooksLikeToolName(text): boolean -- 4 equivalent calls inferred from this helper
	return typeof(text) == "string" and string.lower(text) == "manage_developer_product"
end

local function toolCallLooksLikeRequest(toolCall)
	if FFlagCreatorAgentChatMonetizationToolHelpers then
		return monetizationClientTool.toolCallLooksLikeRequest(toolCall, "manage_developer_product")
	elseif valueLooksLikeToolName(toolCall.kind) or valueLooksLikeToolName(toolCall.title) then -- inferred equivalent call
		return true
	end

	local rawInput = toolCall.rawInput
	if typeof(rawInput) == "table" then
		return valueLooksLikeToolName(rawInput.name) or valueLooksLikeToolName(rawInput.toolName) -- inferred equivalent call
	end

	return false
end

local function parseInteger(value): number? -- 3 equivalent calls inferred from this helper
	local number = tonumber(value)
	if number == nil or number % 1 ~= 0 then
		return nil
	end
	return number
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

local function findManageDevProductRequestInTurnState(player, dict)
	if FFlagCreatorAgentChatMonetizationToolHelpers then
		return monetizationClientTool.findRequestInTurnState(player, "manage_developer_product", dict)
	end

	local keys = {}
	for key in player.toolCalls do
		table.insert(keys, key)
	end
	table.sort(keys)

	for _, key in keys do
		if dict and dict[key] then
			continue
		end
		local toolCall = player.toolCalls[key]
		if
			(toolCall.status == nil or toolCall.status == "pending" or toolCall.status == "in_progress")
			and not hasPersistedToolResult(toolCall)
			and toolCallLooksLikeRequest(toolCall)
		then
			return key, toolCall.rawInput, toolCall.turnId, toolCall.referenceId
		end
	end

	return nil, nil, nil, nil
end

local function parseManageDevProductInput(data)
	if typeof(data) ~= "table" then
		return nil
	end

	local action = data.action
	if typeof(action) ~= "string" then
		return nil
	end
	local action2 = string.lower(action)
	if not actionSet[action2] then
		return nil
	end

	local v = { action = action2 }
	if typeof(data.name) == "string" then
		v.name = data.name
	end
	if typeof(data.description) == "string" then
		v.description = data.description
	end
	if data.priceInRobux ~= nil then
		local priceInRobux = parseInteger(data.priceInRobux) -- inferred equivalent call
		if
			priceInRobux == nil
			or priceInRobux < 1
			or not FFlagBuildExperienceRemoveDevProductPriceCap and priceInRobux > 100
		then
			return nil
		end
		v.priceInRobux = priceInRobux
	end
	local productId = parseInteger(data.productId) -- inferred equivalent call
	if productId ~= nil then
		v.productId = productId
	end
	if data.imageAssetId ~= nil then
		local imageAssetId = parseInteger(data.imageAssetId) -- inferred equivalent call
		if imageAssetId == nil or imageAssetId < 1 or action2 ~= "create" then
			return nil
		end
		v.imageAssetId = imageAssetId
	end

	if action2 == "create" then
		if v.name == nil or v.name == "" or v.priceInRobux == nil then
			return nil
		end
	elseif action2 == "update" then
		if v.productId == nil or v.name == nil and v.description == nil and v.priceInRobux == nil then
			return nil
		end
	elseif (action2 == "activate" or action2 == "deactivate") and v.productId == nil then
		return nil
	end

	return v
end

local function getActionKind(kind: string)
	if FFlagCreatorAgentChatMonetizationToolHelpers then
		return monetizationClientTool.getActionKind(kind)
	end

	return kind == "list" and "read" or "mutation"
end

local function formatResultContent(p)
	if FFlagCreatorAgentChatMonetizationToolHelpers then
		return monetizationClientTool.formatResultContent(p)
	end

	local action
	if typeof(p) == "table" and typeof(p.action) == "string" then
		action = p.action
	else
		action = "unknown"
	end

	local success, result = pcall(HttpService.JSONEncode, HttpService, p)
	if not success then
		return {
			text = HttpService:JSONEncode({
				status = "error",
				action = action,
				detailCode = "result_serialization_failed",
				message = "The client tool result could not be serialized.",
			}),
		}, true
	end

	if #result > 524288 then
		return {
			text = HttpService:JSONEncode({
				status = "error",
				action = action,
				detailCode = "result_too_large",
				message = "The client tool result exceeded the response size limit.",
			}),
		}, true
	end

	return { text = result }, false
end

local function formatRejectionContent(action: string, feedbackText: string?)
	if FFlagCreatorAgentChatMonetizationToolHelpers then
		return monetizationClientTool.formatRejectionContent(action, feedbackText)
	end

	return {
		text = HttpService:JSONEncode({
			status = "cancelled",
			action = action,
			accepted = false,
			message = "The creator declined the change.",
			feedbackText = feedbackText,
		}),
	}
end

return {
	TOOL_NAME = "manage_developer_product",
	LOCAL_TOOL_DEFINITION = v,
	toolCallLooksLikeRequest = toolCallLooksLikeRequest,
	findManageDevProductRequestInTurnState = findManageDevProductRequestInTurnState,
	parseManageDevProductInput = parseManageDevProductInput,
	getActionKind = getActionKind,
	formatResultContent = formatResultContent,
	formatRejectionContent = formatRejectionContent,
}