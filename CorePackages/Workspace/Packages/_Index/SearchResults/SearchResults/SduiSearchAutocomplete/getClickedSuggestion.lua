local function getClickedSuggestion(p, callback, prefix: string, searchQuery: string, key: number)
	if p == nil or p.prefix ~= prefix then
		return nil
	end
	local result = callback(p)
	if result == nil then
		return nil
	end
	local entry = result.entries[key]
	if entry == nil or entry.searchQuery ~= searchQuery then
		return nil
	end
	return { entries = result.entries, entry = entry }
end

return getClickedSuggestion