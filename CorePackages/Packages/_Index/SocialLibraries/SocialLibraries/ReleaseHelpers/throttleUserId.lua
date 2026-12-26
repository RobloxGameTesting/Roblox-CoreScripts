return function(p): boolean
	local v = p.userId % 100 + 1
	return v <= p.throttle
end