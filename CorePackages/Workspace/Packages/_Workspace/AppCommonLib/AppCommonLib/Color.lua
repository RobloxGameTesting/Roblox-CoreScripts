local Color = {}

function Color.RgbFromHex(p)
	assert(p >= 0 and p <= 16777215, "RgbFromHex: Out of range")

	local remainder = p % 256
	p = (p - remainder) / 256
	local remainder2 = p % 256
	p = (p - remainder2) / 256

	return p, remainder2, remainder
end

function Color.Color3FromHex(p): Color3
	return Color3.fromRGB(Color.RgbFromHex(p))
end

return Color