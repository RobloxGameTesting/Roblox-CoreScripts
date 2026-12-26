local ExperienceStoreServerDrivenUi = script:FindFirstAncestor("ExperienceStoreServerDrivenUi")
local parent = ExperienceStoreServerDrivenUi.Parent

local React = require(parent.React)
local FFlagSduiLocalFeedFilter = require(parent.SharedFlags).FFlagSduiLocalFeedFilter
local Foundation = require(parent.Foundation)
local Chip = Foundation.Chip
local ScrollView = Foundation.ScrollView
local View = Foundation.View
local ChipSize = Foundation.Enums.ChipSize
local Visibility = Foundation.Enums.Visibility

local scroll = {
	AutomaticCanvasSize = Enum.AutomaticSize.X,
	AutomaticSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.fromScale(0, 0),
	ScrollingDirection = Enum.ScrollingDirection.X,
	scrollBarVisibility = Visibility.None,
}

local selection = { Selectable = false }

local function PillTab(props)
	local optionId = props.optionId
	local onSelect = props.onSelect

	local onActivated = React.useCallback(function()
		onSelect(optionId)
	end, { onSelect, optionId })

	return React.createElement(Chip, {
		text = props.displayName,
		isChecked = props.isChecked,
		size = props.chipSize,
		LayoutOrder = props.layoutOrder,
		onActivated = onActivated,
	})
end

local memo = React.memo(PillTab)

local function SduiPillTabsCarousel(props)
	local options = props.options
	local onOptionActivated = props.onOptionActivated
	local chipSize = props.chipSize or ChipSize.Medium

	local option = props.selectedOption
	if FFlagSduiLocalFeedFilter then
		if option == nil or option == "" then
			option = props.defaultOption
		end
	elseif option == nil or option == "" then
		option = "all"
	end

	local ref = React.useRef(onOptionActivated)
	React.useEffect(function()
		ref.current = onOptionActivated
	end, { onOptionActivated })

	React.useEffect(function()
		local defaultOption = props.defaultOption

		if
			FFlagSduiLocalFeedFilter
			and (props.selectedOption == nil or props.selectedOption == "")
			and defaultOption ~= nil
			and defaultOption ~= ""
		then
			local current = ref.current
			if current then
				current(nil, nil, { selectedCategoryId = defaultOption })
			end
		end
	end, { props.defaultOption, props.selectedOption })

	local onSelect = React.useCallback(function(selectedCategoryId: string)
		local current = ref.current
		if current then
			current(nil, nil, { selectedCategoryId = selectedCategoryId })
		end
	end, {})

	local children = React.useMemo(function()
		local children = {}
		if not options then
			return children
		end
		for layoutOrder, option2 in options do
			local optionId = option2.optionId
			children["Pill_" .. optionId] = React.createElement(memo, {
				optionId = optionId,
				displayName = option2.displayName,
				isChecked = optionId == option,
				chipSize = chipSize,
				layoutOrder = layoutOrder,
				onSelect = onSelect,
			})
		end
		return children
	end, { options, option, onSelect, chipSize })

	local tag = React.useMemo(function()
		local tagSet = { ["size-full-0 auto-y"] = true }
		if props.tag then
			tagSet[props.tag] = true
		end
		return tagSet
	end, { props.tag })

	if not options or #options == 0 then
		return nil
	end

	return React.createElement(ScrollView, {
		LayoutOrder = props.layoutOrder,
		tag = tag,
		scroll = scroll,
		selection = selection,
	}, {
		Row = React.createElement(
			View,
			{ tag = "row gap-small auto-xy" },
			children
		),
	})
end

return React.memo(SduiPillTabsCarousel)