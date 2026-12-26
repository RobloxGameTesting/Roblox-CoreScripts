return function(descendant, name: string)
	local descendants = descendant:GetDescendants()
	table.insert(descendants, descendant)

	local descendants2 = {}
	for _, descendant2 in descendants do
		if descendant2.Name == name then
			table.insert(descendants2, descendant2)
		end
	end

	return descendants2
end