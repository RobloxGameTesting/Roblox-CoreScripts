-- 2 of 2 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local views = script.Parent
local root = views.Parent
local Packages = root.Parent

local React = require(Packages.React)
local NavigationContext = require(views.NavigationContext)

local SceneView = React.PureComponent:extend("SceneView")

function SceneView:render()
	local screenProps = self.props.screenProps
	local component = self.props.component
	local navigation = self.props.navigation

	return React.createElement(NavigationContext.Provider, { value = navigation }, {
		Scene = React.createElement(component, {
			screenProps = screenProps,
			navigation = navigation,
		}),
	})
end

return SceneView