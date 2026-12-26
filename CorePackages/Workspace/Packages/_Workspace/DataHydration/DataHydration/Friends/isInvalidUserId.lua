return function(p): boolean
	if p == nil or tostring(p) == "" then
		return true
	end

	local number = tonumber(p)
	return number ~= nil and number <= 0
end