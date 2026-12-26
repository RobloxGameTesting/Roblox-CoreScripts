local function ceilToEven(x: number): number -- 1 equivalent call inferred from this helper
	local v = math.ceil(x)
	if v % 2 == 1 then
		v += 1
	end
	return math.max(0, v)
end

return function(x: number)
	return ceilToEven(x * 3 / 4) -- inferred equivalent call
end