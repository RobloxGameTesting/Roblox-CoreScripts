local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Types = require(Foundation.Components.Types)

local PaginationDirection = require(Foundation.Enums.PaginationDirection)

local PaginationSize = require(Foundation.Enums.PaginationSize)

local withCommonProps = require(Foundation.Utility.withCommonProps)

local NavPaginationLayout = require(script.Parent.Nav.NavPaginationLayout)

local paginationSlotsUtils = require(script.Parent.paginationSlotsUtils)

local usePaginationSelectionChain = require(script.Parent.usePaginationSelectionChain)

local function useNavCallbacks(data, p)
	local onDirectionActivated = React.useCallback(function(p)
		if p == PaginationDirection.First then
			data.onActivated(1)
		elseif p == PaginationDirection.Last then
			if data.count ~= nil then
				data.onActivated(data.count)
			end
		elseif p == PaginationDirection.Backward then
			data.onActivated(data.page - 1)
		else
			data.onActivated(data.page + 1)
		end
	end, { data.count, data.onActivated, data.page })

	return {
		onDirectionActivated = onDirectionActivated,
		isFirstDisabled = p.isFirstDisabled or p.isBackDisabled,
	}
end

local function mergeNavPaginationLayoutProps(data, p, ref) -- 1 equivalent call inferred from this helper
	local result = withCommonProps(data, p)
	result.ref = ref
	return result
end

local function usePaginationNav(data, data2, callback)
	local disabledState = data2.disabledState

	local paginationSelectableSlotOrder = React.useMemo(
		function()
			return paginationSlotsUtils.getPaginationSelectableSlotOrder({
				hasFirstLastButtons = data2.hasFirstLastButtons,
				isFirstDisabled = disabledState.isFirstDisabled,
				isBackDisabled = disabledState.isBackDisabled,
				isForwardDisabled = disabledState.isForwardDisabled,
				isLastDisabled = disabledState.isLastDisabled,
				pageSlots = data2.pageSlots,
				currentPage = data2.currentPage,
			})
		end,
		{
			data2.hasFirstLastButtons,
			data2.currentPage,
			data2.pageSlots,
			disabledState.isBackDisabled,
			disabledState.isFirstDisabled,
			disabledState.isForwardDisabled,
			disabledState.isLastDisabled,
		}
	)

	local selection = usePaginationSelectionChain(paginationSelectableSlotOrder, {
		NextSelectionUp = data.NextSelectionUp,
		NextSelectionDown = data.NextSelectionDown,
	}, callback)

	local navCallbacks = useNavCallbacks(data, {
		isBackDisabled = disabledState.isBackDisabled,
		isFirstDisabled = disabledState.isFirstDisabled,
	})

	local createLayout = React.useCallback(
		function(pageContent, ref)
			return React.createElement(
				NavPaginationLayout,
				mergeNavPaginationLayoutProps(data, { -- inferred equivalent call
					pageContent = pageContent,
					size = data.size,
					isBackDisabled = disabledState.isBackDisabled,
					isFirstDisabled = navCallbacks.isFirstDisabled,
					isForwardDisabled = disabledState.isForwardDisabled,
					isLastDisabled = disabledState.isLastDisabled,
					onDirectionActivated = navCallbacks.onDirectionActivated,
					selection = selection,
					hasFirstLastButtons = data2.hasFirstLastButtons,
					testId = data.testId,
				}, ref)
			)
		end,
		{
			data2.hasFirstLastButtons,
			disabledState.isBackDisabled,
			disabledState.isForwardDisabled,
			disabledState.isLastDisabled,
			navCallbacks.isFirstDisabled,
			navCallbacks.onDirectionActivated,
			data,
			selection,
		}
	)

	return {
		selection = selection,
		createLayout = createLayout,
	}
end

return usePaginationNav