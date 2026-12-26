local function blendTransparencies(a: number?, b: number?): number
	if a == nil then
		return b or 0
	elseif b == nil then
		return a or 0
	end
	return 1 - (1 - a) * (1 - b)
end

return blendTransparencies