-- 1 of 2 functions is the same as in Merge 0.3.2 (Roblox, MIT) and takes its names from there; others: the main chunk

local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean

local String = LuauPolyfill.String

local MergeResolvers = {}

local Utils = require(Package.Utils)

local mergeDeep = Utils.mergeDeep

local function mergeResolvers(resolversDefinitions, options)
	if
		not Boolean.toJSBoolean(resolversDefinitions)
		or Array.isArray(resolversDefinitions) and #resolversDefinitions == 0
	then
		return {}
	end

	if not Boolean.toJSBoolean(Array.isArray(resolversDefinitions)) then
		return resolversDefinitions
	end

	if #resolversDefinitions == 1 then
		if Boolean.toJSBoolean(resolversDefinitions[1]) then
			return resolversDefinitions[1]
		end
		return {}
	end

	local resolvers = {}

	for _, resolversDefinition in resolversDefinitions do
		if Boolean.toJSBoolean(Array.isArray(resolversDefinition)) then
			resolversDefinition = mergeResolvers(resolversDefinition)
		end

		if Boolean.toJSBoolean(typeof(resolversDefinition) == "table" and resolversDefinition) then
			table.insert(resolvers, resolversDefinition)
		end
	end

	local result = mergeDeep(resolvers, true)

	if Boolean.toJSBoolean(if typeof(options) == "table" then options.exclusions else nil) then
		for _, exclusion in options.exclusions do
			local typeName, fieldName = table.unpack(String.split(exclusion, "."), 1, 2)

			if not Boolean.toJSBoolean(fieldName) or fieldName == "*" then
				result[typeName] = nil
			elseif Boolean.toJSBoolean(result[typeName]) then
				result[typeName][fieldName] = nil
			end
		end
	end

	return result
end
MergeResolvers.mergeResolvers = mergeResolvers

return MergeResolvers