local symbols = require(script.Parent.symbols)

local Spy = {}
Spy.__index = Spy

local dict = {}
setmetatable(dict, { __mode = "kv" })

function Spy.new(callback)
	local self = { [symbols.Calls] = {} }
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

return Spy