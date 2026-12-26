-- 1 of 1 functions is the same as in Dash 3.3.1 (Roblox/dash, MIT) and takes its names from there

local function get(object, path, defaultValue)
	if object == nil then
		return defaultValue
	end

	local current = object

	for _, key in path do
		if type(current) ~= "table" then
			return defaultValue
		end

		current = current[key]

		if current == nil then
			return defaultValue
		end
	end

	return current
end

return get