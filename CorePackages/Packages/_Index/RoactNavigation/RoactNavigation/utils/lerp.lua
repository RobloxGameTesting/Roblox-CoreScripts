local function lerp(p, p2, t)
	return p * (1 - t) + p2 * t
end

return lerp