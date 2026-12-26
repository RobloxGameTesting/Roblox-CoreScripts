return function(...)
	local args = { ... }
	local len = #args

	if len == 0 then
		return function(p)
			return p
		end
	end

	local v = args[1]
	for i = 2, len do
		local arg = args[i]
		local fn = v
		v = function(...)
			return fn(arg(...))
		end
	end
	return v
end