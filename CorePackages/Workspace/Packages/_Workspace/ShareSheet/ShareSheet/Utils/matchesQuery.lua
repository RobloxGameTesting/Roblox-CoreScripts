local function matchesQuery(pattern: string, ...): boolean
	for _, text in { ... } do
		if string.find(string.lower(text), pattern, 1, true) ~= nil then
			return true
		end
	end
	return false
end

return matchesQuery