-- 2 of 2 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local root = script.Parent.Parent.Parent
local Packages = root.Parent
local React = require(Packages.React)
local SceneView = require(script.Parent.Parent.SceneView)

local function SwitchView(props)
	local state = props.navigation.state
	local activeKey = state.routes[state.index].key
	local descriptor = props.descriptors[activeKey]
	local ChildComponent = descriptor.getComponent()

	return React.createElement(SceneView, {
		component = ChildComponent,
		navigation = descriptor.navigation,
		screenProps = props.screenProps,
	})
end

return SwitchView