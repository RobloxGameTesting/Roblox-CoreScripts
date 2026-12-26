local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean

local AstFromValueUntyped = {}

local GraphQL = require(Package.GraphQL)
local Kind = GraphQL.Kind

local Error = LuauPolyfill.Error
local Number = LuauPolyfill.Number
local Object = LuauPolyfill.Object

local LuauRegExp = require(Package.LuauRegExp)

local luauRegExp

local function isFinite(value) -- 1 equivalent call inferred from this helper
	local success, result = pcall(function(): boolean
		local number = tonumber(value)

		if Number.isNaN(number) or number == math.huge or number == -math.huge then
			return false
		end
		return true
	end)
	if not success then
		return false
	end
	return result
end

local function astFromValueUntyped(value)
	if value == Object.None then
		return { kind = Kind.NULL }
	end
	if value == nil then
		return nil
	end

	if Boolean.toJSBoolean(Array.isArray(value)) then
		local values = {}
		for _, value2 in value do
			local result = astFromValueUntyped(value2)
			if result ~= nil then
				table.insert(values, result)
			end
		end

		return { kind = Kind.LIST, values = values }
	end
	if typeof(value) == "table" then
		local fields = {}
		for value2 in value do
			local value3 = value[tostring(value2)]
			local value4 = astFromValueUntyped(value3)
			if Boolean.toJSBoolean(value4) then
				table.insert(fields, {
					kind = Kind.OBJECT_FIELD,
					name = { kind = Kind.NAME, value = value2 },
					value = value4,
				})
			end
		end

		return { kind = Kind.OBJECT, fields = fields }
	end
	if typeof(value) == "boolean" then
		return { kind = Kind.BOOLEAN, value = value }
	end
	if Boolean.toJSBoolean(typeof(value) == "number" and isFinite(value)) then -- inferred equivalent call
		local value2 = tostring(value)

		if Boolean.toJSBoolean(luauRegExp:test(value2)) then
			return { kind = Kind.INT, value = value2 }
		end
		return { kind = Kind.FLOAT, value = value2 }
	end
	if typeof(value) == "string" then
		return { kind = Kind.STRING, value = value }
	end
	error(Error.new(("Cannot convert value to AST: %s."):format(tostring(value))))
end
AstFromValueUntyped.astFromValueUntyped = astFromValueUntyped

luauRegExp = LuauRegExp("^-?(?:0|[1-9][0-9]*)$")

return AstFromValueUntyped