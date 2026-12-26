local function getLineHeights(p)
	local product = p.FontSize * p.LineHeight
	local offset = UDim.new(0, (product - p.FontSize) / 2).Offset
	return p.FontSize + 2 * offset, math.round(product)
end

return getLineHeights