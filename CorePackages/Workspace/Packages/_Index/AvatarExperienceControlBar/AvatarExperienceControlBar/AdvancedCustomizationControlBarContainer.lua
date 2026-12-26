local AvatarExperienceControlBar = script:FindFirstAncestor("AvatarExperienceControlBar")

local parent = AvatarExperienceControlBar.Parent
local React = require(parent.React)

local useAdvancedCustomizationControlBarProps = require(AvatarExperienceControlBar.useAdvancedCustomizationControlBarProps)
local BaseControlBarContainer = require(AvatarExperienceControlBar.BaseControlBarContainer)

local function AdvancedCustomizationControlBarContainer(props)
	local advancedCustomizationControlBarProps = useAdvancedCustomizationControlBarProps(props)
	return React.createElement(BaseControlBarContainer, {
		config = advancedCustomizationControlBarProps.config,
		onActiveMenuItemChanged = props.onActiveMenuItemChanged,
		LayoutOrder = props.LayoutOrder,
	})
end
return React.memo(AdvancedCustomizationControlBarContainer)