local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local Types = require(ProfilePlatform.Components.CTARow.Types)

local CoreGui = game:GetService("CoreGui")

local React = require(parent.React)
local Dash = require(parent.Dash)
local Foundation = require(parent.Foundation)
local useIsSpatial = require(parent.Responsive).useIsSpatial
local Menu = Foundation.Menu
local OverlayProvider = Foundation.OverlayProvider
local PopoverAlign = Foundation.Enums.PopoverAlign
local InputSize = Foundation.Enums.InputSize

local function getVROverlaySurfaceGui(): Instance? -- 1 equivalent call inferred from this helper
	local luaAppScreenGui = CoreGui:FindFirstChild("LuaAppScreenGui")
	if luaAppScreenGui then
		return (luaAppScreenGui:FindFirstChild("MainAppScreen_SurfaceGui"))
	end
	return nil
end

local function convertToMenuItems(menuItems, closeMenu)
	return Dash.map(menuItems, function(menuItem)
		return {
			items = Dash.map(menuItem.items, function(item)
				local displayValue = item.displayValue
				local function onActivated()
					closeMenu()
					item.onActivated()
				end
				return {
					id = item.id,
					onActivated = onActivated,
					isDisabled = item.isDisabled,
					text = displayValue.text or "",
					icon = displayValue.icon,
				}
			end),
		}
	end)
end

local function ContextualMenu(props)
	local isSpatial = useIsSpatial()
	local vrOverlaySurfaceGui = React.useMemo(function()
		if isSpatial then
			return getVROverlaySurfaceGui() -- inferred equivalent call
		end
		return nil
	end, { isSpatial })

	local items = React.useMemo(function()
		return convertToMenuItems(props.menuItems, props.closeMenu)
	end, { props.menuItems, props.closeMenu })

	return (React.createElement(OverlayProvider, { gui = vrOverlaySurfaceGui }, {
		Menu = React.createElement(Menu, {
			isOpen = props.isOpen,
			align = props.align or PopoverAlign.End,
			anchorRef = props.anchorRef,
			items = items,
			onPressedOutside = props.closeMenu,
			ref = props.menuRef,
			size = InputSize.Medium,
		}),
	}))
end

return ContextualMenu