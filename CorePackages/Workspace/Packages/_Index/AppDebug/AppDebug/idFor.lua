local count = 1
local object = setmetatable({}, { __mode = "k" })

local function idFor(key)
	if key == nil then
		return 0
	end
	local v = object[key]
	if not v then
		v = count
		count += 1
		object[key] = v
	end
	return v
end

return idFor