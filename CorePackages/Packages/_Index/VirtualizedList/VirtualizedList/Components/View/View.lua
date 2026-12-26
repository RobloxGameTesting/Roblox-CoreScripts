-- 3 of 3 functions are the same as in VirtualizedList 1.6.3 (jsdotlua/virtualized-list-lua, MIT) and take their names from there

local Packages = script.Parent.Parent.Parent.Parent

local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object

local React = require(Packages.React)
local Change = React.Change

local View = React.Component:extend("View")
function View:init(props)
	self.props = props
	self._nativeRef = self.props.nativeRef or React.createRef()
end

function View:render()
	local styleProps = if Array.isArray(self.props.style)
		then Array.reduce(self.props.style, function(a, b)
			return Object.assign(a, b)
		end, {})
		else self.props.style

	local props = Object.assign(table.clone(self.props), styleProps)

	self.nativeProps = {
		ref = self._nativeRef,

		BackgroundColor3 = props.BackgroundColor3,
		Name = props.Name or "View",
		Size = props.Size or UDim2.new(1, 0, 0, 0),
		AutomaticSize = props.AutomaticSize or Enum.AutomaticSize.Y,
		ZIndex = props.ZIndex or nil,
		LayoutOrder = props.LayoutOrder or nil,
		BorderSizePixel = props.BorderSizePixel or 0,
		BackgroundTransparency = props.BackgroundTransparency or 1,
		SelectionGroup = props.SelectionGroup,
		SelectionBehaviorLeft = props.SelectionBehaviorLeft,
		SelectionBehaviorRight = props.SelectionBehaviorRight,
		SelectionBehaviorUp = props.SelectionBehaviorUp,
		SelectionBehaviorDown = props.SelectionBehaviorDown,
		[Change.AbsoluteSize] = props.onLayout,
	}
	return React.createElement("Frame", self.nativeProps, self.props.children)
end

return View