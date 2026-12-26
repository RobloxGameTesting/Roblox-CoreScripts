local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local TransformInputValue = {}
local GraphQL = require(Package.GraphQL)

local getNullableType = GraphQL.getNullableType
local isLeafType = GraphQL.isLeafType
local isListType = GraphQL.isListType
local isInputObjectType = GraphQL.isInputObjectType

local types = require(script.Parent.types)

local function transformInputValue(input, items, fn, p)
	local fn2 = if fn ~= nil then fn else nil

	local fn3 = if p ~= nil then p else nil

	if items == nil then
		return items
	end

	local nullableType = getNullableType(input)
	if Boolean.toJSBoolean(isLeafType(nullableType)) then
		if fn2 ~= nil then
			return (fn2(nullableType, items))
		end
		return items
	elseif Boolean.toJSBoolean(isListType(nullableType)) then
		return Array.map(items, function(item)
			return transformInputValue(nullableType.ofType, item, fn2, fn3)
		end)
	end
	if Boolean.toJSBoolean(isInputObjectType(nullableType)) then
		local fields = nullableType:getFields()
		local transformedInputValues = {}
		for k in items do
			local field = fields[tostring(k)]
			if field ~= nil then
				transformedInputValues[tostring(k)] = transformInputValue(
					field.type,
					items[tostring(k)],
					fn2,
					fn3
				)
			end
		end

		if fn3 ~= nil then
			return (fn3(nullableType, transformedInputValues))
		end
		return transformedInputValues
	end

	return nil
end

TransformInputValue.transformInputValue = transformInputValue
function TransformInputValue.serializeInputValue(p, items)
	return transformInputValue(p, items, function(p, p2)
		local success, result = pcall(p.serialize, p, p2)
		if not success then
			return p2
		end
		return result
	end)
end

function TransformInputValue.parseInputValue(p, items)
	return transformInputValue(p, items, function(p, p2)
		local success, result = pcall(p.parseValue, p, p2)
		if not success then
			return p2
		end
		return result
	end)
end

function TransformInputValue.parseInputValueLiteral(p, items)
	return transformInputValue(p, items, function(object, p)
		return object:parseLiteral(p, {})
	end)
end

return TransformInputValue