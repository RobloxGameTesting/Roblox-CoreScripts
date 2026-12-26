local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Constants = require(Foundation.Constants)
local Flags = require(Foundation.Utility.Flags)
local HeaderBarContext = require(Foundation.Components.HeaderBar.HeaderBarContext)
local HeaderBarSlot = require(Foundation.Enums.HeaderBarSlot)
local View = require(Foundation.Components.View)
local constants = require(Foundation.Components.HeaderBar.constants)
local useHeaderBarContext = require(Foundation.Components.HeaderBar.useHeaderBarContext)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function HeaderBarContent(props)
	local headerBarContext = useHeaderBarContext()

	if Flags.FoundationHeaderBarSlotSizing then
		local tokens = useTokens()
		local leadingWidth = headerBarContext.leadingWidth or 0
		local trailingWidth = headerBarContext.trailingWidth or 0
		local v = if leadingWidth > 0 then leadingWidth + tokens.Gap.Small else 0
		local v2 = if trailingWidth > 0 then trailingWidth + tokens.Gap.Small else 0

		local xSmall = tokens.Padding.XSmall

		local difference = v2 - v

		return React.createElement(
			HeaderBarContext.Provider,
			{
				testId = headerBarContext.testId,
				slot = HeaderBarSlot.Content,
				leadingWidth = headerBarContext.leadingWidth,
				trailingWidth = headerBarContext.trailingWidth,
				onSideWidthChanged = headerBarContext.onSideWidthChanged,
			},
			React.createElement(View, {
				tag = "size-full",
				LayoutOrder = constants.CONTENT_LAYOUT_ORDER,
				ZIndex = 1,
				testId = `{headerBarContext.testId}--content`,
			}, {
				Content = React.createElement(View, {
					tag = "row align-x-center align-y-center padding-x-xsmall clip",
					Position = UDim2.fromOffset(v - xSmall, 0),
					Size = UDim2.new(1, 2 * xSmall - v - v2, 1, 0),
					LayoutOrder = 1,
					testId = `{headerBarContext.testId}--content--content`,
				}, {
					CenteringSpacer = React.createElement(View, {
						tag = "shrink",
						Size = UDim2.fromOffset(math.abs(difference), 0),
						LayoutOrder =
							if difference > 0 then Constants.MIN_LAYOUT_ORDER else Constants.MAX_LAYOUT_ORDER - 1,
					}),
					Children = React.createElement(React.Fragment, nil, props.children),
				}),
			})
		)
	end
	return React.createElement(
		HeaderBarContext.Provider,
		{
			testId = headerBarContext.testId,
			slot = HeaderBarSlot.Content,
		},
		React.createElement(View, {
			tag = "align-y-center grow size-0-full auto-x",
			LayoutOrder = constants.CONTENT_LAYOUT_ORDER,
			testId = `{headerBarContext.testId}--content`,
		}, props.children)
	)
end

return HeaderBarContent