return function(descendant, className: string)
	local success = pcall(Instance.new, className)
	assert(success, `{className} does not exist. Did you make a typo?`)

	local descendants = descendant:GetDescendants()
	table.insert(descendants, descendant)

	local descendants2 = {}
	for _, descendant2 in descendants do
		if descendant2:IsA(className) then
			table.insert(descendants2, descendant2)
		end
	end

	return descendants2
end