local function composeRefs(...)
	local args = { ... }
	return function(current)
		for _, arg in args do
			if type(arg) == "function" then
				arg(current)
			elseif type(arg) == "table" then
				arg.current = current
			end
		end
	end
end

return composeRefs