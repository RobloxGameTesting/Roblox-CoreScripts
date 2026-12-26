-- 2 of 2 functions are the same as in Merge 0.3.2 (Roblox, MIT) and take their names from there

local Packages = script.Parent.Parent.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Map = LuauPolyfill.Map

local exports = {}

local graphQLModule = require(Packages.GraphQL)

local mergeDirectives = require(script.Parent.directives).mergeDirectives

local mergeTypedefsModule = require(script.Parent["merge-typedefs_types"])

local compareNodes = require(Packages.Utils).compareNodes

function exports.mergeEnumValues(first, second, config)
	if Boolean.toJSBoolean(if typeof(config) == "table" then config.consistentEnumMerge else nil) then
		local reversed = {}
		if Boolean.toJSBoolean(first) then
			reversed = Array.concat(reversed, first)
		end

		first = second
		second = reversed
	end
	local enumValueMap = Map.new()

	if first then
		for _, firstValue in first do
			enumValueMap:set(firstValue.name.value, firstValue)
		end
	end

	if second then
		for _, secondValue in second do
			local enumValue = secondValue.name.value
			if Boolean.toJSBoolean(enumValueMap:has(enumValue)) then
				local firstValue = enumValueMap:get(enumValue)
				firstValue.description = Boolean.toJSBoolean(secondValue.description) and secondValue.description
					or firstValue.description
				firstValue.directives = mergeDirectives(secondValue.directives, firstValue.directives)
			else
				enumValueMap:set(enumValue, secondValue)
			end
		end
	end

	local result = Array.concat({}, enumValueMap:values())

	if config and Boolean.toJSBoolean(config.sort) then
		Array.sort(result, compareNodes)
	end
	return result
end

return exports