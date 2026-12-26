local function findFirstDescendant(instance, className: string, callback)
	for _, descendant in instance:GetDescendants() do
		if descendant:IsA(className) and (callback == nil or callback(descendant)) then
			return descendant
		end
	end
	return nil
end

local function findAllDescendants(instance, className: string)
	local descendants = {}
	for _, descendant in instance:GetDescendants() do
		if descendant:IsA(className) then
			table.insert(descendants, descendant)
		end
	end
	return descendants
end

return {
	findFirstDescendant = findFirstDescendant,
	findAllDescendants = findAllDescendants,
}