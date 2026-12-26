local function describeProblematicProperties(items, dict): string
	local list = {}
	for _, item in items do
		local v = if dict then dict[item] else nil
		if v == 0 then
			table.insert(list, `{item} (must be empty)`)
		elseif v ~= nil then
			table.insert(list, `{item} (limit {v} bytes)`)
		else
			table.insert(list, item)
		end
	end
	return table.concat(list, ", ")
end

return describeProblematicProperties