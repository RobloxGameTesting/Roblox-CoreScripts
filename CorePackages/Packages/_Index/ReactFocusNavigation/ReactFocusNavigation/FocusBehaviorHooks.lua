-- 4 of 4 functions are the same as in ReactFocusNavigation 2.2.0 (Roblox/focus-navigation, MIT) and take their names from there

local Packages = script.Parent.Parent
local FocusNavigation = require(Packages.FocusNavigation)
local FocusBehaviors = require(Packages.FocusBehaviors)
local React = require(Packages.React)

local default = FocusBehaviors.default
local mostRecent = FocusBehaviors.mostRecent
local mostRecentOrDefault = FocusBehaviors.mostRecentOrDefault

local useContainerFocusBehavior = require(script.Parent.useContainerFocusBehavior)

local function useDefaultFocusBehavior(innerContainerRef)
	local guiObject, setGuiObject = React.useState(nil)

	local behavior = React.useMemo(function()
		return default(guiObject)
	end, { guiObject })

	local containerRef = useContainerFocusBehavior(behavior, innerContainerRef)

	return setGuiObject, containerRef
end

local function useMostRecentFocusBehavior(innerContainerRef)
	local behavior = React.useMemo(mostRecent, {})

	return useContainerFocusBehavior(behavior, innerContainerRef)
end

local function useMostRecentOrDefaultFocusBehavior(innerContainerRef)
	local guiObject, setGuiObject = React.useState(nil)

	local behavior = React.useMemo(function()
		return mostRecentOrDefault(guiObject)
	end, { guiObject })

	local containerRef = useContainerFocusBehavior(behavior, innerContainerRef)

	return setGuiObject, containerRef
end

return {
	useDefaultFocusBehavior = useDefaultFocusBehavior,
	useMostRecentFocusBehavior = useMostRecentFocusBehavior,
	useMostRecentOrDefaultFocusBehavior = useMostRecentOrDefaultFocusBehavior,
}