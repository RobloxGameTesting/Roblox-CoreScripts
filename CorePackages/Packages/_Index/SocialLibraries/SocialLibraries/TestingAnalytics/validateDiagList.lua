local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local dependencies = require(SocialLibraries.dependencies)
local llama = dependencies.llama
local isEnum = require(script.Parent.Parent.Utils.isEnum)
local t = dependencies.t
local formatKeyValidationError = require(script.Parent.formatKeyValidationError)
local formatErrorForIncorrectKey = require(script.Parent.formatErrorForIncorrectKey)

local formattedError = formatErrorForIncorrectKey(t.strictInterface({
	name = t.any,
	counter = t.optional(t.any),
}))

return function(p): boolean
	llama.Dictionary.map(p, function(p, p2)
		local v = if isEnum(p2) then p2.rawValue() else p2

		assert(type(p.name) == "string", formatKeyValidationError("name", "a string", v))
		assert(
			type(p.counter) == "number" or p.counter == nil,
			formatKeyValidationError("counter", "nil or a number", v)
		)

		assert(formattedError(p, v))
	end)

	return true
end