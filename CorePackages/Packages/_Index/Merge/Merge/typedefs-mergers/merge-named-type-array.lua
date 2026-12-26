-- 4 of 4 functions are the same as in Merge 0.3.2 (Roblox, MIT) and take their names from there

local Packages = script.Parent.Parent.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean

local exports = {}

local graphQLModule = require(Packages.GraphQL)

local mergeTypedefsModule = require(script.Parent["merge-typedefs_types"])

local compareNodes = require(Packages.Utils).compareNodes

local function alreadyExists(arr, other): boolean -- 1 equivalent call inferred from this helper
	return not not Boolean.toJSBoolean(Array.find(arr, function(p)
		return p.name.value == other.name.value
	end))
end
function exports.mergeNamedTypeArray(first_, second_, config_)
	local first = if first_ ~= nil then first_ else {}
	local second = if second_ ~= nil then second_ else {}
	local config = if config_ ~= nil then config_ else {}
	local result = Array.concat(
		{},
		second,
		Array.filter(first, function(other)
			return not Boolean.toJSBoolean(alreadyExists(second, other)) -- inferred equivalent call
		end)
	)

	if config and Boolean.toJSBoolean(config.sort) then
		Array.sort(result, compareNodes)
	end
	return result
end

return exports