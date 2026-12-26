local function fillRequestedNames(items, texts)
	local texts2 = {}
	for _, text in texts do
		if string.sub(text, 1, 6) == "names." then
			table.insert(texts2, string.sub(text, 7))
		end
	end
	if items == nil or #texts2 == 0 then
		return items
	end

	local clones = {}
	for _, item in items do
		local clone = if type(item.names) == "table" then table.clone(item.names) else {}
		for _, text in texts2 do
			if type(clone[text]) ~= "string" then
				clone[text] = ""
			end
		end
		local clone2 = table.clone(item)
		clone2.names = clone
		table.insert(clones, clone2)
	end
	return clones
end

return fillRequestedNames