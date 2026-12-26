local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")

local parent = SduiCoreSystem.Parent
local FFlagSduiErrorPaths = require(parent.SharedFlags).FFlagSduiErrorPaths
local DataHydration = require(parent.DataHydration)
local ServiceContractsProto = require(parent.ServiceContractsProto)
local Signals = require(parent.Signals)
local Cryo = require(parent.Cryo)
local tutils = require(parent.tutils)
local SduiDataBinder = require(SduiCoreSystem.ClientBinding.SduiDataBinder)
local tryGetPathFromData = require(SduiCoreSystem.ClientBinding.tryGetPathFromData)
local splitDottedPath = require(SduiCoreSystem.ClientBinding.splitDottedPath)
local buildDataBindingSourcesForTemplate = require(SduiCoreSystem.ClientBinding.buildDataBindingSourcesForTemplate)
local SduiClientBindingTypes = require(SduiCoreSystem.ClientBinding.SduiClientBindingTypes)
local SduiDataBindingContentType = require(SduiCoreSystem.ClientBinding.SduiDataBindingContentType)
local SduiErrors = require(SduiCoreSystem.SduiErrors)
local addSduiErrorContextFields = require(SduiCoreSystem.addSduiErrorContextFields)
local SduiLogger = require(SduiCoreSystem.SduiLogger)
local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local getSduiTokensStore = require(SduiCoreSystem.ClientBinding.getSduiTokensStore)
local SduiParseHelpers = require(SduiCoreSystem.SduiParseHelpers)
local SduiParsers = require(SduiCoreSystem.SduiParsers)
local SduiComponentType = require(SduiCoreSystem.SduiComponentType)
local PropResultCategory = SduiClientBindingTypes.PropResultCategory
local applyFormatArgFormatter = require(SduiCoreSystem.ClientBinding.PropBuilder.applyFormatArgFormatter)
local applyFormatArgFormatter2 = applyFormatArgFormatter.applyFormatArgFormatter

local DataStatus = DataHydration.DataHydrationTypes.DataStatus
local FFlagSduiDismissPromptPageScope = require(parent.SharedFlags).FFlagSduiDismissPromptPageScope

local v = table.freeze({ status = DataStatus.Failed })

local v2 = table.freeze({})

local function resolveHydrationBinding(list, dict, p, flag: boolean?)
	local text = table.concat(list, ".")
	local item = list[1]
	local v = dict and dict[item]

	if v == nil then
		if SduiDataBindingContentType[item] ~= nil then
			error(`Could not find data bindingSource for key {item}, bindingPath: {text}`)
		end

		return nil, nil
	end

	local contentType = v.contentType
	local id = v.id

	if #list < 2 then
		error(`Unsupported path for contentType {contentType}, bindingPath: {text}`)
	end

	local fetchIfMissing = v.fetchIfMissing or flag

	local fieldValue, v3 = SduiDataBinder.getFieldValue(contentType, list, id, p, fetchIfMissing)
	return fieldValue, v3
end

local function resolveBindingPathValue(p, list, callback, callback2, callback3, flag: boolean?, p2)
	local path, v = tryGetPathFromData(callback2(p), list)
	if path and v ~= nil then
		if callback3 then
			return callback3(v, p)
		end
		return v
	end

	local item = list and list[1]
	if SduiDataBinder.isClientContentType(item) then
		local fieldValue = SduiDataBinder.getFieldValueForClientContentType(item, list, p, p2)
		if callback3 and fieldValue ~= nil then
			return callback3(fieldValue, p)
		end
		return fieldValue
	end

	local result = callback(p)
	local hydrationBinding, v3 = resolveHydrationBinding(list, result, p, flag)

	if callback3 and hydrationBinding ~= nil then
		hydrationBinding = callback3(hydrationBinding, p)
	end

	return hydrationBinding, v3
end

local function generateStaticPropValue(p, callback)
	if callback then
		return callback(p)
	end
	return p
end

