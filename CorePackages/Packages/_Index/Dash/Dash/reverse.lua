-- 1 of 1 functions is the same as in Dash 3.3.1 (Roblox/dash, MIT) and takes its names from there

local insert = table.insert

local function reverse(input)
	local output = {}
	for i = #input, 1, -1 do
		insert(output, input[i])
	end
	return output
end
return reverse