local AvatarExperienceControlBar = script:FindFirstAncestor("AvatarExperienceControlBar")

local parent = AvatarExperienceControlBar.Parent
local React = require(parent.React)

local useCustomizeControlBarProps = require(AvatarExperienceControlBar.useCustomizeControlBarProps)
local BaseControlBarContainer = require(AvatarExperienceControlBar.BaseControlBarContainer)

local function CustomizeControlBarContainer(props)
	local customizeControlBarProps = useCustomizeControlBarProps(props)
	return React.createElement(BaseControlBarContainer, {
		config = customizeControlBarProps.config,
		onActiveMenuItemChanged = props.onActiveMenuItemChanged,
		LayoutOrder = props.LayoutOrder,
	})
end

return React.memo(CustomizeControlBarContainer)