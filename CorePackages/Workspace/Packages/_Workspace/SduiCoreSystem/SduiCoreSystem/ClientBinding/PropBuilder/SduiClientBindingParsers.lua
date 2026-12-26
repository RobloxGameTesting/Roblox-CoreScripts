local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local Signals = require(parent.Signals)
local Foundation = require(parent.Foundation)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local InputHandlers = require(parent.InputHandlers)

local getSduiTokensStore = require(SduiCoreSystem.ClientBinding.getSduiTokensStore)
local ProtoVariableMapper = require(SduiCoreSystem.ClientBinding.ProtoVariableMapper)
local splitDottedPath = require(SduiCoreSystem.ClientBinding.splitDottedPath)
local parsePymkItems = require(SduiCoreSystem.ClientBinding.PropBuilder.parsePymkItems)
local FFlagSduiPropParsersShouldHandleTokens = require(parent.SharedFlags).FFlagSduiPropParsersShouldHandleTokens
local FFlagSduiUnwrapStructPropEnvelope = require(parent.SharedFlags).FFlagSduiUnwrapStructPropEnvelope

local function applyTokenScaling(p: number, tokens) -- 5 equivalent calls inferred from this helper
	local scale = tokens and tokens.Config.UI.Scale or 1
	return p * scale
end

local function resolveTokenValueToNumber(tokens, text: string)
	local flag = string.sub(text, 1, 1) == "-"
	local text2 = if flag then string.sub(text, 2) else text

	local currentTokens = tokens
	local keys = splitDottedPath(text2)
	local len = #keys
	for k, key in keys do
		local currentToken = currentTokens[key]
		if k ~= len and typeof(currentToken) ~= "table" then
			error(`Token path {text2} invalid`)
		end
		currentTokens = currentTokens[key]
	end

	if typeof(currentTokens) ~= "number" then
		error(`Token path {text2} did not resolve to a number: {text}`)
	end

	return if flag then currentTokens * -1 else currentTokens
end

local function getTokenOrNumber(part, p, flag: boolean, p2: string)
	local number = tonumber(part)
	if number then
		if flag then
			return applyTokenScaling(number, getSduiTokensStore().getTokens(p, p2)) -- inferred equivalent call
		end

		return number
	end
	if typeof(part) == "string" then
		local success, result = pcall(function()
			return resolveTokenValueToNumber(getSduiTokensStore().getTokens(p, p2), part)
		end)
		if success and result then
			return result
		end
		error(if typeof(result) == "string" then result else nil)
	else
		error("Expected number or token string, got " .. typeof(part))
	end
end

local parseUDim = if FFlagSduiPropParsersShouldHandleTokens
	then function(text: string, p, flag: boolean)
		local success, result = pcall(function()
			local parts = string.split(text, ",")
			if #parts == 4 then
				local tokenOrNumber = getTokenOrNumber(parts[2], p, flag, "parseUDim2")
				local tokenOrNumber2 = getTokenOrNumber(parts[4], p, flag, "parseUDim2")
				return UDim2.new(tonumber(parts[1]) or 0, tokenOrNumber, tonumber(parts[3]) or 0, tokenOrNumber2)
			end
			error("Not enough components in string to parse UDim2")
		end)

		if success and result then
			return result
		end
		error(if typeof(result) == "string" then result else nil)
	end
	else function(text: string, p, flag: boolean)
		local success, result = pcall(function()
			local parts = string.split(text, ",")
			if #parts == 4 then
				local xOffset = tonumber(parts[2]) or 0
				local yOffset = tonumber(parts[4]) or 0
				if flag then
					local tokens = getSduiTokensStore().getTokens(p, "parseUDim2")
					xOffset = applyTokenScaling(xOffset, tokens) -- inferred equivalent call
					yOffset = applyTokenScaling(yOffset, tokens) -- inferred equivalent call
				end
				return UDim2.new(tonumber(parts[1]) or 0, xOffset, tonumber(parts[3]) or 0, yOffset)
			end
			error("Not enough components in string to parse UDim2")
		end)

		if success and result then
			return result
		end
		error(if typeof(result) == "string" then result else nil)
	end

