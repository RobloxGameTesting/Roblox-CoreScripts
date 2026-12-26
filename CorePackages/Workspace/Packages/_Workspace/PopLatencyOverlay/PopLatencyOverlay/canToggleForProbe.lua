local function canToggleForProbe(object, flag): boolean
	if not object then
		return not flag
	end

	local success, result = pcall(function()
		return object:IsEnabled()
	end)

	if not success then
		return not flag
	end

	return result == true
end

return canToggleForProbe