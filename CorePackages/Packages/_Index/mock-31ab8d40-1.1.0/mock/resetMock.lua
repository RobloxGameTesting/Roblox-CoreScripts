local symbols = require(script.Parent.symbols)

local function resetMock(value, dict)
	local metatable = getmetatable(value)
	metatable[symbols.Calls] = {}

	for _, v in pairs(metatable[symbols.Children]) do
		if not dict[v] then
			dict[v] = true
			resetMock(v, dict)
		end
	end
end

return function(p)
	local v = {}
	resetMock(p, v)
end