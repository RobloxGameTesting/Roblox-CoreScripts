-- 1 of 1 functions is the same as in Dash 3.3.1 (Roblox/dash, MIT) and takes its names from there

local insert = table.insert

local function slice(input, left: number?, right: number?)
	local output = {}

	local left2 = left or 1
	local limit = right or #input

	if left2 < 0 then
		left2 = #input + left2
	end
	if limit and limit < 0 then
		limit = #input + limit
	end
	for i = left2, limit do
		insert(output, input[i])
	end
	return output
end

return slice