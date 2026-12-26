-- 1 of 1 functions is the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and takes its names from there

return function(navigation)
	if not navigation then
		return {}
	end

	if not navigation._childrenNavigation then
		navigation._childrenNavigation = {}
	end

	local childrenNavigationCache = navigation._childrenNavigation

	local childKeys = {}
	for _, route in navigation.state.routes or {} do
		childKeys[route.key] = true
	end

	if not navigation.state.isTransitioning then
		for cacheKey, _ in childrenNavigationCache do
			if not childKeys[cacheKey] then
				childrenNavigationCache[cacheKey] = nil
			end
		end
	end

	return navigation._childrenNavigation
end