-- 3 of 3 functions are the same as in Merge 0.3.2 (Roblox, MIT) and take their names from there

local Packages = script.Parent.Parent.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean

local exports = {}

local graphQLModule = require(Packages.GraphQL)

local mergeTypedefsModule = require(script.Parent["merge-typedefs_types"])

local graphqlToolsUtilsModule = require(Packages.Utils)

local compareNodes = graphqlToolsUtilsModule.compareNodes
local isSome = graphqlToolsUtilsModule.isSome

local deduplicateArguments

function exports.mergeArguments(args1, args2, config)
	local result = deduplicateArguments(Array.filter(Array.concat({}, args2, args1), isSome))

	if config and config.sort then
		Array.sort(result, compareNodes)
	end
	return result
end

function deduplicateArguments(p)
	return Array.reduce(p, function(acc, current)
		local dup = Array.find(acc, function(p)
			return p.name.value == current.name.value
		end)
		if not Boolean.toJSBoolean(dup) then
			return Array.concat(acc, { current })
		end
		return acc
	end, {})
end
return exports