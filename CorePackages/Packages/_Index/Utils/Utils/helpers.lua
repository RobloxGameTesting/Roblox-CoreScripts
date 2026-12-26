local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Error = LuauPolyfill.Error
local Object = LuauPolyfill.Object

local Helpers = {}

local GraphQL = require(Package.GraphQL)
local parse = GraphQL.parse

local LuauRegExp = require(Package.LuauRegExp)

function Helpers.asArray(p)
	return if Boolean.toJSBoolean(Array.isArray(p)) then p elseif Boolean.toJSBoolean(p) then { p } else {}
end

local luauRegExp = LuauRegExp("\\.[a-zA-Z0-9]+$")

function Helpers.isDocumentString(value)
	if typeof(value) ~= "string" then
		return false
	end

	if Boolean.toJSBoolean(luauRegExp:test(value)) then
		return false
	end

	local success, result = pcall(function(): boolean
		parse(value)
		return true
	end)
	if not success then
		return false
	end
	return result
end

local luauRegExp2 = LuauRegExp("[‘“!%^<=>`]")

function Helpers.isValidPath(path): boolean
	return typeof(path) == "string" and not Boolean.toJSBoolean(luauRegExp2:test(path))
end

local function compareStrings(a, b): number -- 1 equivalent call inferred from this helper
	if tostring(a) < tostring(b) then
		return -1
	end

	if tostring(a) > tostring(b) then
		return 1
	end

	return 0
end
Helpers.compareStrings = compareStrings

local function nodeToString(data)
	local v
	if Array.indexOf(Object.keys(data), "alias") ~= -1 then
		v = if typeof(data.alias) == "table" then data.alias.value else nil
	end

	if v == nil and Array.indexOf(Object.keys(data), "name") ~= -1 then
		v = if typeof(data.name) == "table" then data.name.value else nil
	end

	if v == nil then
		v = data.kind
	end

	return v
end
Helpers.nodeToString = nodeToString
function Helpers.compareNodes(data, data2, callback)
	local result = nodeToString(data)
	local result2 = nodeToString(data2)
	if typeof(callback) == "function" then
		return callback(result, result2)
	end

	return compareStrings(result, result2) -- inferred equivalent call
end

function Helpers.isSome(p): boolean
	return p ~= nil and p ~= Object.None
end

function Helpers.assertSome(p, p2: string?): boolean
	local v = if p2 ~= nil then p2 else "Value should be something"
	if p == nil then
		error(Error.new(v))
	end

	return true
end

return Helpers