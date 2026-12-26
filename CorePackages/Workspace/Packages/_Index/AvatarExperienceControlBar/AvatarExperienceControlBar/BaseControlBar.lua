local AvatarExperienceControlBar = script:FindFirstAncestor("AvatarExperienceControlBar")
local UserInputService = game:GetService("UserInputService")

local parent = AvatarExperienceControlBar.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local IconOnlyMenu = require(AvatarExperienceControlBar.Components.IconOnlyMenu)
local IconTextMenu = require(AvatarExperienceControlBar.Components.IconTextMenu)
local ExternalEventConnection = require(parent.RoactUtils).ExternalEventConnection

local ControlBarTypes = require(AvatarExperienceControlBar.ControlBarTypes)

local function BaseControlBar(props)
	local size, setSize = React.useBinding(UDim2.new(0, 0, 0, 0))
	return React.createElement(Foundation.View, {
		tag = "no-clip",
		Size = size,
		ref = props.containerRef,
		LayoutOrder = props.LayoutOrder,
	}, {
		MainMenu = React.createElement(IconOnlyMenu, {
			items = props.menus,
			activeItemId = props.activeMenuItemId,
			onItemActivated = props.onMenuItemActivated,
			ref = props.iconMenuRef,
			onAbsoluteSizeChanged = function(guiObject)
				setSize(UDim2.fromOffset(guiObject.AbsoluteSize.X, guiObject.AbsoluteSize.Y))
			end,
		}),
		Submenu = if props.submenuItems
			then React.createElement(IconTextMenu, {
				key = props.activeMenuItemId,
				items = props.submenuItems,
				onItemActivated = props.onSubmenuItemActivated,
				Position = props.submenuPosition,
			})
			else nil,

		OnInputEnded = React.createElement(ExternalEventConnection, {
			event = UserInputService.InputEnded,
			callback = props.onInputEnded,
		}),
	})
end

return React.memo(BaseControlBar)