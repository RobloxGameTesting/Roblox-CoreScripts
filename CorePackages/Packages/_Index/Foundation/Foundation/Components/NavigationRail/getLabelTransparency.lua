local function getLabelTransparency(x: number): number
	return math.clamp(x / 0.25, 0, 1)
end

return getLabelTransparency