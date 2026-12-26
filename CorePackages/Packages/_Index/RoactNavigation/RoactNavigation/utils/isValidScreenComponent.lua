-- 1 of 1 functions is the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and takes its names from there

return function(screenComponent): boolean
	local componentType = type(screenComponent)
	return componentType == "function" or componentType == "table" and type(screenComponent.render) == "function"
end