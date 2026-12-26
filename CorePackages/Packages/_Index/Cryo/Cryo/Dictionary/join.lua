-- 2 of 2 functions are the same as in Cryo 1.1.0 (Roblox/cryo, MIT) and take their names from there

local None = require(script.Parent.Parent.None)

local function join(...)
	local argCount = select("#", ...)
	local new

	if argCount == 0 then
		new = {}
	elseif argCount == 1 then
		local new = table.clone(...)
		setmetatable(new, nil)
		return new
	else
		new = table.clone(select(1, ...))
		setmetatable(new, nil)

		for i = 2, argCount do
			local source = select(i, ...)

			for key, value in pairs(source) do
				if value == None then
					new[key] = nil
				else
					new[key] = value
				end
			end
		end
	end
	return new
end

return join