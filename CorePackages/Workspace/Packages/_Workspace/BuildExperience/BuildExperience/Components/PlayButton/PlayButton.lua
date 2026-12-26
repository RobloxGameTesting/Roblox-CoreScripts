local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local IconButton = Foundation.IconButton
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize

local DisabledPlaytestTooltip = require(script.Parent.DisabledPlaytestTooltip)

local function PlayButton(props)
	local activeIcon = if props.isActive then props.activeIcon else props.inActiveIcon
	local isDisabled = props.isDisabled == true
	local isOpen, setIsOpen = React.useState(false)

	local onActivated = React.useCallback(function()
		if isDisabled then
			setIsOpen(function(flag: boolean)
				return not flag
			end)
			return
		end

		props.onActivated()
	end, { isDisabled, props.onActivated })
	local onPressedOutside = React.useCallback(function()
		setIsOpen(false)
	end, {})

	local props2 = {
		icon = activeIcon,
		variant = props.variant or ButtonVariant.OverMedia,
		size = InputSize.Medium,
		isCircular = true,
		isDisabled = isDisabled or props.isUnavailable == true,
		onActivated = onActivated,
		LayoutOrder = if isDisabled then nil else props.LayoutOrder,
		testId = if isDisabled then nil else "build-header-play-button",
	}
	local button = React.createElement(IconButton, props2)

	if not isDisabled then
		return button
	end

	return React.createElement(DisabledPlaytestTooltip, {
		LayoutOrder = props.LayoutOrder,
		isOpen = isOpen,
		onPressedOutside = onPressedOutside,
	}, {
		PlayButtonAnchor = React.createElement(
			View,
			{
				onActivated = onActivated,
				selection = { Selectable = true },
				tag = "auto-xy",
				testId = "build-header-play-button",
			},
			{ Button = button }
		),
	})
end

return PlayButton