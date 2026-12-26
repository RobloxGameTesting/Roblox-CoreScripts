local symbols = require(script.Parent.symbols)

return function(value, value2)
	local metatable = getmetatable(value)
	local v
	if value2 then
		v = { value = value2, calls = 0 }
	end

	metatable[symbols.SideEffect] = v
end