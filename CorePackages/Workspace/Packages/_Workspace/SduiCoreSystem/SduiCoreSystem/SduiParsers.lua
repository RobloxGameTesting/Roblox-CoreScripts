local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local FoundationImages = require(parent.FoundationImages)
local Images = FoundationImages.Images
local GetImageData = require(parent.RobloxAppAssets).GetImageData
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local InputHandlers = require(parent.InputHandlers)

local executeAction = require(SduiCoreSystem.executeAction)
local SduiActionType = require(SduiCoreSystem.SduiActionType)
local SduiBuilder = require(SduiCoreSystem.SduiBuilder)
local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiBuilderProcessingPhase = SduiBuilderTypes.SduiBuilderProcessingPhase
local SduiComponentType = require(SduiCoreSystem.SduiComponentType)
local SduiConfigTypes = require(SduiCoreSystem.SduiConfigTypes)
local SduiResponsiveHelpers = require(SduiCoreSystem.SduiResponsiveHelpers)
local SduiErrors = require(SduiCoreSystem.SduiErrors)
local SduiErrorType = SduiErrors.SduiErrorType
local getSduiComponentWrapper = require(SduiCoreSystem.getSduiComponentWrapper)
local getSduiActionHandlerRegistry = require(SduiCoreSystem.getSduiActionHandlerRegistry)
local getSduiTokensStore = require(SduiCoreSystem.ClientBinding.getSduiTokensStore)

local SduiContentTypes = require(SduiCoreSystem.SduiContentTypes)
local SduiParseHelpers = require(SduiCoreSystem.SduiParseHelpers)
local SduiFocusNavigationTypes = require(SduiCoreSystem.SduiFocusNavigationTypes)

local function withErrorHandling(callback) -- 19 equivalent calls inferred from this helper
	return function(p, p2, p3, p4)
		local success, result = pcall(function()
			return callback(p, p2, p3, p4)
		end)

		if success then
			return result
		end
		local joined = Cryo.Dictionary.join(
			if typeof(result) == "table" then result elseif typeof(result) == "string" then {
				message = result,
			} else {},
			{
				value = SduiParseHelpers.stringifyValue(p),
			}
		)
		p2.dependencies.logger.reportError(
			SduiErrorType.FailedToParse,
			joined,
			p2.appPage
		)

		if typeof(result) == "table" then
			return result.overrideValue
		end
		return nil
	end
end

local function parseFoundationTokenHelper(value, typeName: string, parserName: string, p)
	local typeName2 = typeof(value)
	if typeName2 == typeName then
		return value
	elseif typeName2 ~= "string" then
		error({
			parserName = parserName,
			message = `Invalid inputType. Expect string. {typeName2}`,
		})
	end

	local tokens = getSduiTokensStore().getTokens(false, p.appPage)

	local parts = value:split(".")
	for _, part in parts do
		if typeof(tokens) == "table" then
			tokens = tokens[part]
		else
			error({
				parserName = parserName,
				message = `Invalid path for token for input {value}`,
			})
		end
		if tokens == nil then
			error({
				parserName = parserName,
				message = `Nil tokens for input {value}`,
			})
		end
	end

	if typeof(tokens) ~= typeName then
		error({
			parserName = parserName,
			message = `Unexpected token type for {value}. {typeof(tokens)} ~= {typeName}`,
		})
	end

	return tokens
end

local function parseNumberToken(value, p, _, _) -- 1 equivalent call inferred from this helper
	return parseFoundationTokenHelper(value, "number", "parseNumberToken", p)
end

local function parseTypographyToken(value, p, _, _)
	return parseFoundationTokenHelper(value, "table", "parseTypographyToken", p)
end

local function parseFontFromTypographyToken(value, p, _, _)
	return parseFoundationTokenHelper(value, "EnumItem", "parseFontFromTypographyToken", p)
end

local function parseColorToken(color, p, _, _) -- 1 equivalent call inferred from this helper
	return parseFoundationTokenHelper(color, "table", "parseColorToken", p)
end