local function generateDynamicBindingPropValue(value: string, callback, data, callback2, callback3, flag: boolean?)
	local currentComponentType = data.currentComponentType
	local currentParserName = data.currentParserName

	local list = splitDottedPath(value)
	if not list or #list == 0 then
		error(`Invalid bindingPath: {value}`)
	end

	return Signals.createComputed(function(p)
		local success, result, status = pcall(function()
			local bindingPathValue, v = resolveBindingPathValue(
				p,
				list,
				callback,
				callback2,
				callback3,
				flag,
				data
			)
			return bindingPathValue, v
		end)

		if success then
			return {
				data = result,
				status = status,
			}
		end
		local v3 = {
			value = value,
			message = SduiParseHelpers.stringifyValue(result),
			name = data.debugName,
			componentType = currentComponentType,
			parserName = currentParserName,
		}
		if FFlagSduiErrorPaths then
			addSduiErrorContextFields(v3, data.errorContext)
		end
		SduiLogger.reportError(
			SduiErrors.SduiErrorType.FailedToComputeDynamicBinding,
			v3,
			data.appPage
		)
		return v
	end, tutils.shallowEqual)
end

local function generateTokenBindingPropValue(p: string, data, callback)
	local currentComponentType = data.currentComponentType
	local currentParserName = data.currentParserName

	local list = splitDottedPath(p)

	return Signals.createComputed(function(p)
		local tokens = getSduiTokensStore().getTokens(p, data.appPage)
		local path, data2 = tryGetPathFromData(tokens, list)
		if not path then
			local text = table.concat(list, ".")
			local v3 = {
				message = `Could not find token with tokenPath {text}`,
				name = data.debugName,
				componentType = currentComponentType,
				parserName = currentParserName,
			}
			if FFlagSduiErrorPaths then
				addSduiErrorContextFields(v3, data.errorContext)
			end
			SduiLogger.reportError(SduiErrors.SduiErrorType.TokenBindingFailed, v3, data.appPage)

			return v
		end

		if callback then
			data2 = callback(data2)
		end

		return {
			data = data2,
			status = DataStatus.Ready,
		}
	end, tutils.shallowEqual)
end

local function substituteFormatArg(text: string, p: string, p2: string): (string, number) -- 4 equivalent calls inferred from this helper
	return text:gsub("{" .. p .. "}", function()
		return p2
	end)
end

local function generateFormatStringPropValue(data, callback, data2, callback2, callback3)
	local currentComponentType = data2.currentComponentType
	local currentParserName = data2.currentParserName

	if typeof(data) ~= "table" then
		error(`Unexpected type for stringFormat {typeof(data)}`)
	end
	local str = data.str

	if (not str or str == "") and data.translation then
		str = data2.resolveLocalizedLiteral(
			data.translation,
			if FFlagSduiErrorPaths then data2.errorContext else nil
		)
	end

	if not str or str == "" then
		error("No format string for prop")
	end
	if not data.args then
		error(`No args found for format. If no args needed, use literal. {str}`)
	end

	local dynamicBindingPropValues = {}
	local formatters = {}
	for k, arg in data.args do
		local kind = arg.kind.type
		local value = arg.kind.value
		if kind == "literal" then
			if arg.formatter then
				local result = applyFormatArgFormatter2(
					value,
					arg.formatter,
					data2.appPage,
					if FFlagSduiErrorPaths then data2.errorContext else nil
				)
				if result == nil then
					return function()
						return v
					end
				end
				str = substituteFormatArg(str, k, result) -- inferred equivalent call
			else
				str = substituteFormatArg(str, k, tostring(value)) -- inferred equivalent call
			end
		elseif kind == "binding_path" then
			dynamicBindingPropValues[k] = generateDynamicBindingPropValue(value, callback, data2, callback2)
			if arg.formatter then
				formatters[k] = arg.formatter
			end
		else
			warn(`Unrecognized argType in buildFormatString {kind}`)
		end
	end

	return Signals.createComputed(function(p)
		local currentStr = str
		for k, dynamicBindingPropValue in dynamicBindingPropValues do
			local result = dynamicBindingPropValue(p)
			local data = result.data
			local status = result.status

			if data == nil then
				return { status = status }
			end

			local formatter = if formatters then formatters[k] else nil
			if formatter then
				local result2 = applyFormatArgFormatter2(
					data,
					formatter,
					data2.appPage,
					if FFlagSduiErrorPaths then data2.errorContext else nil
				)
				if result2 == nil then
					return v
				end
				currentStr = currentStr and substituteFormatArg(currentStr, k, result2) -- inferred equivalent call
			else
				currentStr = currentStr and substituteFormatArg(currentStr, k, tostring(data)) -- inferred equivalent call
			end
		end

		if callback3 then
			local success, result = pcall(function()
				return callback3(currentStr)
			end)
			if not success then
				local v3 = {
					value = currentStr,
					message = `Parser in formatString for str {str}`,
					name = data2.debugName,
					componentType = currentComponentType,
					parserName = currentParserName,
				}
				if FFlagSduiErrorPaths then
					addSduiErrorContextFields(v3, data2.errorContext)
				end
				SduiLogger.reportError(
					SduiErrors.SduiErrorType.FailedToParseProp,
					v3,
					data2.appPage
				)
				return v
			end
			return { data = result }
		end
		return { data = currentStr }
	end, tutils.shallowEqual)
