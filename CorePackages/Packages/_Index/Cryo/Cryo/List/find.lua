-- 1 of 1 functions is the same as in Cryo 1.1.0 (Roblox/cryo, MIT) and takes its names from there

local function find(list, value): number?
	for i = 1, #list do
		if list[i] == value then
			return i
		end
	end
	return nil
end

return find