local function parseLuaTableEnumHelper(value, typeName: string, items, items2)
	local typeName2 = typeof(value)

	if typeName2 == typeName and items2[value] then
		return value
	end

	if typeName2 ~= "string" then
		error({
			parserName = "parseLuaTableEnumHelper",
			message = `Invalid input type to parser: {typeName2}. Expected string.`,
		})
	end

	local item = items[value]
	if item ~= nil then
		return item
	end

	local text = ""
	for k in items2 do
		text ..= k .. ", "
	end
	error({
		parserName = "parseLuaTableEnumHelper",
		message = `Failed to parse lua table enum. input: {value} validValues: {text}`,
	})
end

local luaTableEnumParsers = {}

local function makeLuaTableEnumParser(focusNavigationEventNameEnum, p: string) -- 1 equivalent call inferred from this helper
	local set = {}
	for _, item in focusNavigationEventNameEnum do
		set[item] = true
	end
	return function(value, _, _, _)
		return parseLuaTableEnumHelper(value, p, focusNavigationEventNameEnum, set)
	end
end

local function getLuaTableEnumParser(focusNavigationEventNameEnum, p: string) -- 1 equivalent call inferred from this helper
	if luaTableEnumParsers[focusNavigationEventNameEnum] == nil then
		luaTableEnumParsers[focusNavigationEventNameEnum] = makeLuaTableEnumParser(focusNavigationEventNameEnum, p) -- inferred equivalent call
	end
	return luaTableEnumParsers[focusNavigationEventNameEnum]
end

local function parseEngineEnumHelper(value, key)
	local typeName = typeof(value)
	if typeName == "EnumItem" then
		return value
	elseif typeof(value) ~= "string" then
		error({
			parserName = "parseEngineEnumHelper",
			message = `Invalid input type Engine Enum value. Expect string. received {value}`,
		})
	end

	local success, result = pcall(function()
		return key[value]
	end)

	if success then
		return result
	end
	error({
		parserName = "parseEngineEnumHelper",
		message = result,
	})
end

local engineEnumParsers = {}

local function makeEngineEnumParser(keyCode) -- 1 equivalent call inferred from this helper
	return function(value, _, _, _)
		return parseEngineEnumHelper(value, keyCode)
	end
end

local function getEngineEnumParser(keyCode) -- 1 equivalent call inferred from this helper
	if engineEnumParsers[keyCode] == nil then
		engineEnumParsers[keyCode] = makeEngineEnumParser(keyCode) -- inferred equivalent call
	end
	return engineEnumParsers[keyCode]
end

local function parseUDim2(value, _, _, _)
	local typeName = typeof(value)
	if typeName == "UDim2" then
		return value
	end

	local success, result = pcall(function()
		if typeName == "string" then
			local parts = string.split(value, ",")
			if #parts == 4 then
				return UDim2.new(
					tonumber(parts[1]) or 0,
					tonumber(parts[2]) or 0,
					tonumber(parts[3]) or 0,
					tonumber(parts[4]) or 0
				)
			end
			error("Not enough components in string to parse UDim2")
		elseif typeName == "table" then
			if #value == 4 then
				return UDim2.new(
					tonumber(value[1]) or 0,
					tonumber(value[2]) or 0,
					tonumber(value[3]) or 0,
					tonumber(value[4]) or 0
				)
			end
			error("Not enough components in table to parse UDim2")
		else
			error(`Invalid input type for parseUDim2: {typeName}`)
		end
	end)

	if success and result then
		return result
	end
	error({ parserName = "parseUDim2", message = if typeof(result) == "string" then result else nil })
end

local function parseUDim(value, _, _, _)
	local typeName = typeof(value)
	if typeName == "UDim" then
		return value
	end

	local success, result = pcall(function()
		if typeName == "string" then
			local parts = string.split(value, ",")
			if #parts == 2 then
				return UDim.new(tonumber(parts[1]) or 0, tonumber(parts[2]) or 0)
			end
			error("Not enough components in string to parse UDim")
		elseif typeName == "table" then
			if #value == 2 then
				return UDim.new(tonumber(value[1]) or 0, tonumber(value[2]) or 0)
			end
			error("Not enough components in table to parse UDim")
		elseif typeName == "number" then
			return UDim.new(0, value)
		else
			error(`Invalid input type for parseUDim: {typeName}`)
		end
	end)

	if success and result then
		return result
	end
	error({ parserName = "parseUDim", message = if typeof(result) == "string" then result else nil })