end

local function validateNumbers(op, value, value2)
	if typeof(value) ~= "number" then
		value = tonumber(value)
	end
	if typeof(value2) ~= "number" then
		value2 = tonumber(value2)
	end
	if typeof(value) ~= "number" or typeof(value2) ~= "number" then
		error(`{op} without numbers, {value}: {typeof(value)}, {value2}: {typeof(value2)}`)
	end
	return value, value2
end

local function isEmpty(fieldObject): boolean -- 2 equivalent calls inferred from this helper
	if fieldObject == nil then
		return true
	end
	if type(fieldObject) == "string" then
		return fieldObject == ""
	end
	if type(fieldObject) == "table" then
		return next(fieldObject) == nil
	end
	return false
end

local function isSame(value, value2): boolean
	if value == value2 then
		return true
	end
	if value == nil then
		return false
	end

	local typeName = typeof(value2)
	if typeof(value) ~= typeName then
		if typeName == "string" then
			value = tostring(value)
		elseif typeName == "number" then
			value = tonumber(value)
		elseif typeName == "boolean" then
			value = SduiParsers.parseBooleanProp_(value, nil, nil)
		end
	end
	return value == value2
end

local fn
if FFlagSduiDismissPromptPageScope then
	local function contains(items, value): boolean
		if typeof(items) ~= "table" or typeof(value) ~= "string" then
			return false
		end

		if items[value] ~= nil then
			return true
		end

		for k, item in items do
			if typeof(k) == "number" and isSame(item, value) then
				return true
			end
		end

		return false
	end

	fn = function(value, callback)
		local items, v = callback(value.field)
		if v and v ~= DataStatus.Ready then
			return nil, v
		end

		local kind = value.kind
		if kind == nil or kind.type == nil then
			error("nil target kind in ContainsCondition")
		end

		local v3
		if kind.type == "string_value" then
			v3 = kind.value
		elseif kind.type == "binding_path_value" then
			local v4
			v3, v4 = callback(kind.value)
			if v4 and v4 ~= DataStatus.Ready then
				return nil, v4
			end
			if v3 == nil then
				return nil
			end
		else
			error(`Unknown ContainsCondition target kind {kind.type}`)
		end

		return contains(items, v3)
	end
end

