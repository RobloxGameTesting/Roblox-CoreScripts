local RequiredAction = {
	Unknown = "Unknown",
	PlusMembershipRequired = "PlusMembershipRequired",
}

local set = {}
for _, key in pairs(RequiredAction) do
	set[key] = true
end

function RequiredAction.fromValue(key: string?): string?
	if key == nil or not set[key] then
		return nil
	end

	return key
end

function RequiredAction.fromValues(items)
	if type(items) ~= "table" then
		return nil
	end

	local requiredActions = {}
	for _, item in items do
		local requiredAction = RequiredAction.fromValue(item)
		if requiredAction == nil then
			return nil
		end
		table.insert(requiredActions, requiredAction)
	end
	return requiredActions
end

return RequiredAction