end

local function parseColor3(color, p, _, _)
	local typeName = typeof(color)
	if typeName == "Color3" then
		return color
	end

	local success, result = pcall(function()
		if typeName == "string" then
			local success, result = pcall(function()
				return Color3.fromHex(color)
			end)

			if success and result then
				return result
			end

			local success2, result2 = pcall(function()
				return parseColorToken(color, p) -- inferred equivalent call
			end)
			if success2 and typeof(result2) == "table" and result2.Color3 ~= nil then
				return result2.Color3
			end

			error(`Invalid input for Color3: {color}`)
		elseif typeName == "table" then
			return Color3.fromRGB(color.r, color.g, color.b)
		else
			error(`Invalid input type for parseColor3: {typeName}`)
		end
	end)

	if success and result then
		return result
	end
	error({
		parserName = "parseColor3",
		message = if typeof(result) == "string" then result
			elseif typeof(result) == "table" then result.message
			else nil,
	})
end

local black = Color3.new(0, 0, 0)
local v = {
	startColor = black,
	endColor = black,
	startOpacity = 0,
	endOpacity = 1,
	degree = 270,
}

local function isValidGradient(data): boolean
	if typeof(data) ~= "table" then
		return false
	end
	if typeof(data.startColor) ~= "Color3" then
		return false
	end
	if typeof(data.endColor) ~= "Color3" then
		return false
	end
	if typeof(data.startOpacity) ~= "number" then
		return false
	end
	if typeof(data.endOpacity) ~= "number" then
		return false
	end
	if typeof(data.degree) ~= "number" then
		return false
	end
	return true
end

local function parseGradient(value, p, p2, p3)
	local typeName = typeof(value)
	if typeName == "table" then
		if isValidGradient(value) then
			return value
		end
	else
		error({
			parserName = "parseGradient",
			message = `invalid input type for parseGradient: {typeName}`,
		})
	end

	local startColor

	if value.startColor then
		local success
		success, startColor = pcall(function()
			return parseColor3(value.startColor, p, p2, p3)
		end)
		if not success then
			error({
				parserName = "parseGradient",
				message = if typeof(startColor) == "string" then startColor else "failed to parse startColor field",
			})
		end
	else
		startColor = v.startColor
	end

	local endColor

	if value.endColor then
		local success
		success, endColor = pcall(function()
			return parseColor3(value.endColor, p, p2, p3)
		end)
		if not success then
			error({
				parserName = "parseGradient",
				message = if typeof(endColor) == "string" then endColor else "failed to parse endColor field",
			})
		end
	else
		endColor = v.endColor
	end

	local startOpacity
	if typeof(value.startOpacity) == "number" then
		startOpacity = value.startOpacity
	elseif value.startOpacity ~= nil then
		error({
			parserName = "parseGradient",
			message = `invalid input type for startOpacity: {typeof(value.startOpacity)}`,
		})
	end

	local endOpacity
	if typeof(value.endOpacity) == "number" then
		endOpacity = value.endOpacity
	elseif value.endOpacity ~= nil then
		error({
			parserName = "parseGradient",
			message = `invalid input type for endOpacity: {typeof(value.endOpacity)}`,
		})
	end

	local degree
	if typeof(value.degree) == "number" then
		degree = value.degree
	elseif value.degree ~= nil then
		error({
			parserName = "parseGradient",
			message = `invalid input type for degree: {typeof(value.degree)}`,
		})
	end

	return {
		startColor = startColor,
		endColor = endColor,
		startOpacity = startOpacity or v.startOpacity,
		endOpacity = endOpacity or v.endOpacity,
		degree = degree or v.degree,
	}
end

local function isValidImageSet(data): boolean -- 1 equivalent call inferred from this helper
	return typeof(data) == "table"
		and typeof(data.ImageRectOffset) == "Vector2"
		and typeof(data.Image) == "string"
		and typeof(data.ImageRectSize) == "Vector2"
end

local set = {
	truncate_arrows = true,
	squircles = true,
	gradient = true,
	component_assets = true,
	chat_bubble = true,
	icons = true,
}

