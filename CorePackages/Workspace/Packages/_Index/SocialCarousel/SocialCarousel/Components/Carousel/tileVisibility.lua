local function tileVisibilityFraction(p: number, p2: number, p3: number, p4: number, p5: number): number -- 1 equivalent call inferred from this helper
	if p < 1 or p4 <= 0 or p3 <= 0 then
		return 0
	end

	local product = (p - 1) * (p4 + p5)
	local clamped = math.max(0, math.min(product + p4, p2 + p3) - math.max(product, p2))
	return clamped / p4
end

local function verticalVisibilityFraction(p: number, p2: number, p3: number, p4: number): number -- 1 equivalent call inferred from this helper
	if p2 <= 0 or p4 <= 0 then
		return 0
	end

	local clamped = math.max(0, math.min(p + p2, p3 + p4) - math.max(p, p3))
	return clamped / p2
end

local function isAtLeast70PercentVerticallyVisible(value: number, p: number, p2: number, p3: number): boolean
	return verticalVisibilityFraction(value, p, p2, p3) >= 0.7 -- inferred equivalent call
end

local function isAtLeast70PercentVisible(value: number, p: number, p2: number, p3: number, p4: number): boolean
	return tileVisibilityFraction(value, p, p2, p3, p4) >= 0.7 -- inferred equivalent call
end

return {
	MIN_VISIBLE_FRACTION = 0.7,
	tileVisibilityFraction = tileVisibilityFraction,
	verticalVisibilityFraction = verticalVisibilityFraction,
	isAtLeast70PercentVerticallyVisible = isAtLeast70PercentVerticallyVisible,
	isAtLeast70PercentVisible = isAtLeast70PercentVisible,
}