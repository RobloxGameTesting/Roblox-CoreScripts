local set = {}

local function isPascalCase(text: string): boolean -- 1 equivalent call inferred from this helper
	if set[text] then
		return true
	end

	if typeof(text) ~= "string" then
		return false
	end

	local char = text:sub(1, 1)
	local flag = char == char:upper()
	if flag then
		set[text] = true
	end
	return flag
end

local function mapServerBindingProps(items, dict)
	local v
	local list
	for k, item in items do
		local entry = dict[k]
		if entry ~= nil then
			v = v or {}
			v[entry] = item
		elseif isPascalCase(k) then -- inferred equivalent call
			list = list or {}
			table.insert(list, k)
		end
	end
	return v, list
end

return mapServerBindingProps