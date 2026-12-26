local function deepCopy(items, options)
	if type(items) ~= "table" then
		return items
	end

	if options and options[items] then
		return options[items]
	end

	local options2 = options or {}
	local self = setmetatable({}, getmetatable(items))
	options2[items] = self
	for k, item in pairs(items) do
		self[deepCopy(k, options2)] = deepCopy(item, options2)
	end
	return self
end

return deepCopy