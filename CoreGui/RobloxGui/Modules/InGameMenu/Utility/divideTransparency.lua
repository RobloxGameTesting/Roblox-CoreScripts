local function divideTransparency(p: number, p2)
	return 1 - (1 - p) / p2
end

return divideTransparency