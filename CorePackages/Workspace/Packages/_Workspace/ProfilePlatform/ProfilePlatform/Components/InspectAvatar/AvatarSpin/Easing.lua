local Easing = {}

function Easing.smoothstep(p: number, p2: number, p3: number): number
	local clamped = math.clamp((p3 - p) / (p2 - p), 0, 1)
	return clamped * clamped * (3 - clamped * 2)
end

return Easing