local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)

local CompatibilityHelperTextView = require(script.Parent.CompatibilityHelperTextView)
local useCompatibilityHelperTextViewModel = require(script.Parent.useCompatibilityHelperTextViewModel)

local function CompatibilityHelperTextContainer(props)
	local compatibilityHelperTextViewModel = useCompatibilityHelperTextViewModel(props.currentRigType)
	if compatibilityHelperTextViewModel == nil then
		return nil
	end

	return React.createElement(CompatibilityHelperTextView, {
		message = compatibilityHelperTextViewModel.message,
		onViewDetails = compatibilityHelperTextViewModel.onViewDetails,
		LayoutOrder = props.LayoutOrder,
	})
end

return CompatibilityHelperTextContainer