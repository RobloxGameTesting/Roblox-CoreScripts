return function(p): string
	local texts = {}
	for i = 1, p.n do
		if type(p[i]) == "string" then
			table.insert(texts, '"' .. p[i] .. '"')
		else
			table.insert(texts, tostring(p[i]))
		end
	end
	return "{" .. table.concat(texts, ", ") .. "}"
end