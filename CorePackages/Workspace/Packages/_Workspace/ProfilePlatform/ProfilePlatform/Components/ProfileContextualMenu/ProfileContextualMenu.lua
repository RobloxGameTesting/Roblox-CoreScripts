local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local CoreGui = game:GetService("CoreGui")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useIsSpatial = require(parent.Responsive).useIsSpatial
local FFlagProfileFixMenuNavigation = require(parent.SharedFlags).FFlagProfileFixMenuNavigation

local PopoverSide = Foundation.Enums.PopoverSide
local PopoverAlign = Foundation.Enums.PopoverAlign
local InputSize = Foundation.Enums.InputSize
local Menu = Foundation.Menu
local OverlayProvider = Foundation.OverlayProvider

local function getVROverlaySurfaceGui(): Instance? -- 1 equivalent call inferred from this helper
	if FFlagProfileFixMenuNavigation then
		local luaAppScreenGui = CoreGui:FindFirstChild("LuaAppScreenGui")
		if luaAppScreenGui then
			return (luaAppScreenGui:FindFirstChild("MainAppScreen_SurfaceGui"))
		end
		return nil
	end
	return nil
end

local function ProfileContextualMenu(props)
	local vrOverlaySurfaceGui
	if FFlagProfileFixMenuNavigation and useIsSpatial() then
		vrOverlaySurfaceGui = getVROverlaySurfaceGui() -- inferred equivalent call
	end

	local side
	if props.screenSize.Y / 2 < props.rootElementPosition.Y then
		side = PopoverSide.Top
	else
		side = PopoverSide.Bottom
	end

	if side == PopoverSide.Top then
		local ratio = props.screenSize.X / props.screenSize.Y
		local v = -(props.screenSize.Y - props.rootElementPosition.Y) + -20
		local flag = ratio >= 1.3 and ratio < 1.7
		if props.screenSize.Y > 700 and not flag then
			local _ = v + props.screenSize.Y * 0.05
		end
	else
		local _ = props.rootElementPosition.Y + 60
	end

	if FFlagProfileFixMenuNavigation then
		return (React.createElement(OverlayProvider, { gui = vrOverlaySurfaceGui }, {
			Menu = React.createElement(Menu, {
				align = PopoverAlign.End,
				anchorRef = props.rootElementRef,
				isOpen = props.isOpen == nil or props.isOpen,
				items = props.buttonProps,
				onPressedOutside = props.onDismiss,
				side = side,
				size = InputSize.Medium,
				ref = if FFlagProfileFixMenuNavigation then props.menuRef else nil,
			}),
		}))
	end
	return (React.createElement(Menu, {
		align = PopoverAlign.End,
		anchorRef = props.rootElementRef,
		isOpen = props.isOpen == nil or props.isOpen,
		items = props.buttonProps,
		onPressedOutside = props.onDismiss,
		side = side,
		size = InputSize.Medium,
		ref = if FFlagProfileFixMenuNavigation then props.menuRef else nil,
	}))
end

return ProfileContextualMenu