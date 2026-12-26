local function getTileRowInSort(p: number?, p2: number?, p3: number?): number?
	if not p or not p2 or not p3 or p3 == 0 then
		return nil
	end
	return p2 + math.ceil(p / p3) - 1
end

return getTileRowInSort