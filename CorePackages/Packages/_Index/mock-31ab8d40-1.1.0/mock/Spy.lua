local symbols = require(script.Parent.symbols)
local isAMagicMock = require(script.Parent.isAMagicMock)

local Spy = {}
Spy.__index = Spy
function Spy:__call(...)
	return self.inner(...)
end

local dict = {}
setmetatable(dict, { __mode = "kv" })

function Spy.new(callback)
	local self = {
		[symbols.isSpy] = true,
		[symbols.Calls] = {},
	}
	setmetatable(self, Spy)

	local function inner(...)
		local v = {
			args = table.pack(...),
			result = table.pack(callback(...)),
		}
		table.insert(self[symbols.Calls], v)
		return table.unpack(v.result)
	end

	self.inner = inner
	dict[inner] = self

	return self, inner
end

function Spy.lookup(key)
	return dict[key]
end

function Spy.is(value): boolean
	if not isAMagicMock(value) then
		return type(value) == "table" and value[symbols.isSpy] ~= nil
	end

	return false
end

return Spy