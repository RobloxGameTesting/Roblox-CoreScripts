local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local HeaderBarSlot = require(Foundation.Enums.HeaderBarSlot)

local context = React.createContext({ testId = "" })

local function HeaderBarProvider(props)
	local value = React.useMemo(
		function()
			return {
				testId = props.testId,
				slot = props.slot,
				leadingWidth = props.leadingWidth,
				trailingWidth = props.trailingWidth,
				onSideWidthChanged = props.onSideWidthChanged,
			}
		end,
		{
			props.testId,
			props.slot,
			props.leadingWidth,
			props.trailingWidth,
			props.onSideWidthChanged,
		}
	)

	return React.createElement(context.Provider, { value = value }, props.children)
end

return {
	Context = context,
	Provider = HeaderBarProvider,
}