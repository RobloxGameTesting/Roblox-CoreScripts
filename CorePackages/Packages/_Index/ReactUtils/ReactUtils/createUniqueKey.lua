local function createUniqueKey()
	local dict = {}

	return function(key)
		if dict[key] == nil then
			dict[key] = 1
			return key
		end

		while true do
			dict[key] += 1
			local text = `{key}_{dict[key]}`

			if dict[text] == nil then
				return text
			end
		end
	end
end

return createUniqueKey