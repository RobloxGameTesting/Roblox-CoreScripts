local FocusNavigationUtils = script:FindFirstAncestor("FocusNavigationUtils")
local parent = FocusNavigationUtils.Parent
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local Cryo = require(parent.Cryo)
local Navigation = require(parent.Navigation)

local useAppFocusRoot = require(script.Parent.useAppFocusRoot)
local BaseFocusRoot = require(FocusNavigationUtils.BaseFocusRoot)
local FFlagFocusRootUseHooks = require(script.Parent.FFlagFocusRootUseHooks)

local FocusRoot = require(FocusNavigationUtils.FocusRoot)
local useDefaultAppEventHandlers = require(FocusNavigationUtils.useDefaultAppEventHandlers)
local FocusNavigationDefaultEventMap = require(FocusNavigationUtils.FocusNavigationDefaultEventMap)

local v = {}

local function AppFocusRoot(props)
	if FFlagFocusRootUseHooks then
		local ref = useAppFocusRoot(props)

		return React.createElement(BaseFocusRoot, {
			ref = ref,
			isIsolated = props.isIsolated,
			frameProps = props.frameProps,
		}, props.children)
	end
	local customEventHandlers = props.customEventHandlers or v
	local customEventMap = props.customEventMap or v
	local navigationFocus = Navigation.useNavigationFocus()

	local defaultAppEventHandlers = useDefaultAppEventHandlers()
	local eventHandlers = Cryo.Dictionary.union(defaultAppEventHandlers, customEventHandlers)
	local eventMap = Cryo.Dictionary.union(FocusNavigationDefaultEventMap, customEventMap)

	local isFocusable = (props.isFocusable == nil or props.isFocusable) and (navigationFocus == nil or navigationFocus)

	local isAutoFocusRoot = props.isAutoFocusRoot ~= nil and props.isAutoFocusRoot

	local props2 = Cryo.Dictionary.union(props, {
		customEventHandlers = Cryo.None,
		eventHandlers = eventHandlers,
		eventMap = eventMap,
		isFocusable = isFocusable,
		isAutoFocusRoot = isAutoFocusRoot,
	})
	return React.createElement(FocusRoot, props2, props.children)
end

return AppFocusRoot