local function evaluateCondition(p, condition, callback, data, callback2)
	if condition == nil then
		return true
	end

	local kind = condition and condition.kind and condition.kind.type
	local value = condition and condition.kind and condition.kind.value
	if kind == nil then
		error("nil conditionType in condition")
	end
	if value == nil then
		error("nil conditionValue in condition")
	end

	local function getFieldObject(field: string) -- 5 equivalent calls inferred from this helper
		local list = splitDottedPath(field)

		local success, result, v = pcall(function()
			return resolveBindingPathValue(
				p,
				list,
				callback,
				callback2,
				nil,
				true,
				data
			)
		end)

		if success then
			return result, v
		end

		return nil, v
	end

	if kind == "comparison" then
		local v, v3 = getFieldObject(value.field) -- inferred equivalent call

		if v == nil or v3 and v3 ~= DataStatus.Ready then
			return nil, v3
		end
		local v4 = value.kind.value
		local op = value.op
		if op == "OP_LT" then
			v, v4 = validateNumbers(op, v, v4)
			return v < v4
		elseif op == "OP_LTE" then
			v, v4 = validateNumbers(op, v, v4)
			return v <= v4
		elseif op == "OP_GT" then
			v, v4 = validateNumbers(op, v, v4)
			return v > v4
		elseif op == "OP_GTE" then
			v, v4 = validateNumbers(op, v, v4)
			return v >= v4
		elseif op == "OP_E" then
			return isSame(v, v4)
		elseif op == "OP_NE" then
			return not isSame(v, v4)
		end
		error(`Unknown operator for comparison {op}`)
	elseif kind == "is_null" then
		local fieldObject, v = getFieldObject(value.field) -- inferred equivalent call

		if v and v ~= DataStatus.Ready then
			return nil, v
		end
		return fieldObject == nil
	elseif kind == "is_not_null" then
		local fieldObject, v = getFieldObject(value.field) -- inferred equivalent call

		if v and v ~= DataStatus.Ready then
			return nil, v
		end
		return fieldObject ~= nil
	elseif kind == "is_empty" then
		local fieldObject, v = getFieldObject(value.field) -- inferred equivalent call

		if v and v ~= DataStatus.Ready then
			return nil, v
		end
		return isEmpty(fieldObject) -- inferred equivalent call
	elseif kind == "is_not_empty" then
		local fieldObject, v = getFieldObject(value.field) -- inferred equivalent call

		if v and v ~= DataStatus.Ready then
			return nil, v
		end
		return not isEmpty(fieldObject) -- inferred equivalent call
	elseif FFlagSduiDismissPromptPageScope and kind == "contains" then
		return fn(value, getFieldObject)
	elseif kind == "and_condition" then
		local conditions = value.conditions

		for _, condition2 in conditions do
			local condition3, v = evaluateCondition(p, condition2, callback, data, callback2)
			if v and v ~= DataStatus.Ready then
				return condition3, v
			end

			if not condition3 then
				return condition3
			end
		end
		return true
	elseif kind == "or_condition" then
		local conditions = value.conditions

		for _, condition2 in conditions do
			local condition3, v = evaluateCondition(p, condition2, callback, data, callback2)
			if v and v ~= DataStatus.Ready then
				return condition3, v
			end
			if condition3 or condition3 == nil then
				return condition3, v
			end
		end
		return false
	end

	return nil
end

local function selectConditionalOption(p, items, callback, data, callback2)
	for _, item in items do
		local condition, v = evaluateCondition(p, item.condition, callback, data, callback2)
		if condition then
			return item, v
		elseif v and v ~= DataStatus.Ready then
			return condition, v
		end
	end
	return nil
end

local function generateConditionalPropValue(p, p2, data, p3, p4, callback, callback2, isNestedComponentConfig: boolean?)
	local currentComponentType = data.currentComponentType
	local currentParserName = data.currentParserName

	local options = p.options

	return Signals.createComputed(function(p)
		local success, result, status = pcall(function()
			local conditionalOption, v = selectConditionalOption(p, options, p2, data, p4)
			if conditionalOption == nil then
				return nil, v
			end

			local kind = conditionalOption and conditionalOption.kind and conditionalOption.kind.type
			local value = conditionalOption and conditionalOption.kind and conditionalOption.kind.value
			local fn2, v3 = callback(
				kind,
				value,
				p2,
				p4,
				data,
				p3,
				callback2
			)

			if v3 == PropResultCategory.PropSignal then
				local result = fn2(p)
				fn2 = result.data
				if result.status and result.status ~= DataStatus.Ready then
					v = result.status
				end
			end

			return fn2, v
		end)

		if success then
			return {
				data = result,
				status = status,
				isNestedComponentConfig = isNestedComponentConfig,
			}
		end
		local v3 = {
			message = SduiParseHelpers.stringifyValue(result),
			name = data.debugName,
			componentType = currentComponentType,
			parserName = currentParserName,
		}
		if FFlagSduiErrorPaths then
			addSduiErrorContextFields(v3, data.errorContext)
		end
		SduiLogger.reportError(
			SduiErrors.SduiErrorType.FailedToEvaluateConditionalProp,
			v3,
			data.appPage
		)
		return v
	end, tutils.shallowEqual)
end

local function resolveTablePropValue(p, p2, items, p3, _, _, _, _, _)
	local joined = Cryo.Dictionary.join(p3 or v2, p2 or v2)
	local foundStatus
	if items then
		for k, item in items do
			joined[k] = item(p).data

			local status = item(p).status
			if status and status ~= DataStatus.Ready then
				foundStatus = status
			end
		end
	end
	return joined, foundStatus
end

