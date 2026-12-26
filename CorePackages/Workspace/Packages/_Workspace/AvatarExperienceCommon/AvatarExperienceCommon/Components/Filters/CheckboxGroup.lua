local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local RoactGamepad = require(parent.RoactGamepad)
local Focusable = RoactGamepad.Focusable
local Dash = require(parent.Dash)

local CheckboxButtonItem = require(script.Parent.CheckboxButtonItem)

local function CheckboxGroup(props)
	local refCache = RoactGamepad.useRefCache()

	local state, setState = React.useBinding(0)
	local refCache2 = RoactGamepad.useRefCache()

	local callback = React.useCallback(function()
		local sum = 0
		for _, item in props.items do
			sum += refCache2[item.id].current or 0
		end
		setState(sum)
		if props.onHeightChanged then
			props.onHeightChanged(sum)
		end
	end, { props.items, refCache2, setState, props.onHeightChanged })

	local children = {
		layout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 1),
		}),
	}
	for layoutOrder, item in props.items do
		local hasIndex = false
		if props.selectedValue then
			hasIndex = table.find(props.selectedValue, item.id) ~= nil
		end
		local ref = refCache["defaultChild-" .. layoutOrder]

		children["checkboxItem" .. item.id] = React.createElement(Focusable[CheckboxButtonItem], {
			id = item.id,
			text = item.text,
			onActivated = props.onActivated,
			isSelected = hasIndex,
			isDisabled = item.isDisabled,
			layoutOrder = layoutOrder,
			itemHeight = props.itemHeight,
			customView = item.customView,
			expandedView = item.expandedView,
			expandedViewHeight = item.expandedViewHeight,

			useDefaultControlState = props.useDefaultControlState,
			hideDivider = props.hideDividers or layoutOrder == #props.items,

			ref = refCache[layoutOrder],
			defaultChildRef = ref,
			defaultChild = ref,
			restorePreviousChildFocus = hasIndex,
			NextSelectionUp = if layoutOrder > 1 then refCache[layoutOrder - 1] else nil,
			NextSelectionDown = if layoutOrder < #props.items then refCache[layoutOrder + 1] else nil,

			onHeightChanged = React.useCallback(function(current: number)
				refCache2[item.id].current = current
				callback()
			end, { item.id, refCache2, callback }),
		})
	end

	local restorePreviousChildFocus = props.items and #props.items > 0

	return React.createElement(restorePreviousChildFocus and Focusable[View] or View, {
		defaultChild = restorePreviousChildFocus and refCache[1] or nil,
		Size = state:map(function(yOffset)
			return UDim2.new(1, 0, 0, yOffset)
		end),
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
		NextSelectionLeft = props.NextSelectionLeft,
		NextSelectionRight = props.NextSelectionRight,
		NextSelectionDown = props.NextSelectionDown,
		NextSelectionUp = props.NextSelectionUp,
		restorePreviousChildFocus = restorePreviousChildFocus or nil,
		ref = props.frameRef,
	}, children)
end

return React.forwardRef(function(p, frameRef)
	return React.createElement(CheckboxGroup, Cryo.Dictionary.join(p, { frameRef = frameRef }))
end)