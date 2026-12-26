local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local IconButton = Foundation.IconButton

local useTextAlignmentButtonState = require(MomentsCreation.Components.TextOverlay.useTextAlignmentButtonState)

local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)

local function TextAlignmentButton(props)
	local textAlignmentButtonState = useTextAlignmentButtonState(props.controller)

	return React.createElement(IconButton, {
		LayoutOrder = props.LayoutOrder,
		icon = textAlignmentButtonState.icon,
		onActivated = textAlignmentButtonState.onActivated,
		size = Foundation.Enums.InputSize.Medium,
	})
end

return TextAlignmentButton