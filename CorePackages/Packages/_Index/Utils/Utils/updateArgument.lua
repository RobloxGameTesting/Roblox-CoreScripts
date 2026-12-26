local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object

local UpdateArgument = {}
local GraphQL = require(Package.GraphQL)

local Kind = GraphQL.Kind

local astFromType = require(script.Parent.astFromType).astFromType

function UpdateArgument.updateArgument(self, dict, dict2, value: string, value2: string, p, p2)
	self[tostring(value)] = {
		kind = Kind.ARGUMENT,
		name = { kind = Kind.NAME, value = value },
		value = { kind = Kind.VARIABLE, name = { kind = Kind.NAME, value = value2 } },
	}
	dict[tostring(value2)] = {
		kind = Kind.VARIABLE_DEFINITION,
		variable = { kind = Kind.VARIABLE, name = { kind = Kind.NAME, value = value2 } },
		type = astFromType(p),
	}
	if p2 ~= nil then
		dict2[tostring(value2)] = p2
		return
	end

	if Array.indexOf(Object.keys(dict2), tostring(value2)) ~= -1 then
		dict2[tostring(value2)] = nil
	end
end

function UpdateArgument.createVariableNameGenerator(p)
	local count = 0
	return function(p2: string)
		local text
		repeat
			text = ("_v%s_%s"):format(tostring(count), p2)
			count += 1
		until Array.indexOf(Object.keys(p), tostring(text)) == -1
		return text
	end
end

return UpdateArgument