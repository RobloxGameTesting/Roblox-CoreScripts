local function getProperty(descendant, key) -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return descendant[key]
	end)

	return success == true and result or nil
end

local function propertyMatch(descendant, items): boolean
	for k, item in pairs(items) do
		if getProperty(descendant, k) ~= item then -- inferred equivalent call
			return false
		end
	end

	return true
end

local function findFirstInstance(instance, items)
	for _, descendant in ipairs(instance:GetDescendants()) do
		if propertyMatch(descendant, items) then
			return descendant
		end
	end

	return nil
end

return findFirstInstance