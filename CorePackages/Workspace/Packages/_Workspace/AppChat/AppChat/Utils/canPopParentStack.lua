local function canPopParentStack(p): boolean
	if not p or not p._dangerouslyGetParent then
		return false
	end
	local dangerouslyGetParent = p._dangerouslyGetParent()
	local state = dangerouslyGetParent and dangerouslyGetParent.state
	if not state or not state.routes then
		return false
	end
	return #state.routes > 1
end

return canPopParentStack