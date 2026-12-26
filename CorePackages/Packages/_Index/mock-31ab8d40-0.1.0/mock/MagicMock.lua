local symbols = require(script.Parent.symbols)
local Spy = require(script.Parent.Spy)

local MagicMock = {}
local class = {}

function class:__index(key)
	local metatable = getmetatable(self)
	local none = metatable[symbols.Children][key]
	if none == nil then
		local magicMock = MagicMock.new()
		metatable[symbols.Children][key] = magicMock
		return magicMock
	elseif none == symbols.None then
		return nil
	end
	return none
end

function class:__newindex(key, value)
	local metatable = getmetatable(self)
	if type(value) == "function" then
		local _, v = Spy.new(value)
		value = v
	elseif value == nil then
		value = symbols.None
	end

	if key == symbols.ReturnValue then
		metatable[symbols.ReturnValue] = { value, n = 1 }
	else
		metatable[symbols.Children][key] = value
	end
end

function class:__call(...)
	local metatable = getmetatable(self)
	local state = {
		args = table.pack(...),
		result = metatable[symbols.ReturnValue],
	}
	if state.result == nil then
		local magicMock = MagicMock.new()
		state.result = { magicMock, n = 1 }
		metatable[symbols.ReturnValue] = state.result
	elseif state.result == symbols.None then
		state.result = { n = 1 }
	end
	table.insert(metatable[symbols.Calls], state)
	return table.unpack(state.result)
end

function MagicMock.new(p)
	local dict = {
		[symbols.Calls] = {},
		[symbols.Children] = {},
		[symbols.Lock] = p,
		[symbols.ReturnValue] = nil,
	}

	for k, v in pairs(class) do
		dict[k] = v
	end

	return setmetatable({}, dict)
end

return MagicMock