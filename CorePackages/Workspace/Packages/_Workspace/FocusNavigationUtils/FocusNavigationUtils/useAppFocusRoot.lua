local FocusNavigationUtils = script:FindFirstAncestor("FocusNavigationUtils")
local parent = FocusNavigationUtils.Parent

local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local Cryo = require(parent.Cryo)
local Navigation = require(parent.Navigation)

local useFocusRoot = require(FocusNavigationUtils.useFocusRoot)
local useDefaultAppEventHandlers = require(FocusNavigationUtils.useDefaultAppEventHandlers)
local FocusNavigationDefaultEventMap = require(FocusNavigationUtils.FocusNavigationDefaultEventMap)

local v = {}

local function useAppFocusRoot(data)
	local customEventHandlers = data.customEventHandlers or v
	local customEventMap = data.customEventMap or v
	local navigationFocus = Navigation.useNavigationFocus()

	local defaultAppEventHandlers = useDefaultAppEventHandlers()
	local eventHandlers = Cryo.Dictionary.union(defaultAppEventHandlers, customEventHandlers)
	local eventMap = Cryo.Dictionary.union(FocusNavigationDefaultEventMap, customEventMap)

	local isFocusable = (data.isFocusable == nil or data.isFocusable) and (navigationFocus == nil or navigationFocus)

	local isAutoFocusRoot = data.isAutoFocusRoot ~= nil and data.isAutoFocusRoot

	local union = Cryo.Dictionary.union(data, {
		customEventHandlers = Cryo.None,
		eventHandlers = eventHandlers,
		eventMap = eventMap,
		isFocusable = isFocusable,
		isAutoFocusRoot = isAutoFocusRoot,
	})
	return useFocusRoot(union)
end

return useAppFocusRoot