local symbols = require(script.Parent.symbols)

return function(value): boolean
	local metatable = getmetatable(value)
	if metatable then
		return metatable[symbols.isMagicMock] ~= nil
	end

	return false
end