local function isValidIconString(text: string): boolean -- 1 equivalent call inferred from this helper
	local parts = text:split("/")
	if parts and #parts > 1 and set[parts[1]] then
		return true
	end

	return false
end

local function parseIcon(value, _, _, _)
	local result

	if isValidImageSet(value) then -- inferred equivalent call
		return value
	elseif typeof(value) == "string" then
		local success
		success, result = pcall(function()
			return GetImageData(value) or Images[value]
		end)
		if not success or not result then
			error({
				parserName = "parseIcon",
				message = `No icon found for {value}`,
			})
		end
	end

	if not result then
		error({
			parserName = "parseIcon",
			message = `Bad input for icon: {value}`,
		})
	end

	return result
end

local function isValidActionConfig(event, _): boolean -- 1 equivalent call inferred from this helper
	if typeof(event) == "table" and typeof(event.actionType) == "string" then
		local actionHandlerConfig = getSduiActionHandlerRegistry().getActionHandlerConfig(event.actionType)
		return actionHandlerConfig ~= nil
			and (actionHandlerConfig.handler ~= nil or actionHandlerConfig.telemetryHandler ~= nil)
	end

	return false
end

local function isCallableTable(event): boolean -- 1 equivalent call inferred from this helper
	if typeof(event) == "table" then
		local metatable = getmetatable(event)
		if metatable and type(metatable.__call) == "function" then
			return true
		end
	end
	return false
end

local function parseCallback(event, sduiContext, analyticsContext, _)
	local typeName = typeof(event)
	local v
	if typeName == "function" then
		return event
	elseif isCallableTable(event) then -- inferred equivalent call
		event.analyticsContext = analyticsContext
		event.sduiContext = sduiContext
		return event
	elseif isValidActionConfig(event) then -- inferred equivalent call
		v = event
	end

	if v then
		local self = {
			analyticsContext = analyticsContext,
			sduiContext = sduiContext,
		}
		setmetatable(self, {
			__call = function(self, p)
				return executeAction(v, self.analyticsContext, self.sduiContext, p)
			end,
		})
		return self
	end

	local actionType = typeof(event) == "table" and event.actionType or "unknown"

	error({
		parserName = "parseCallback",
		message = `Could not find action for: {event} actionType: {actionType}`,
		overrideValue = function()
			sduiContext.dependencies.logger.reportCounter(SduiErrors.SduiCounterName.ExecutedInvalidAction, {
				name = actionType,
			})
		end,
	})
end

local function parseLazyCallback(p, _, _, _)
	return p
end

local function parseLazyUiComponent(p, p2, p3, p4)
	if p4 ~= SduiBuilderProcessingPhase.Eager then
		return p
	end

	local success, result = pcall(function()
		if typeof(p) ~= "table" then
			error(`Invalid input type {typeof(p)}`)
		end
		local eagerProcessedComponentConfig, v = SduiBuilder.tryCreateEagerProcessedComponentConfig(
			p,
			p2,
			"parseUiComponent",
			p3
		)
		if eagerProcessedComponentConfig then
			return v
		end
		error("Unable to parse componentConfig during Eager phase")
	end)

	if success and result then
		return result
	end
	error({
		parserName = "parseLazyUiComponent",
		message = if typeof(result) == "string" then result else nil,
	})
end

local function parseUiComponent(componentConfig, sduiContext, parentAnalyticsContext, p)
	local success, result

	if p == SduiBuilderProcessingPhase.Eager then
		success, result = pcall(function()
			if typeof(componentConfig) ~= "table" then
				error(`Invalid input type {typeof(componentConfig)}`)
			end
			local eagerProcessedComponentConfig, v = SduiBuilder.tryCreateEagerProcessedComponentConfig(
				componentConfig,
				sduiContext,
				"parseUiComponent",
				parentAnalyticsContext
			)
			if eagerProcessedComponentConfig then
				return v
			end
			error("Unable to parse componentConfig during Eager phase")
		end)
	else
		success, result = pcall(function()
			if typeof(componentConfig) == "table" then
				local sduiComponentWrapper = getSduiComponentWrapper(componentConfig)
				return React.createElement(sduiComponentWrapper, {
					componentConfig = componentConfig,
					sduiContext = sduiContext,
					parentAnalyticsContext = parentAnalyticsContext,
					debugName = `parsedUiComponent-{componentConfig.componentType}`,
				})
			end
			error(`Invalid input type {typeof(componentConfig)}`)
		end)
	end

	if success and result then
		return result
	end
	error({
		parserName = "parseUiComponent",
		message = if typeof(result) == "string" then result else nil,
	})
