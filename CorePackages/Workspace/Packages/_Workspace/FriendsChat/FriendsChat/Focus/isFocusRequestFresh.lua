local function isFocusRequestFresh(p: number?, p2: number, p3: number): boolean
	if p == nil then
		return false
	end
	return p3 >= p2 - p
end

return isFocusRequestFresh