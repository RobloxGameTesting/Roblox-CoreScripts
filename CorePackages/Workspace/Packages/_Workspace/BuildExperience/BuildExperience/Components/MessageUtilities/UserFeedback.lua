local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local FeedbackAction = require(script.Parent.FeedbackAction)

local IconButton = Foundation.IconButton
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local IconVariant = Foundation.Enums.IconVariant
local InputSize = Foundation.Enums.InputSize

local function UserFeedback(props)
	local testId = props.testId or "user-feedback"
	local onActivated = props.onActivated
	local selectedAction = props.selectedAction

	local children = {}
	for layoutOrder, icon in props.icons do
		local iconName
		if selectedAction == icon.action then
			iconName = { name = icon.iconName, variant = IconVariant.Filled }
		else
			iconName = icon.iconName
		end
		local iconTestId = icon.testId or `{testId}-{icon.iconName}`
		local testId2 = icon.testId or `{icon.iconName}-{layoutOrder}`

		children[testId2] = React.createElement(IconButton, {
			LayoutOrder = layoutOrder,
			icon = iconName,
			isDisabled = icon.isDisabled,
			onActivated = function()
				if selectedAction == icon.action and icon.allowRepeatedActivation ~= true then
					return
				end
				onActivated(icon)
			end,
			size = InputSize.Small,
			variant = ButtonVariant.Utility,
			testId = iconTestId,
		})
	end

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "row align-y-center size-full-0 auto-y padding-top-small",
		testId = testId,
	}, {
		Actions = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "row wrap align-x-right align-y-center gap-small auto-xy" },
			children
		),
	})
end

return UserFeedback