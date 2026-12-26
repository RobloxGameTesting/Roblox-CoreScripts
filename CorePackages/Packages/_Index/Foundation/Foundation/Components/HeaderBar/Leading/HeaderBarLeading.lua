local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Flags = require(Foundation.Utility.Flags)
local HeaderBarContext = require(Foundation.Components.HeaderBar.HeaderBarContext)
local HeaderBarSlot = require(Foundation.Enums.HeaderBarSlot)
local View = require(Foundation.Components.View)
local constants = require(Foundation.Components.HeaderBar.constants)
local useHeaderBarContext = require(Foundation.Components.HeaderBar.useHeaderBarContext)

local function HeaderBarLeading(props)
	local headerBarContext = useHeaderBarContext()

	if Flags.FoundationHeaderBarSlotSizing then
		local onSideWidthChanged = headerBarContext.onSideWidthChanged

		React.useLayoutEffect(function()
			return function()
				if onSideWidthChanged then
					onSideWidthChanged(HeaderBarSlot.Leading, 0)
				end
			end
		end, { onSideWidthChanged })

		return React.createElement(
			HeaderBarContext.Provider,
			{
				testId = headerBarContext.testId,
				slot = HeaderBarSlot.Leading,
				leadingWidth = headerBarContext.leadingWidth,
				trailingWidth = headerBarContext.trailingWidth,
				onSideWidthChanged = onSideWidthChanged,
			},
			React.createElement(View, {
				tag = "row align-x-left align-y-center size-full",
				LayoutOrder = constants.LEADING_LAYOUT_ORDER,
				ZIndex = 2,
				testId = `{headerBarContext.testId}--leading`,
			}, {
				Content = React.createElement(View, {
					tag = "row align-y-center gap-small size-0-full auto-x",
					LayoutOrder = 1,
					onAbsoluteSizeChanged = function(guiObject)
						if onSideWidthChanged then
							onSideWidthChanged(HeaderBarSlot.Leading, guiObject.AbsoluteSize.X)
						end
					end,
					testId = `{headerBarContext.testId}--leading--content`,
				}, props.children),
			})
		)
	end
	return React.createElement(
		HeaderBarContext.Provider,
		{
			testId = headerBarContext.testId,
			slot = HeaderBarSlot.Leading,
		},
		React.createElement(View, {
			tag = "row align-y-center shrink gap-small size-full",
			LayoutOrder = constants.LEADING_LAYOUT_ORDER,
			testId = `{headerBarContext.testId}--leading`,
		}, props.children)
	)
end

return HeaderBarLeading