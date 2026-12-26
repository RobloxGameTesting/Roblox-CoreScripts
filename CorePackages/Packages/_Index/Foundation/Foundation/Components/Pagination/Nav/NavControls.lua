local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local View = require(Foundation.Components.View)

local PaginationSize = require(Foundation.Enums.PaginationSize)

local PaginationDirection = require(Foundation.Enums.PaginationDirection)

local NavButton = require(script.Parent.NavButton)
local paginationSlotsUtils = require(script.Parent.Parent.paginationSlotsUtils)
local usePaginationSelectionChain = require(script.Parent.Parent.usePaginationSelectionChain)

local directions = {
	start = {
		PaginationDirection.First,
		PaginationDirection.Backward,
	},

	["end"] = {
		PaginationDirection.Forward,
		PaginationDirection.Last,
	},
}

local bySide = {
	start = "left-nav",
	["end"] = "right-nav",
}

local function shouldShowNavButton(direction, props) -- 1 equivalent call inferred from this helper
	if direction == PaginationDirection.First or direction == PaginationDirection.Last then
		return props.hasFirstLastButtons
	end
	return true
end

local function getIsDisabled(direction, props) -- 1 equivalent call inferred from this helper
	if direction == PaginationDirection.First then
		return props.isFirstDisabled
	elseif direction == PaginationDirection.Backward then
		return props.isBackDisabled
	elseif direction == PaginationDirection.Forward then
		return props.isForwardDisabled
	end
	return props.isLastDisabled
end

local function NavControls(props)
	local direction = directions[props.side]

	local children = {}
	local layoutOrder = 0

	for i = 1, #direction do
		local direction2 = direction[i]
		if not shouldShowNavButton(direction2, props) then -- inferred equivalent call
			continue
		end
		layoutOrder += 1
		local navSlotId = paginationSlotsUtils.NAV_SLOT_IDS[direction2]
		local slotBindings = props.selection.getSlotBindings(navSlotId)
		children[direction2] = React.createElement(NavButton, {
			baseTestId = props.testId,
			slotSize = props.size,
			direction = direction2,
			isDisabled = getIsDisabled(direction2, props), -- inferred equivalent call
			LayoutOrder = layoutOrder,
			onDirectionActivated = props.onDirectionActivated,
			ref = props.selection.getSlotRef(navSlotId),
			Selectable = slotBindings.Selectable,
			NextSelectionLeft = slotBindings.NextSelectionLeft,
			NextSelectionRight = slotBindings.NextSelectionRight,
			NextSelectionUp = slotBindings.NextSelectionUp,
			NextSelectionDown = slotBindings.NextSelectionDown,
		})
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "row gap-xsmall auto-xy",
		testId = `{props.testId}--{bySide[props.side]}`,
	}, children)
end

return React.memo(NavControls)