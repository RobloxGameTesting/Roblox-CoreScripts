return function(x: number): number
	local v = x + 1
	if v >= 9007199254740992 then
		return 0
	end
	return v
end