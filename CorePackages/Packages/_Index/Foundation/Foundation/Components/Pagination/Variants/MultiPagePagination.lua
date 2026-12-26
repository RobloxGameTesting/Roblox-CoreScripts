local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useChipVariants = require(Foundation.Components.Chip.useChipVariants)

local ChipSize = require(Foundation.Enums.ChipSize)

local ChipVariant = require(Foundation.Enums.ChipVariant)
local PaginationSize = require(Foundation.Enums.PaginationSize)

local useTokens = require(Foundation.Providers.Style.useTokens)
local withDefaults = require(Foundation.Utility.withDefaults)

local Ellipsis = require(script.Parent.Parent.Nav.Ellipsis)
local PageNumberSlot = require(script.Parent.Parent.Nav.PageNumberSlot)
local paginationSlotsUtils = require(script.Parent.Parent.paginationSlotsUtils)
local paginationUtils = require(script.Parent.Parent.paginationUtils)
local usePaginationAnimatedHighlight = require(script.Parent.Parent.usePaginationAnimatedHighlight)
local usePaginationNav = require(script.Parent.Parent.usePaginationNav)

local v = {
	size = PaginationSize.Medium,
	hasFirstLastButtons = false,
	testId = "--foundation-pagination",
}

local function MultiPagePagination(p, p2)
	local result = withDefaults(p, v)
	local size = result.size
	local tokens = useTokens()

	local flag = result.page <= 1
	local flag2 = result.page >= result.count

	local visiblePageSlots = React.useMemo(function()
		return paginationSlotsUtils.getVisiblePageSlots(result.page, result.count)
	end, { result.page, result.count })

	local state, setState = React.useState(nil)

	local paginationNav = usePaginationNav(result, {
		hasFirstLastButtons = result.hasFirstLastButtons,
		currentPage = result.page,
		pageSlots = visiblePageSlots,
		disabledState = {
			isBackDisabled = flag,
			isFirstDisabled = flag,
			isForwardDisabled = flag2,
			isLastDisabled = flag2,
		},
	}, setState)

	React.useImperativeHandle(p2, function()
		return state
	end, { state })

	local ref = React.useRef(nil)

	local refs = React.useMemo(function()
		local refs = {}
		for _, visiblePageSlot in visiblePageSlots do
			if visiblePageSlot ~= "ellipsis" then
				local pageSlotId = paginationSlotsUtils.getPageSlotId(visiblePageSlot)
				refs[pageSlotId] = paginationNav.selection.getSlotBindings(pageSlotId).ref
			end
		end
		return refs
	end, { visiblePageSlots, paginationNav.selection })

	local pageSlotId = paginationSlotsUtils.getPageSlotId(result.page)
	local paginationAnimatedHighlight = usePaginationAnimatedHighlight(pageSlotId, ref, refs, size, visiblePageSlots)

	local v2 = if size == PaginationSize.Small then ChipSize.Small else ChipSize.Medium
	local chipVariants = useChipVariants(tokens, v2, ChipVariant.Utility, true, false, false)

	local children = React.useMemo(
		function()
			local children = {}

			for layoutOrder, page in visiblePageSlots do
				if page == "ellipsis" then
					children[layoutOrder == 2 and "ellipsis-leading" or "ellipsis-trailing"] = React.createElement(Ellipsis, {
						slotSize = size,
						LayoutOrder = layoutOrder,
						testId = `{result.testId}--ellipsis-{layoutOrder}`,
					})
				else
					local pageSlotId = paginationSlotsUtils.getPageSlotId(page)
					local slotBindings = paginationNav.selection.getSlotBindings(pageSlotId)
					children[`Page-{page}`] = React.createElement(PageNumberSlot, {
						slotSize = size,
						isChecked = page == result.page,
						LayoutOrder = layoutOrder,
						onPageActivated = result.onActivated,
						page = page,
						testId = `{result.testId}--page-{page}`,
						ref = paginationNav.selection.getSlotRef(pageSlotId),
						Selectable = slotBindings.Selectable,
						NextSelectionLeft = slotBindings.NextSelectionLeft,
						NextSelectionRight = slotBindings.NextSelectionRight,
						NextSelectionUp = slotBindings.NextSelectionUp,
						NextSelectionDown = slotBindings.NextSelectionDown,
					})
				end
			end

			return children
		end,
		{
			visiblePageSlots,
			result.page,
			size,
			result.testId,
			result.onActivated,
			paginationNav.selection,
		}
	)

	local onAbsoluteSizeChanged = React.useCallback(function()
		local ref2 = refs[pageSlotId]
		if ref2 and ref2.current and ref.current then
			paginationAnimatedHighlight.updateHighlight(ref2, true)
		end
	end, { pageSlotId, refs, paginationAnimatedHighlight.updateHighlight })

	return paginationNav.createLayout(
		React.createElement(View, {
			LayoutOrder = 2,
			tag = "auto-xy",
			testId = `{result.testId}--pages`,
			ref = ref,
		}, {
			ActivePageHighlight = if not paginationUtils.needsWidePageSlot(result.page)
				then React.createElement(View, {
					Active = false,
					backgroundStyle = chipVariants.chip.backgroundStyle,
					tag = "radius-circle clip",
					Size = React.joinBindings({
						paginationAnimatedHighlight.highlightWidth,
						paginationAnimatedHighlight.activeItemHeight,
					}):map(function(list)
						return UDim2.fromOffset(list[1], list[2])
					end),
					Position = paginationAnimatedHighlight.highlightPosition:map(function(xOffset: number)
						return UDim2.fromOffset(xOffset, 0)
					end),
					Visible = paginationAnimatedHighlight.isVisible,
					ZIndex = 1,
					selection = { Selectable = false },
					testId = `{result.testId}--active-page-highlight`,
				})
				else nil,

			PagesRow = React.createElement(View, {
				tag = "row gap-xsmall auto-xy",
				LayoutOrder = 1,
				ZIndex = 2,
				onAbsoluteSizeChanged = onAbsoluteSizeChanged,
			}, children),
		}),
		nil
	)
end

return React.memo(React.forwardRef(MultiPagePagination))