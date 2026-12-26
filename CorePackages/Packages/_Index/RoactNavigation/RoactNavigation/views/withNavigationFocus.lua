-- 7 of 7 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local views = script.Parent
local root = views.Parent
local Packages = root.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local Object = LuauPolyfill.Object
local React = require(Packages.React)
local Events = require(root.Events)
local withNavigation = require(views.withNavigation)

local function isComponent(component): boolean -- 1 equivalent call inferred from this helper
	local valueType = type(component)
	return valueType == "function" or valueType == "table"
end

return function(component)
	assert(isComponent(component), "withNavigationFocus must be called with a Roact component (stateful or functional)") -- inferred equivalent call
	local NavigationFocusComponent = React.Component:extend("NavigationFocusComponent")

	function NavigationFocusComponent:init()
		self.state = {
			isFocused = self.props.navigation.isFocused(),
		}
	end

	function NavigationFocusComponent:didMount()
		local navigation = self.props.navigation

		self.subscriptions = {
			navigation.addListener(Events.WillFocus, function()
				self:setState({ isFocused = true })
			end),
			navigation.addListener(Events.WillBlur, function()
				self:setState({ isFocused = false })
			end),
		}
	end

	function NavigationFocusComponent:willUnmount()
		for _, subscription in self.subscriptions do
			subscription.remove()
		end
	end

	function NavigationFocusComponent:render()
		return React.createElement(
			component,
			Object.assign(table.clone(self.props), { isFocused = self.state.isFocused })
		)
	end

	return withNavigation(NavigationFocusComponent, { forwardRef = false })
end