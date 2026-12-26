-- 1 of 1 functions is the same as in Shared 17.3.14 (Roblox/react-luau, MIT) and takes its names from there

local Roblox = {}

function Roblox.named(name)
	assert(type(name) == "string", "Symbols must be created using a string name!")

	local self = newproxy(true)

	local wrappedName = string.format("Symbol(%s)", name)

	getmetatable(self).__tostring = function(): string
		return wrappedName
	end

	return self
end

return Roblox