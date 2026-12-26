local symbols = require(script.Parent.symbols)

return function(...)
	local args = { ... }
	assert(#args > 1, "Mock Error: tuple only accepts more than 1 value.")

	return setmetatable({
		[symbols.isTuple] = true,
		values = args,
	}, {
		__tostring = function(self): string
			local texts = {}
			for _, arg in ipairs(args) do
				table.insert(texts, tostring(arg))
			end
			return "<Tuple values=[" .. table.concat(texts, ", ") .. "]>"
		end,
	})
end