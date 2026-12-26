local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object

local GetArgumentValues = {}
local GraphQL = require(Package.GraphQL)
local valueFromAST = GraphQL.valueFromAST

local isNonNullType = GraphQL.isNonNullType
local Kind = GraphQL.Kind

local Print = GraphQL.print

local createGraphQLError = require(script.Parent.errors).createGraphQLError
local inspect = require(script.Parent.inspect).inspect

function GetArgumentValues.getArgumentValues(p, p2, p3)
	local v = if p3 ~= nil then p3 else {}

	local reduced = Array.reduce(
		Object.entries(v),
		function(p, list)
			local v, v2 = table.unpack(list, 1, 2)
			return Object.assign({}, p, { [tostring(v)] = v2 })
		end,
		{}
	)
	local values = {}
	local arguments = if p2.arguments ~= nil then p2.arguments else {}

	local reduced2 = Array.reduce(
		arguments,
		function(p, value)
			return Object.assign({}, p, { [tostring(value.name.value)] = value })
		end,
		{}
	)

	for _, arg in p.args do
		local name, kind, defaultValue = arg.name, arg.type, arg.defaultValue
		local entry = reduced2[tostring(name)]
		if not Boolean.toJSBoolean(entry) then
			if defaultValue ~= nil then
				values[tostring(name)] = defaultValue
			elseif Boolean.toJSBoolean(isNonNullType(kind)) then
				error(
					createGraphQLError(
						('Argument "%s" of required type "%s" '):format(tostring(name), tostring(inspect(kind)))
							.. "was not provided.",
						{ nodes = { p2 } }
					)
				)
			end
		else
			local value = entry.value
			local flag = value.kind == Kind.NULL
			if value.kind == Kind.VARIABLE then
				local value2 = value.name.value
				if v == nil or reduced[tostring(value2)] == nil then
					if defaultValue ~= nil then
						values[tostring(name)] = defaultValue
						continue
					elseif not Boolean.toJSBoolean(isNonNullType(kind)) then
						continue
					end
					error(
						createGraphQLError(
							('Argument "%s" of required type "%s" '):format(tostring(name), tostring(inspect(kind)))
								.. ('was provided the variable "$%s" which was not provided a runtime value.'):format(
									tostring(value2)
								),
							{ nodes = { value } }
						)
					)
					continue
				end

				flag = v[tostring(value2)] == nil
			end

			if flag and isNonNullType(kind) then
				error(
					createGraphQLError(
						('Argument "%s" of non-null type "%s" '):format(tostring(name), tostring(inspect(kind)))
							.. "must not be null.",
						{ nodes = { value } }
					)
				)
			end
			local argumentValue = valueFromAST(value, kind, v)
			if argumentValue == nil then
				error(
					createGraphQLError(
						('Argument "%s" has invalid value %s.'):format(tostring(name), tostring(Print(value))),
						{ nodes = { value } }
					)
				)
			end

			values[tostring(name)] = argumentValue
		end
	end
	return values
end

return GetArgumentValues