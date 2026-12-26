local function resolveNavigationTarget(action)
	if type(action) ~= "table" then
		return nil
	end

	if type(action.action) == "table" and action.action.routeName then
		return action.action.routeName
	end
	if action.routeName then
		return action.routeName
	end
	if type(action.actions) == "table" and action.index then
		return resolveNavigationTarget(action.actions[action.index])
	end
	return nil
end

return resolveNavigationTarget