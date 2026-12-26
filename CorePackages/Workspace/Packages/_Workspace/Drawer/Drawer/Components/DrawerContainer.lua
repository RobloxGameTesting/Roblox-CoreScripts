local Drawer = script:FindFirstAncestor("Drawer")
local CoreGui = game:GetService("CoreGui")
local parent = Drawer.Parent
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local Drawer2 = require(script.Parent.Drawer)
local Types = require(script.Parent.Parent.Types)

local FFlagFixOverlayTopInsetForDeviceSafeInsets = require(parent.SharedFlags).FFlagFixOverlayTopInsetForDeviceSafeInsets

local function fn(props)
	return ReactRoblox.createPortal({
		Drawer = React.createElement("ScreenGui", {
			ClipToDeviceSafeArea = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			DisplayOrder = props.displayOrder,
			IgnoreGuiInset = true,
			ScreenInsets = if FFlagFixOverlayTopInsetForDeviceSafeInsets and props.deviceSafeInsets
				then Enum.ScreenInsets.DeviceSafeInsets
				else Enum.ScreenInsets.None,
		}, {
			DrawerContent = React.createElement(Drawer2, props),
		}),
	}, CoreGui)
end

return React.memo(fn)