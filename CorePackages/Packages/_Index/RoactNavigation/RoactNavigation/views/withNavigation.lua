-- 5 of 5 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local views = script.Parent
local root = views.Parent
local Packages = root.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local Object = LuauPolyfill.Object
local React = require(Packages.React)
local NavigationContext = require(views.NavigationContext)
local invariant = require(root.utils.invariant)

local function isComponent(component): boolean -- 1 equivalent call inferred from this helper
	local valueType = type(component)
	return valueType == "function" or valueType == "table"
end

return function(component, config)
	assert(isComponent(component), "withNavigation must be called with a Roact component (stateful or functional)") -- inferred equivalent call
	local configValue = Object.assign({ forwardRef = true }, config)

	return function(props)
		local navigationProp = props.navigation
		return React.createElement(NavigationContext.Consumer, {
			render = function(navigationContext)
				local navigation = navigationProp or navigationContext
				invariant(
					navigation,
					"withNavigation and withNavigationFocus can only be used on a view hierarchy of a navigator. The wrapped component is unable to get access to navigation from props or context."
				)

				return React.createElement(
					component,
					Object.assign(table.clone(props), {
						navigation = navigation,
						ref = if configValue.forwardRef then props.onRef else Object.None,
					})
				)
			end,
		})
	end
end