local function generateTablePropSignalValue(p, p2, data, p3, p4, callback, callback2)
	local currentComponentType = data.currentComponentType
	local currentParserName = data.currentParserName

	local v3, items, v4 = callback(p, p2, p4, data, p3)

	return Signals.createComputed(function(p)
		local success, result, status = pcall(function()
			local tablePropValue, foundStatus = resolveTablePropValue(
				p,
				v3,
				items,
				v4,
				p2,
				data,
				p3,
				p4,
				callback
			)
			return tablePropValue, foundStatus
		end)

		if success then
			if callback2 and result ~= nil then
				local success2, result2 = pcall(function()
					return callback2(result)
				end)
				if not success2 then
					local stringifyValue = SduiParseHelpers.stringifyValue(result2)
					local v5 = {
						value = SduiParseHelpers.stringifyValue(result),
						message = `Failed to apply propParser to table prop {stringifyValue}`,
						name = data.debugName,
						componentType = currentComponentType,
						parserName = currentParserName,
					}
					if FFlagSduiErrorPaths then
						addSduiErrorContextFields(v5, data.errorContext)
					end
					SduiLogger.reportError(
						SduiErrors.SduiErrorType.FailedToParseProp,
						v5,
						data.appPage
					)
					return v
				end
				result = result2
			end
			return {
				data = result,
				status = status,
			}
		end
		local v5 = {
			message = SduiParseHelpers.stringifyValue(result),
			name = data.debugName,
			componentType = currentComponentType,
			parserName = currentParserName,
		}
		if FFlagSduiErrorPaths then
			addSduiErrorContextFields(v5, data.errorContext)
		end
		SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToParseProp, v5, data.appPage)
		return v
	end, tutils.shallowEqual)
end

local function resolveSourceArray(kind: string?, p, p2, callback, callback2, p3)
	if kind == "binding_path" then
		local list = splitDottedPath(p)
		return resolveBindingPathValue(p2, list, callback, callback2, nil, nil, p3)
	elseif kind == "literal" then
		return p and p.items
	end
	return nil
end

local function resolveFieldMap(p, fn2, fn3, p2, p3, p4, callback) -- 1 equivalent call inferred from this helper
	local v, items = callback(p, fn2, fn3, p2, p3)
	return resolveTablePropValue(
		p4,
		v,
		items,
		nil,
		fn2,
		p2,
		p3,
		fn3,
		nil
	)
end

local function mapArrayWithFieldMap(items, p, p2, p3, p4, p5, callback)
	local fieldMaps = {}
	for _, item in items do
		local dataBindingSourcesForTemplate = buildDataBindingSourcesForTemplate(item, p)
		local function fn2()
			return dataBindingSourcesForTemplate
		end
		local function fn3()
			return item
		end

		local fieldMap = resolveFieldMap(p2, fn2, fn3, p3, p4, p5, callback) -- inferred equivalent call

		table.insert(fieldMaps, fieldMap)
	end
	return fieldMaps
end

local function isComponentVisible(p, p2): boolean
	if p.isComponentFilteredSignal == nil then
		return true
	end
	return p.isComponentFilteredSignal(p2).data ~= true
end

local function resolveTemplate(roblox_component: string?, inline_component, p) -- 1 equivalent call inferred from this helper
	if inline_component ~= nil then
		return inline_component
	end
	if roblox_component == nil or roblox_component == "" then
		error("Missing roblox_component")
	end
	local template = p.getTemplateForRobloxComponent(roblox_component)
	if template == nil then
		error(`Could not find template for roblox_component {roblox_component}`)
	end
	return template
end

local function resolveTemplateFromData(p, p2)
	local inline_component = p.inline_component
	return resolveTemplate(p.roblox_component, inline_component, p2) -- inferred equivalent call
end

return {
	generateStaticPropValue = generateStaticPropValue,
	generateDynamicBindingPropValue = generateDynamicBindingPropValue,
	generateTokenBindingPropValue = generateTokenBindingPropValue,
	generateFormatStringPropValue = generateFormatStringPropValue,
	generateConditionalPropValue = generateConditionalPropValue,
	generateTablePropSignalValue = generateTablePropSignalValue,
	selectConditionalOption = selectConditionalOption,
	evaluateCondition = evaluateCondition,
	resolveHydrationBinding = resolveHydrationBinding,
	resolveBindingPathValue = resolveBindingPathValue,
	resolveTablePropValue = resolveTablePropValue,
	resolveSourceArray = resolveSourceArray,
	resolveFieldMap = resolveFieldMap,
	mapArrayWithFieldMap = mapArrayWithFieldMap,
	isComponentVisible = isComponentVisible,
	resolveTemplate = resolveTemplate,
	resolveTemplateFromData = resolveTemplateFromData,
}