end

local function parseVector2(value, _, _, _)
	local typeName = typeof(value)
	if typeName == "Vector2" then
		return value
	end

	local success, result = pcall(function()
		if typeName == "string" then
			local parts = string.split(value, ",")
			if #parts == 2 then
				return Vector2.new(tonumber(parts[1]) or 0, tonumber(parts[2]) or 0)
			end
			error("Not enough components in string to parse Vector2")
		elseif typeName == "table" then
			if #value == 2 then
				return Vector2.new(tonumber(value[1]) or 0, tonumber(value[2]) or 0)
			end
			error("Not enough components in table to parse Vector2")
		else
			error(`Invalid input type for parseVector2: {typeName}`)
		end
	end)

	if success and result then
		return result
	end
	error({ parserName = "parseVector2", message = if typeof(result) == "string" then result else nil })
end

local function parseNumber(value, p, _, _)
	local typeName = typeof(value)
	if typeName == "number" then
		return value
	elseif typeName == "string" then
		local success, result = pcall(function()
			return tonumber(value)
		end)

		if not success or result == nil then
			success, result = pcall(function()
				return parseNumberToken(value, p) -- inferred equivalent call
			end)
		end
		if success and result then
			return result
		end
		error({
			parserName = "parseNumber",
			message = if typeof(result) == "string" then result else `Failed to parse string {value} to number`,
		})
	else
		error({ parserName = "parseNumber", message = `Invalid input type for parseNumber: {typeName}` })
	end
end

local function parseInteger(value, _, _, _)
	local typeName = typeof(value)
	if typeName == "number" then
		return value
	elseif typeName == "string" then
		local success, result = pcall(function()
			return tonumber(value)
		end)

		if success and result then
			if value ~= tostring(math.round(result)) then
				error({
					parserName = "parseInteger",
					message = if typeof(result) == "string"
						then result
						else `Unexpected output {result} does not match input {value}.`,
				})
			end
			return result
		end
		error({
			parserName = "parseInteger",
			message = if typeof(result) == "string" then result else `Failed to parse string {value} to number`,
		})
	else
		error({ parserName = "parseInteger", message = `Invalid input type for parseInteger: {typeName}` })
	end
end

local function parseBoolean(value, _, _, _)
	local typeName = typeof(value)
	if typeName == "boolean" then
		return value
	elseif typeName == "number" then
		if value == 1 then
			return true
		elseif value == 0 then
			return false
		end
		error({
			parserName = "parseBoolean",
			message = `Failed to parse number {value} to boolean`,
		})
	elseif typeName == "string" then
		local text = string.lower(value)
		if text == "t" or text == "true" then
			return true
		elseif text == "f" or text == "false" then
			return false
		end
		error({
			parserName = "parseBoolean",
			message = `Failed to parse string {value} to boolean`,
		})
	else
		error({ parserName = "parseBoolean", message = `Invalid input type for parseBoolean: {typeName}` })
	end
end

local function parseString(value, _, _, _)
	local typeName = typeof(value)
	if typeName == "string" then
		return value
	elseif typeName == "number" or typeName == "boolean" then
		return tostring(value)
	end
	error({ parserName = "parseString", message = `Invalid input type for parseString: {typeName}` })
end

