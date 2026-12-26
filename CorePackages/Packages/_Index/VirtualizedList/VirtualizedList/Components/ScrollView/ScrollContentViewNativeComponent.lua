-- 2 of 2 functions are the same as in VirtualizedList 1.6.3 (jsdotlua/virtualized-list-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent.Parent
local Packages = srcWorkspace.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object

local React = require(Packages.React)
local Change = React.Change

local ScrollContentViewNativeComponent = React.Component:extend("ScrollContentViewNativeComponent")

function ScrollContentViewNativeComponent:init(props)
	self.props = props
end

function ScrollContentViewNativeComponent:render()
	local styleProps = if Array.isArray(self.props.style)
		then Array.reduce(self.props.style, function(a, b)
			return Object.assign(a, b)
		end, {})
		else self.props.style

	local nativeProps = Object.assign({
		Name = "RCTScrollContentView",
		[Change.AbsoluteSize] = self.props.onLayout,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 0),
	}, if self.props.AutomaticSize then { AutomaticSize = self.props.AutomaticSize } else nil, styleProps)

	return React.createElement("Frame", nativeProps, self.props.children)
end

return ScrollContentViewNativeComponent