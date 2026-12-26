-- 3 of 3 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local exports = {}
local srcWorkspace = script.Parent.Parent.Parent
local rootWorkspace = srcWorkspace.Parent
local LuauPolyfill = require(rootWorkspace.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean
local Map = LuauPolyfill.Map

local prefixCounts = Map.new(nil)
local alphabet = {
	"0",
	"1",
	"2",
	"3",
	"4",
	"5",
	"6",
	"7",
	"8",
	"9",
	"a",
	"b",
	"c",
	"d",
	"e",
	"f",
	"g",
	"h",
	"i",
	"j",
	"k",
	"l",
	"m",
	"n",
	"o",
	"p",
	"q",
	"r",
	"s",
	"t",
	"u",
	"v",
	"w",
	"x",
	"y",
	"z",
}

math.randomseed(os.clock())

local function uuid()
	local suffix = ""
	for i = 1, 11 do
		suffix ..= alphabet[math.random(1, 36)]
	end

	return suffix
end

exports.uuid = uuid

function exports.makeUniqueId(prefix: string): string
	local suffix = uuid()
	local count = Boolean.toJSBoolean(prefixCounts:get(prefix)) and prefixCounts:get(prefix) or 1
	prefixCounts:set(prefix, count + 1)
	return ("%s:%s:%s"):format(prefix, tostring(count), suffix)
end

return exports