local parseUDim2 = if FFlagSduiPropParsersShouldHandleTokens
	then function(text: string, p, flag: boolean)
		local success, result = pcall(function()
			local parts = string.split(text, ",")
			if #parts == 2 then
				local tokenOrNumber = getTokenOrNumber(parts[2], p, flag, "parseUDim")
				return UDim.new(tonumber(parts[1]) or 0, tokenOrNumber)
			end
			error("Not enough components in string to parse UDim")
		end)

		if success and result then
			return result
		end
		error(if typeof(result) == "string" then result else nil)
	end
	else function(text: string, p, flag: boolean)
		local success, result = pcall(function()
			local parts = string.split(text, ",")
			if #parts == 2 then
				local offset = tonumber(parts[2]) or 0

				if flag then
					offset = applyTokenScaling(offset, getSduiTokensStore().getTokens(p, "parseUDim2")) -- inferred equivalent call
				end

				return UDim.new(tonumber(parts[1]) or 0, offset)
			end
			error("Not enough components in string to parse UDim")
		end)

		if success and result then
			return result
		end
		error(if typeof(result) == "string" then result else nil)
	end

local function parseNumber(p, p2, flag: boolean)
	local success, result = pcall(function()
		return tonumber(p)
	end)
	if success and result then
		if flag then
			return applyTokenScaling(result, getSduiTokensStore().getTokens(p2, "parseUDim2")) -- inferred equivalent call
		end

		return result
	end
	error(if typeof(result) == "string" then result else nil)
end

local function parseUiScaledNumber(a, b)
	return parseNumber(a, b, true)
end

local function parseUiScaledUDim(value: string, offset)
	return parseUDim2(value, offset, true)
end

local function parseUiScaledUDim2(value: string, p)
	return parseUDim(value, p, true)
end

local unwrapStruct

local function isStructEnvelope(items)
	local fields = items.fields
	if typeof(fields) ~= "table" then
		return false
	end
	for k in items do
		if k ~= "fields" then
			return false
		end
	end
	local flag = false
	for _, field in fields do
		if typeof(field) ~= "table" then
			return false
		end
		if typeof(field.kind) == "table" and typeof(field.kind.type) == "string" then
			flag = true
		end
	end
	return flag or next(fields) == nil
end

local function parseStruct(items)
	if typeof(items) ~= "table" then
		return items
	end
	if FFlagSduiUnwrapStructPropEnvelope and isStructEnvelope(items) then
		return unwrapStruct(items)
	end
	local mapPropName = ProtoVariableMapper.mapPropName
	local result = {}
	for k, item in items do
		local key = if typeof(k) == "string" then mapPropName(k) else k
		result[key] = if typeof(item) == "table" then parseStruct(item) else item
	end
	return result
end

local unwrapStructValue

local function unwrapStructList(value)
	local unwrappedStructValues = {}
	local values = if typeof(value) == "table" then value.values else nil
	if typeof(values) ~= "table" then
		return unwrappedStructValues
	end
	for k, value2 in values do
		unwrappedStructValues[k] = unwrapStructValue(value2)
	end
	return unwrappedStructValues
end

function unwrapStructValue(items)
	if typeof(items) ~= "table" then
		return items
	end

	local kind = items.kind
	if typeof(kind) ~= "table" or typeof(kind.type) ~= "string" then
		return parseStruct(items)
	end

	if kind.type == "null_value" then
		return nil
	elseif kind.type == "struct_value" then
		return parseStruct(kind.value)
	elseif kind.type == "list_value" then
		return unwrapStructList(kind.value)
	end

	return kind.value
end

function unwrapStruct(items)
	local mapPropName = ProtoVariableMapper.mapPropName
	local unwrappedStructValues = {}
	for k, field in items.fields do
		local key = if typeof(k) == "string" then mapPropName(k) else k
		unwrappedStructValues[key] = unwrapStructValue(field)
	end
	return unwrappedStructValues
