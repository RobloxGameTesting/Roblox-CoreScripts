local symbols = require(script.Parent.symbols)
local Spy = require(script.Parent.Spy)

return function(callback)
	if type(callback) == "function" then
		local result = Spy.lookup(callback)
		if result then
			return result[symbols.Calls]
		end
		error("Calling getCalls on a non-spy function")
	end

	local v = rawget(callback, symbols.Calls)

	if v == nil then
		local metatable = getmetatable(callback)
		v = metatable[symbols.Calls]
	end

	if v == nil then
		error("Calling getCalls on a non-mock")
	end

	return v
end