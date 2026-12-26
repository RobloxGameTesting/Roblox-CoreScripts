local Package = script.Parent.Parent
local Symbol = require(Package.Symbols.Symbol)
local strict = require(Package.strict)

local function createEnum(value: string, list)
	assert(typeof(value) == "string", "Bad argument #1, expected string")
	assert(typeof(list) == "table", "Bad argument #2, expected list of values")

	local class = {}

	for _, item in ipairs(list) do
		assert(item ~= "isMember", "Shadowing 'isMember' function is not allowed")
		assert(typeof(item) == "string", "Only string names are supported for enum types")

		local result = Symbol.named(item)
		local text = ("%s.%s"):format(value, item)
		getmetatable(result).__tostring = function(): string
			return text
		end

		class[item] = result
	end

	function class.isMember(p): boolean
		if typeof(p) ~= "userdata" then
			return false
		end

		for _, v in pairs(class) do
			if p == v then
				return true
			end
		end

		return false
	end

	local proxy = newproxy(true)
	getmetatable(proxy).__index = class

	return strict(class, value)
end

return createEnum