end

local function parseArrayOfStruct(items)
	if typeof(items) ~= "table" then
		return items
	end
	local structs = {}
	for k, item in items do
		structs[k] = parseStruct(item)
	end
	return structs
end

local function parseToString(p): string?
	if p == nil then
		return nil
	end
	return tostring(p)
end

local function parseStringArray(p)
	if typeof(p) ~= "table" then
		return nil
	end
	return p.items or p
end

local function parseColor3(color)
	if typeof(color) == "Color3" then
		return color
	end
	if typeof(color) == "string" then
		local success, result = pcall(function()
			return Color3.fromHex(color)
		end)
		if success then
			return result
		end
		return nil
	end
	if typeof(color) == "table" and typeof(color.Color3) == "Color3" then
		return color.Color3
	end
	error(`Could not resolve Color3 from input: {color}`)
end

local config = {
	startColor = Color3.new(0, 0, 0),
	endColor = Color3.new(0, 0, 0),
	startOpacity = 0,
	endOpacity = 1,
	degree = 270,
}

local function parseGradient(items)
	local struct = parseStruct(items)
	if typeof(struct) ~= "table" then
		error(`Could not resolve gradient from input: {items}`)
	end

	local startColor = if struct.startColor == nil then config.startColor else parseColor3(struct.startColor)
	local endColor = if struct.endColor == nil then config.endColor else parseColor3(struct.endColor)
	if startColor == nil or endColor == nil then
		error(`Could not resolve gradient colors from input: {items}`)
	end
	if struct.startOpacity ~= nil and typeof(struct.startOpacity) ~= "number" then
		error(`Could not resolve gradient startOpacity from input: {items}`)
	end
	if struct.endOpacity ~= nil and typeof(struct.endOpacity) ~= "number" then
		error(`Could not resolve gradient endOpacity from input: {items}`)
	end
	if struct.degree ~= nil and typeof(struct.degree) ~= "number" then
		error(`Could not resolve gradient degree from input: {items}`)
	end

	return {
		startColor = startColor,
		endColor = endColor,
		startOpacity = if struct.startOpacity == nil then config.startOpacity else struct.startOpacity,
		endOpacity = if struct.endOpacity == nil then config.endOpacity else struct.endOpacity,
		degree = if struct.degree == nil then config.degree else struct.degree,
	}
end

local function parseColorPropLegacy(value)
	if typeof(value) == "string" then
		return Color3.fromHex(value)
	end

	return value
end

local function parseFocusNavActions(p)
	if typeof(p) ~= "table" then
		return nil
	end

	local keys = {}
	if typeof(p.keys) == "table" then
		for key, key2 in p.keys do
			if typeof(key2) == "EnumItem" and typeof(key) == "string" then
				keys[key2] = key
			end
		end
	end

	local events = {}
	if typeof(p.events) == "table" then
		for k, event in p.events do
			if typeof(k) == "string" and typeof(event) == "function" then
				events[k] = { handler = InputHandlers.onRelease(event) }
			end
		end
	end

	return { keys = keys, events = events }
end

return {
	parseUDim = parseUDim2,
	parseUDim2 = parseUDim,
	parseNumber = parseNumber,
	applyTokenScaling = applyTokenScaling,
	parseUiScaledNumber = parseUiScaledNumber,
	parseUiScaledUDim = parseUiScaledUDim,
	parseUiScaledUDim2 = parseUiScaledUDim2,
	parseStruct = parseStruct,
	parseArrayOfStruct = parseArrayOfStruct,
	parsePymkItems = parsePymkItems,
	parseStringArray = parseStringArray,
	parseToString = parseToString,
	parseColor3 = parseColor3,
	parseGradient = parseGradient,
	parseColorPropLegacy = parseColorPropLegacy,
	parseFocusNavActions = parseFocusNavActions,
}