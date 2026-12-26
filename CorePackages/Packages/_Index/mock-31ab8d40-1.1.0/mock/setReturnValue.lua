local symbols = require(script.Parent.symbols)

return function(value, p)
	local metatable = getmetatable(value)
	metatable[symbols.ReturnValue] = { p }
end