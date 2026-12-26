local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Dash = require(parent.Dash)
local React = require(parent.React)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local getGridSizeTag = require(Foundation.Utility.getGridSizeTag)
local withDefaults = require(Foundation.Utility.withDefaults)

local options = {
	size = 1,
	testId = "--foundation-grid--cell",
}

local function GridCell(p, ref)
	local result = withDefaults(p, options)
	local omit = Dash.omit(result, { "size" })

	local gridSizeTag = React.useMemo(function()
		return getGridSizeTag(result.size)
	end, { result.size })

	return React.createElement(
		View,
		Dash.assign(omit, {
			tag = table.concat({ gridSizeTag, result.tag }, " "),
			ref = ref,
		}),
		result.children
	)
end

return React.memo(React.forwardRef(GridCell))