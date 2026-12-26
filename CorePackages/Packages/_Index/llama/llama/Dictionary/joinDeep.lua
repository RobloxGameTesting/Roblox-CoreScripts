-- 2 of 2 functions are the same as in llama 1.0.0 (freddylist/llama, MIT) and take their names from there

local None = require(script.Parent.Parent.None)
local copyDeep = require(script.Parent.copyDeep)

local function joinDeep(...)
	local new = {}

	for dictionaryIndex = 1, select("#", ...) do
		local dictionary = select(dictionaryIndex, ...)

		if dictionary then
			for k, value in pairs(dictionary) do
				if value == None then
					new[k] = nil
				elseif type(value) == "table" then
					if new[k] == nil or type(new[k] ~= "table") then
						new[k] = copyDeep(value)
					else
						new[k] = joinDeep(new[k], value)
					end
				else
					new[k] = value
				end
			end
		end
	end

	return new
end

return joinDeep