local function parseImageString(value, _, _, _)
	local typeName = typeof(value)
	if typeName ~= "string" then
		error({ parserName = "parseImageString", message = `Invalid input type for parseImageString: {typeName}` })
	end

	local parts = value:split("://")
	if not (#parts > 1) or parts[1] ~= "rbxthumb" then
		return value
	end

	local parts2 = ({})
	local parts3 = parts[2]:split("&")
	for _, part in parts3 do
		local parts4 = part:split("=")
		if #parts4 == 2 then
			parts2[parts4[1]] = parts4[2]
		end
	end

	if parts2.mw == nil or parts2.mh == nil then
		return value
	end

	local w = tonumber(parts2.w)
	local h = tonumber(parts2.h)
	local mw = tonumber(parts2.mw)
	local mh = tonumber(parts2.mh)
	if w == nil or h == nil or mw == nil or mh == nil or parts2.type == nil or parts2.id == nil then
		error({
			parserName = "parseImageString",
			message = `Invalid params for rbxthumb in parseImageString: {value}`,
		})
	end
	assert(w, "inputWidth must exist")
	assert(h, "inputHeight must exist")
	assert(mw, "inputWidth must exist")
	assert(mh, "inputHeight must exist")

	local adaptThumbnailDimensions, v = SduiResponsiveHelpers.adaptThumbnailDimensions(
		w,
		h,
		mw,
		mh,
		parts2.type
	)

	local text = `rbxthumb://type={parts2.type}&id={parts2.id}&w={adaptThumbnailDimensions}&h={v}`

	parts2.w = nil
	parts2.h = nil
	parts2.mw = nil
	parts2.mh = nil
	parts2.id = nil
	parts2.type = nil
	for k, part in parts2 do
		text ..= string.format("&%s=%s", k, part)
	end
	return text
end

local function parseImageSetOrImage(value, p, value2, p2)
	local typeName = typeof(value)
	if typeName == "table" then
		return value
	end
	if typeName ~= "string" then
		error({
			parserName = "parseImageSetOrImage",
			message = `Invalid input type for parseImageSetOrImage: {typeName}`,
		})
	end

	if isValidIconString(value) then -- inferred equivalent call
		return parseIcon(value, p, value2, p2)
	end

	return parseImageString(value, p, value2, p2)
end

local function isValidFocusNavActions(p)
	if typeof(p) ~= "table" then
		return false
	end
	local v, v2
	local keys = p.keys
	if keys then
		if typeof(keys) ~= "table" then
			return false
		end
		for k, key in keys do
			if typeof(k) ~= "EnumItem" then
				return false
			end
			if FocusNavigationEventNameEnum[key] == nil then
				return false
			end
			v = true
		end
	end

	local events = p.events
	if events then
		if typeof(events) ~= "table" then
			return false
		end
		for k, event in events do
			if FocusNavigationEventNameEnum[k] == nil then
				return false
			end

			if typeof(event) ~= "table" then
				return false
			end
			if typeof(event.handler) ~= "function" then
				return false
			end
			v2 = true
		end
	end

	return v or v2 or false
end

local function parseFocusNavActions(p, sduiContext, analyticsContext, p2)
	if isValidFocusNavActions(p) then
		return p
	end

	local typeName = typeof(p)
	if typeName ~= "table" then
		error({
			parserName = "parseFocusNavActions",
			message = `Invalid input type for parseFocusNavActions: {typeName}`,
		})
	end
	assert(typeof(p) == "table", "input must be table")

	local success, result = pcall(function()
		local luaTableEnumParser = getLuaTableEnumParser(FocusNavigationEventNameEnum, "string") -- inferred equivalent call

		local flag, flag2
		local keys = p.keys
		if keys then
			local typeName2 = typeof(keys)
			if typeName2 ~= "table" then
				error({
					parserName = "parseFocusNavActions",
					message = `Invalid input type for keys: {typeName}`,
				})
			end
			assert(typeof(keys) == "table", "keys must be table")

			local engineEnumParser = getEngineEnumParser(Enum.KeyCode) -- inferred equivalent call
			for k, key in keys do
				local key2
				if typeof(k) == "string" then
					keys[k] = nil
					key2 = engineEnumParser(k, sduiContext, analyticsContext, p2)
				end
				keys[key2] = luaTableEnumParser(key, sduiContext, analyticsContext, p2)
				flag = true
			end
		end

		local events = p.events
		if events then
			local typeName2 = typeof(events)
			if typeName2 ~= "table" then
				error({
					parserName = "parseFocusNavActions",
					message = `Invalid input type for events: {typeName}`,
				})
			end
			assert(typeof(events) == "table", "events must be table")

			for k, event in events do
				if typeof(event) == "table" and typeof(event.handler) ~= "function" then
					events[k] = nil
					local key = luaTableEnumParser(k, sduiContext, analyticsContext, p2)

					local handler = InputHandlers.onRelease(parseCallback(event, sduiContext, analyticsContext, p2))
					events[key] = { handler = handler }
					flag2 = true
				end
			end
		end

		if not flag and not flag2 then
			error("Invalid format. keys or events required")
		end

		return {
			keys = keys,
			events = events,
		}
	end)

	if success and result then
		return result
	end

	if typeof(result) == "table" then
		result.parserName = "parseFocusNavActions"
		result.overrideValue = nil
		error(result)
	else
		error({
			parserName = "parseFocusNavActions",
			message = if typeof(result) == "string" then result else "Failed to parse focus nav event",
		})
	end
end

local dict = {}

local function getArrayMetatableParser(key)
	if dict[key] == nil then
		dict[key] = setmetatable({}, {
			__index = function(self, key2)
				return if type(key2) == "number" then key else nil
			end,
		})
	end
	return dict[key]
end

return {
	parseBooleanProp_ = parseBoolean,
	parseCallbackProp_ = parseCallback,
	parseColor3Prop_ = parseColor3,
	parseGradientProp_ = parseGradient,
	parseIconProp_ = parseIcon,
	parseImageStringProp_ = parseImageString,
	parseIntegerProp_ = parseInteger,
	parseLazyCallbackProp_ = parseLazyCallback,
	parseLazyUiComponentProp_ = parseLazyUiComponent,
	parseNumberProp_ = parseNumber,
	parseStringProp_ = parseString,
	parseUDimProp_ = parseUDim,
	parseUDim2Prop_ = parseUDim2,
	parseUiComponentProp_ = parseUiComponent,
	parseVector2Prop_ = parseVector2,
	parseNumberTokenProp_ = parseNumberToken,
	parseTypographyTokenProp_ = parseTypographyToken,
	parseColorTokenProp_ = parseColorToken,
	parseFontFromTypographyTokenProp_ = parseFontFromTypographyToken,
	parseFocusNavActionsProp_ = parseFocusNavActions,
	parseImageSetOrImageProp_ = parseImageSetOrImage,
	getArrayMetatableParser = getArrayMetatableParser,
	getEngineEnumParser = getEngineEnumParser,
	getLuaTableEnumParser = getLuaTableEnumParser,
	isValidActionConfig = isValidActionConfig,
	isValidImageSet = isValidImageSet,
	isValidGradient = isValidGradient,
	isValidFocusNavActions = isValidFocusNavActions,
	safeParseBoolean = withErrorHandling(parseBoolean), -- inferred equivalent call
	safeParseCallback = withErrorHandling(parseCallback), -- inferred equivalent call
	safeParseColor3 = withErrorHandling(parseColor3), -- inferred equivalent call
	safeParseGradient = withErrorHandling(parseGradient), -- inferred equivalent call
	safeParseIcon = withErrorHandling(parseIcon), -- inferred equivalent call
	safeParseImageString = withErrorHandling(parseImageString), -- inferred equivalent call
	safeParseInteger = withErrorHandling(parseInteger), -- inferred equivalent call
	safeParseNumber = withErrorHandling(parseNumber), -- inferred equivalent call
	safeParseString = withErrorHandling(parseString), -- inferred equivalent call
	safeParseUDim = withErrorHandling(parseUDim), -- inferred equivalent call
	safeParseUDim2 = withErrorHandling(parseUDim2), -- inferred equivalent call
	safeParseUiComponent = withErrorHandling(parseUiComponent), -- inferred equivalent call
	safeParseVector2 = withErrorHandling(parseVector2), -- inferred equivalent call
	safeParseNumberToken = withErrorHandling(parseNumberToken), -- inferred equivalent call
	safeParseTypographyToken = withErrorHandling(parseTypographyToken), -- inferred equivalent call
	safeParseFontFromTypographyToken = withErrorHandling(parseFontFromTypographyToken), -- inferred equivalent call
	safeParseColorToken = withErrorHandling(parseColorToken), -- inferred equivalent call
	safeParseFocusNavActions = withErrorHandling(parseFocusNavActions), -- inferred equivalent call
	safeParseImageSetOrImageProp_ = withErrorHandling(parseImageSetOrImage), -- inferred equivalent call
}