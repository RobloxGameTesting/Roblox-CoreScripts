local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Breakpoint = require(Foundation.Enums.Breakpoint)
local Flags = require(Foundation.Utility.Flags)
local HeaderBarContext = require(Foundation.Components.HeaderBar.HeaderBarContext)
local HeaderBarSlot = require(Foundation.Enums.HeaderBarSlot)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local constants = require(Foundation.Components.HeaderBar.constants)
local useViewportBreakpoint = require(Foundation.Providers.Responsive.Hooks.useViewportBreakpoint)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local options = {
	hasBackground = true,
	testId = "--foundation-header-bar",
}

local function HeaderBar(p)
	local result = withDefaults(p, options)

	local viewportBreakpoint = useViewportBreakpoint()

	if Flags.FoundationHeaderBarSlotSizing then
		local state, setState = React.useState({
			leading = 0,
			trailing = 0,
		})

		local onSideWidthChanged = React.useCallback(function(p, p2: number)
			setState(function(p3)
				local leading = if p == HeaderBarSlot.Leading then p2 else p3.leading
				local trailing = if p == HeaderBarSlot.Trailing then p2 else p3.trailing

				if leading == p3.leading and trailing == p3.trailing then
					return p3
				end

				return {
					leading = leading,
					trailing = trailing,
				}
			end)
		end, {})

		return React.createElement(
			View,
			withCommonProps(result, {
				tag = {
					["padding-x-medium"] = true,
					["bg-surface-0"] = result.hasBackground,
					[`size-full-{constants.SIZE_BY_BREAKPOINT[viewportBreakpoint]}`] = true,
				},
			}),
			React.createElement(HeaderBarContext.Provider, {
				testId = result.testId,
				leadingWidth = state.leading,
				trailingWidth = state.trailing,
				onSideWidthChanged = onSideWidthChanged,
			}, result.children)
		)
	end
	return React.createElement(
		View,
		withCommonProps(result, {
			tag = {
				["row flex-between gap-small padding-medium"] = true,
				["bg-surface-0"] = result.hasBackground,
				[`size-full-{constants.SIZE_BY_BREAKPOINT[viewportBreakpoint]}`] = true,
			},
		}),
		React.createElement(HeaderBarContext.Provider, { testId = result.testId }, result.children)
	)
end

return React.memo(HeaderBar)