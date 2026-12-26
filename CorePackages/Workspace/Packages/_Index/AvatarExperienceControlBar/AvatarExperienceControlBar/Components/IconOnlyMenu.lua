local AvatarExperienceControlBar = script:FindFirstAncestor("AvatarExperienceControlBar")

local parent = AvatarExperienceControlBar.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local useSemanticTokens = require(AvatarExperienceControlBar.Hooks.useSemanticTokens)

local ControlBarTypes = require(AvatarExperienceControlBar.ControlBarTypes)
local IconItem = require(AvatarExperienceControlBar.Components.Items.IconItem)
local ImageItem = require(AvatarExperienceControlBar.Components.Items.ImageItem)
local ImageItemWithTooltip = require(AvatarExperienceControlBar.Components.Items.ImageItemWithTooltip)
local ColorItem = require(AvatarExperienceControlBar.Components.Items.ColorItem)
local FFlagAXAddToolTipToIconItemMenu = require(parent.AvatarExperienceFlags).FFlagAXAddToolTipToIconItemMenu
local FFlagAXMigrateBuilderIcons = require(parent.AvatarExperienceFlags).FFlagAXMigrateBuilderIcons
local FFlagAXResetAvatarButton = require(parent.AvatarExperienceFlags).FFlagAXResetAvatarButton
local FFlagMeProfileEntryTooltipEnabled = require(parent.AvatarExperienceFlags).FFlagMeProfileEntryTooltipEnabled

local function IconOnlyMenu(props, ref)
	local semanticTokens = useSemanticTokens()

	local callback = React.useCallback(function(props2)
		local item = props2.item
		local isActive = props2.isActive
		local onItemActivated = props2.onItemActivated

		local onActivated = if FFlagAXResetAvatarButton and item.type == "divider"
			then nil
			else function()
				if onItemActivated then
					onItemActivated(item.id)
				end
				if item.onActivated then
					item.onActivated()
				end
			end

		if item.type == "image" then
			return React.createElement(
				if FFlagMeProfileEntryTooltipEnabled and item.toolTipConfig then ImageItemWithTooltip else ImageItem,
				{
					thumbnailUrl = item.thumbnailUrl,
					isActive = isActive,
					onActivated = onActivated,
					disabled = item.disabled,
					ref = item.ref,
					enableFocusAnimation = item.enableFocusAnimation,
					Visible = item.visible,
					LayoutOrder = props2.index,
					hideIndicator = item.hideIndicator,
					toolTipConfig = if FFlagMeProfileEntryTooltipEnabled then item.toolTipConfig else nil,
				}
			)
		elseif item.type == "icon" then
			return React.createElement(IconItem, {
				icon = item.icon,
				activeIcon = item.activeIcon,
				iconSize = item.iconSize,
				iconVariant = if FFlagAXMigrateBuilderIcons then item.iconVariant else nil,
				activeIconVariant = if FFlagAXMigrateBuilderIcons then item.activeIconVariant else nil,
				isActive = isActive,
				animate = not item.disableAnimation,
				onActivated = onActivated,
				disabled = item.disabled,

				toolTipConfig = if FFlagAXAddToolTipToIconItemMenu and props.activeItemId ~= "" and item.toolTipConfig
					then nil
					else item.toolTipConfig,
				ref = item.ref,
				Visible = item.visible,
				LayoutOrder = props2.index,
			})
		elseif item.type == "color" then
			return React.createElement(ColorItem, {
				colors = item.colors,
				colorSize = item.colorSize,
				isActive = item.isActive,
				size = item.size,
				onActivated = onActivated,
				disabled = item.disabled,
				ref = item.ref,
				Visible = item.visible,
				LayoutOrder = props2.index,
				Selectable = item.Selectable,
			})
		end
		if FFlagAXResetAvatarButton and item.type == "divider" then
			return React.createElement(Foundation.Divider, {
				variant = item.variant,
				ref = item.ref,
				Visible = item.visible,
				LayoutOrder = props2.index,
			})
		end

		return nil
	end, { if FFlagAXAddToolTipToIconItemMenu then props.activeItemId else nil })

	local children = React.useMemo(function()
		local result = {
			IconOnlyMenuListLayout = React.createElement("UIListLayout", {
				FillDirection = if props.direction == "horizontal"
					then Enum.FillDirection.Horizontal
					else Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, semanticTokens.iconOnlyMenuItemGap),
			}),
		}
		for index, item in props.items do
			local isActive
			if item.type == "divider" then
				isActive = nil
			elseif item.isActive ~= nil then
				isActive = item.isActive
			else
				isActive = item.id == props.activeItemId
			end
			result[`MenuItem-{item.id}`] = callback({
				item = item,
				isActive = isActive,
				onItemActivated = props.onItemActivated,
				index = index,
			})
		end
		return result
	end, { props.items, props.activeItemId, props.onItemActivated, props.direction, callback })

	return React.createElement(Foundation.View, {
		tag = "auto-xy radius-circle padding-xsmall",
		backgroundStyle = semanticTokens.menuBackgroundStyle,
		ref = ref,
		Visible = #props.items > 0,
		LayoutOrder = props.LayoutOrder,
		onAbsoluteSizeChanged = props.onAbsoluteSizeChanged,
		Position = props.Position,
	}, children)
end

return React.memo(React.forwardRef(IconOnlyMenu))