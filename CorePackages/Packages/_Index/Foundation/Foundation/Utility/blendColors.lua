local Foundation = script:FindFirstAncestor("Foundation")

local Types = require(Foundation.Components.Types)

local function blendColors(p, p2)
	local remaining = 1 - (p2.Transparency or 0)
	local remaining2 = 1 - (p.Transparency or 0)

	if remaining == 1 or remaining2 == 0 or p.Color3 == nil then
		return p2
	end

	if remaining == 0 then
		return p
	end

	local remaining3 = 1 - remaining

	local sum = remaining + remaining2 * remaining3

	local v = sum > 0 and 1 / sum or 0

	local r = (p2.Color3.R * remaining + p.Color3.R * (remaining2 * remaining3)) * v

	local g = (p2.Color3.G * remaining + p.Color3.G * (remaining2 * remaining3)) * v

	local b = (p2.Color3.B * remaining + p.Color3.B * (remaining2 * remaining3)) * v

	return {
		Color3 = Color3.new(r, g, b),
		Transparency = 1 - sum,
	}
end

return blendColors