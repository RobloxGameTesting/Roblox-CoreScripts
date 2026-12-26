local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useChipVariants = require(Foundation.Components.Chip.useChipVariants)

local ChipSize = require(Foundation.Enums.ChipSize)

local ChipVariant = require(Foundation.Enums.ChipVariant)
local ColorNamespace = require(Foundation.Enums.ColorNamespace)
local PaginationSize = require(Foundation.Enums.PaginationSize)

local PresentationContext = require(Foundation.Providers.Style.PresentationContext)
local useTokens = require(Foundation.Providers.Style.useTokens)

local withCommonProps = require(Foundation.Utility.withCommonProps)

local parent2 = script.Parent.Parent
local paginationUtils = require(parent2.paginationUtils)

local function PageNumberText(props)
	return React.createElement(Text, {
		Text = tostring(props.page),
		textStyle = props.textStyle,
		tag = props.textTag,
		padding = props.padding,
		LayoutOrder = 1,
		testId = `{props.testId}--text`,
	})
end

local value = { colorNamespace = ColorNamespace.Color, isIconSize = true }

local bySlotSize = {
	[PaginationSize.Small] = "size-0-600",
	[PaginationSize.Medium] = "size-0-800",
}

local function PageNumberSlot(props, ref)
	local tokens = useTokens()

	local flag = not props.isChecked
	local needsWidePageSlot = paginationUtils.needsWidePageSlot(props.page)

	local v = if props.slotSize == PaginationSize.Small then ChipSize.Small else ChipSize.Medium
	local chipVariants = useChipVariants(tokens, v, ChipVariant.Utility, true, false, false)
	local chipVariants2 = useChipVariants(tokens, v, ChipVariant.Utility, false, false, false)
	local tag = `row align-x-center align-y-center auto-x radius-circle {bySlotSize[props.slotSize]}`

	local onActivated = React.useCallback(function()
		props.onPageActivated(props.page)
	end, { props.onPageActivated, props.page })

	local selection = {
		Selectable = flag and props.Selectable ~= false,
		NextSelectionLeft = props.NextSelectionLeft,
		NextSelectionRight = props.NextSelectionRight,
		NextSelectionUp = props.NextSelectionUp,
		NextSelectionDown = props.NextSelectionDown,
	}

	if needsWidePageSlot then
		if flag then
			return React.createElement(
				View,
				withCommonProps({
					LayoutOrder = props.LayoutOrder,
					testId = props.testId,
				}, {
					backgroundStyle = chipVariants2.chip.backgroundStyle,
					padding = chipVariants2.chip.padding,
					cursor = paginationUtils.getSlotCursor(tokens),
					onActivated = onActivated,
					ref = ref,
					selection = selection,
					tag = tag,
				}),
				{
					Label = React.createElement(PresentationContext.Provider, { value = value }, {
						Text = React.createElement(PageNumberText, {
							page = props.page,
							textStyle = chipVariants2.text.contentStyle,
							textTag = chipVariants2.text.tag,
							padding = chipVariants2.text.padding,
							testId = props.testId,
						}),
					}),
				}
			)
		end

		return React.createElement(
			View,
			withCommonProps({
				LayoutOrder = props.LayoutOrder,
				testId = props.testId,
			}, {
				backgroundStyle = chipVariants.chip.backgroundStyle,
				padding = chipVariants.chip.padding,
				ref = ref,
				selection = { Selectable = false },
				tag = tag,
			}),
			{
				Text = React.createElement(PageNumberText, {
					page = props.page,
					textStyle = chipVariants.text.contentStyle,
					textTag = chipVariants.text.tag,
					padding = chipVariants.text.padding,
					testId = props.testId,
				}),
			}
		)
	end

	return React.createElement(
		View,
		withCommonProps({
			LayoutOrder = props.LayoutOrder,
			testId = props.testId,
		}, {
			backgroundStyle = {
				Color3 = tokens.Color.Surface.Surface_0.Color3,
				Transparency = 1,
			},
			cursor = if flag then paginationUtils.getSlotCursor(tokens) else nil,
			onActivated = if flag then onActivated else nil,
			ref = ref,
			selection = if flag then selection else { Selectable = false },
			tag = paginationUtils.getCircularSlotTag(props.slotSize),
		}),
		{
			Text = React.createElement(PageNumberText, {
				page = props.page,
				textStyle = if props.isChecked then chipVariants.text.contentStyle else tokens.Color.Content.Default,
				textTag = paginationUtils.getPageLabelTextTag(props.slotSize),
				padding = nil,
				testId = props.testId,
			}),
		}
	)
end

return React.memo(React.forwardRef(PageNumberSlot))