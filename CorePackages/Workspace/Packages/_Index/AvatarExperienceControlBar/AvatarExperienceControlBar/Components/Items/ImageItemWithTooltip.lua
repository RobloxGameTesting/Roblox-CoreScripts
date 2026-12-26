local AvatarExperienceControlBar = script:FindFirstAncestor("AvatarExperienceControlBar")

local parent = AvatarExperienceControlBar.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Tooltip = require(AvatarExperienceControlBar.Components.Tooltip)
local ControlBarTypes = require(AvatarExperienceControlBar.ControlBarTypes)
local ImageItem = require(script.Parent.ImageItem)

local function ImageItemWithTooltip(props, ref)
	local gui = FocusNavigationUtils.FocusNavigableSurfaceRegistry.useRegistryEntry(
		FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum.Auxiliary
	)
	local clone = table.clone(props.toolTipConfig)
	clone.LayoutOrder = props.LayoutOrder
	clone.Visible = props.Visible
	clone.open = props.Visible ~= false and clone.open

	local children = React.createElement(
		Tooltip,
		clone,
		React.createElement(ImageItem, {
			thumbnailUrl = props.thumbnailUrl,
			isActive = props.isActive,
			size = props.size,
			onActivated = props.onActivated,
			disabled = props.disabled,
			enableFocusAnimation = props.enableFocusAnimation,
			Visible = props.Visible,
			LayoutOrder = props.LayoutOrder,
			hideIndicator = props.hideIndicator,
			ref = ref,
		})
	)
	if props.toolTipConfig.compact and gui then
		local props2 = {
			gui = gui,
			children = children,
		}
		return React.createElement(Foundation.OverlayProvider, props2)
	end
	return children
end

return React.forwardRef(ImageItemWithTooltip)