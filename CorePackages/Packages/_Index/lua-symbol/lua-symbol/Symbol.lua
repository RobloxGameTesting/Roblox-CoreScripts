-- 3 of 3 functions are the same as in RoactRodux 0.5.1 (Roblox/roact-rodux, Apache-2.0) and take their names from there

local Symbol = {}

function Symbol.named(name)
	assert(type(name) == "string", "Symbols must be created using a string name!")

	local self = newproxy(true)

	local wrappedName = ("Symbol(%s)"):format(name)

	getmetatable(self).__tostring = function(): string
		return wrappedName
	end

	return self
end

function Symbol.unnamed()
	local self = newproxy(true)

	getmetatable(self).__tostring = function(): string
		return "Unnamed Symbol"
	end

	return self
end

return Symbol