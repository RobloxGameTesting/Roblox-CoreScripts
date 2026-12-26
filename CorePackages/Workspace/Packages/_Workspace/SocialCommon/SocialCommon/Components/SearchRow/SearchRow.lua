local SocialCommon = script:FindFirstAncestor("SocialCommon")
local parent = SocialCommon.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local SearchField = require(script.Parent.SearchField)

local function SearchRow(props)
	local onExit = props.onExit
	local exitVariant = props.exitVariant or "Cancel"
	local exitTestId = props.exitTestId or "SearchRow"
	local height = props.height
	local paddingHorizontal = props.paddingHorizontal

	return React.createElement(
		Foundation.View,
		{
			tag = {
				["row align-y-center gap-small"] = true,
				["size-full"] = height == nil,
			},
			Size = if height then UDim2.new(1, 0, 0, height) else nil,
			LayoutOrder = props.LayoutOrder,
			padding = if paddingHorizontal
				then {
					left = UDim.new(0, paddingHorizontal),
					right = UDim.new(0, paddingHorizontal),
				}
				else nil,
		},
		{
			back = if onExit and exitVariant == "Chevron"
				then React.createElement(Foundation.IconButton, {
					icon = Foundation.Enums.IconName.ChevronLargeLeft,
					size = Foundation.Enums.InputSize.Medium,
					LayoutOrder = 1,
					testId = `{exitTestId}Back`,
					onActivated = onExit,
				})
				else nil,

			field = React.createElement(
				Foundation.View,
				{ tag = "grow auto-y", LayoutOrder = 2 },
				{
					input = React.createElement(SearchField, {
						text = props.text,
						placeholder = props.placeholder,
						shouldAutoFocus = props.shouldAutoFocus,
						onChanged = props.onChanged,
						onExit = onExit,
						onFocusGained = props.onFocusGained,
						testId = props.testId,
					}),
				}
			),
			cancel = if onExit and exitVariant == "Cancel"
				then React.createElement(Foundation.Button, {
					text = props.cancelText or "",
					variant = Foundation.Enums.ButtonVariant.Utility,
					size = Foundation.Enums.InputSize.Medium,
					LayoutOrder = 3,
					testId = `{exitTestId}Cancel`,
					onActivated = onExit,
				})
				else nil,
		}
	)
end

return SearchRow