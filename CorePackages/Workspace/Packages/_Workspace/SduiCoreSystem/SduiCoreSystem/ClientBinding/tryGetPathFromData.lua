local function tryGetPathFromData(p, list, value: number?)
	if p == nil or list == nil then
		return false, nil
	end
	local v = p
	for i = value or 1, #list do
		local item = list[i]
		if v == nil then
			return false, nil
		end
		v = v[item]
	end
	return v ~= nil, v
end
return tryGetPathFromData