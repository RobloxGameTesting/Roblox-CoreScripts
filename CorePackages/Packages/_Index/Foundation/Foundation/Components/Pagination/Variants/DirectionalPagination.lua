local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Chip = require(Foundation.Components.Chip)
local Text = require(Foundation.Components.Text)
local View = require(Foundation.Components.View)

local ChipSize = require(Foundation.Enums.ChipSize)
local ChipVariant = require(Foundation.Enums.ChipVariant)
local PaginationSize = require(Foundation.Enums.PaginationSize)

local PaginationVariant = require(Foundation.Enums.PaginationVariant)

local withDefaults = require(Foundation.Utility.withDefaults)

local MultiPagePagination = require(script.Parent.MultiPagePagination)
local paginationUtils = require(script.Parent.Parent.paginationUtils)
local usePaginationNav = require(script.Parent.Parent.usePaginationNav)

local v = {
	size = PaginationSize.Medium,
	testId = "--foundation-pagination",
}

local function DirectionalPagination(p, p2)
	local result = withDefaults(p, v)
	local size = result.size

	local count = result.count
	local hasFirstLastButtons = count ~= nil and result.hasFirstLastButtons == true
	local isSinglePage = result.variant == PaginationVariant.SinglePage

	local v2 = if result.hasPreviousPage ~= nil then result.hasPreviousPage ~= true else result.page <= 1
	local v3
	if count ~= nil then
		v3 = count <= result.page
	else
		v3 = result.hasNextPage == nil or result.hasNextPage ~= true
	end

	local state, setState = React.useState(nil)

	local paginationNav = usePaginationNav(result, {
		hasFirstLastButtons = hasFirstLastButtons,
		currentPage = result.page,
		disabledState = {
			isBackDisabled = v2,
			isFirstDisabled = v2,
			isForwardDisabled = v3,
			isLastDisabled = v3,
		},
	}, setState)

	React.useImperativeHandle(p2, function()
		return state
	end, { state })

	local element = React.useMemo(function()
		if not isSinglePage then
			return nil
		end

		local page = tostring(result.page)

		if paginationUtils.needsWidePageSlot(result.page) then
			return React.createElement(Chip, {
				LayoutOrder = 2,
				isChecked = false,
				isDisabled = true,
				onActivated = function() end,
				size = if size == PaginationSize.Small then ChipSize.Small else ChipSize.Medium,
				testId = `{result.testId}--page-label`,
				text = page,
				variant = ChipVariant.Utility,
			})
		end

		return React.createElement(View, {
			LayoutOrder = 2,
			tag = paginationUtils.getCircularSlotTag(size),
			testId = `{result.testId}--page-label`,
		}, {
			Text = React.createElement(Text, {
				Text = page,
				tag = paginationUtils.getPageLabelTag(size),
				LayoutOrder = 1,
			}),
		})
	end, { isSinglePage, result.page, size, result.testId })

	return paginationNav.createLayout(element)
end

return React.memo(React.forwardRef(DirectionalPagination))