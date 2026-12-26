local TypeRegistry = {}
TypeRegistry.__index = TypeRegistry

local message = require(script.Parent.message)

function TypeRegistry.new(types)
	local types2 = {}

	for _, kind in types do
		types2[kind.descriptor.fullName] = kind
	end

	return setmetatable({ _types = types2 }, TypeRegistry)
end

function TypeRegistry:findMessage(key: string)
	return self._types[key]
end

function TypeRegistry:register(kind)
	self._types[kind.descriptor.fullName] = kind
end

local typeRegistry = TypeRegistry.new({})

return {
	TypeRegistry = TypeRegistry,
	default = typeRegistry,
}