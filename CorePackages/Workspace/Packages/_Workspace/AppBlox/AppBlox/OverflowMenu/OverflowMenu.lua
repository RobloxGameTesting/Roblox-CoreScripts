local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Cryo = require(parent.Cryo)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)

local ThreeDotsHorizontal = BuilderIcons.Icon.ThreeDotsHorizontal
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local useFocusNavigableSurfaceRegistryConnection = FocusNavigationUtils.useFocusNavigableSurfaceRegistryConnection
local ButtonVariant = Foundation.Enums.ButtonVariant
local IconButton = Foundation.IconButton
local IconSize = Foundation.Enums.IconSize
local InputSize = Foundation.Enums.InputSize
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide
local Menu = Foundation.Menu
local View = Foundation.View

local getOverflowMenuSignalStore = require(AppBlox.OverflowMenu.getOverflowMenuSignalStore)
local useOverflowMenuOpen = require(AppBlox.OverflowMenu.useOverflowMenuOpen)
local FFlagLuaAppSduiGameTileFeedback = SharedFlags.FFlagLuaAppSduiGameTileFeedback

local function OverflowMenu(props)
	local menuKey = props.menuKey
	local ref = React.useRef(nil)
	local overflowMenuSignalStore = getOverflowMenuSignalStore()
	local overflowMenuOpen = useOverflowMenuOpen(menuKey)

	local onActivated = React.useCallback(
		function()
			local overflowMenuOpen2 = overflowMenuOpen
			overflowMenuSignalStore.toggleMenu(menuKey)
			if props.onMenuOpenChanged then
				props.onMenuOpenChanged(overflowMenuOpen2)
			end
		end,
		{
			menuKey,
			overflowMenuSignalStore,
			overflowMenuOpen,
			props.onMenuOpenChanged,
		}
	)

	local onPressedOutside = React.useCallback(
		function()
			overflowMenuSignalStore.closeMenu(menuKey)
			if props.onMenuOpenChanged then
				props.onMenuOpenChanged(true)
			end
		end,
		{
			menuKey,
			overflowMenuSignalStore,
			props.onMenuOpenChanged,
		}
	)

	local items = React.useMemo(
		function()
			return Cryo.List.map(props.menuItems, function(menuItem)
				return {
					icon = menuItem.icon,
					id = menuItem.id,
					text = menuItem.text,
					onActivated = function()
						task.spawn(function()
							menuItem.onActivated()
						end)
						overflowMenuSignalStore.closeMenu(menuKey)
						if props.onMenuOpenChanged then
							props.onMenuOpenChanged(true)
						end
					end,
				}
			end)
		end,
		{
			props.menuItems,
			menuKey,
			overflowMenuSignalStore,
			props.onMenuOpenChanged,
		}
	)

	local ref2 = React.useRef(menuKey)
	React.useEffect(function()
		if ref2.current ~= menuKey and overflowMenuSignalStore then
			ref2.current = menuKey
			overflowMenuSignalStore.closeMenu(menuKey)
		end
	end, { menuKey, overflowMenuSignalStore })

	local state, setState = React.useState(nil)
	local ref3 = React.useCallback(function(focusRef)
		setState(focusRef)
		if props.setFocusRef then
			props.setFocusRef(focusRef)
		end
	end, { props.setFocusRef })

	useFocusNavigableSurfaceRegistryConnection(state, FocusNavigableSurfaceIdentifierEnum.ContextualMenu, true)

	if props.shouldShowAnchor or overflowMenuOpen then
		return (React.createElement(React.Fragment, nil, {
			MenuAnchor = if props.hasOverflowButton and (props.shouldShowAnchor or overflowMenuOpen)
				then React.createElement(View, {
					AnchorPoint = props.anchorPoint,
					Position = props.anchorPosition,
					ZIndex = if FFlagLuaAppSduiGameTileFeedback then props.zIndex else nil,
					tag = if props.buttonTag ~= nil then props.buttonTag else "auto-xy radius-circle",
					backgroundStyle = props.buttonIconBackgroundStyle,
					ref = ref,
				}, {
					IconButton = React.createElement(IconButton, {
						icon = props.buttonIcon or ThreeDotsHorizontal,
						isCircular = props.buttonIsCircular == nil or props.buttonIsCircular,
						onActivated = onActivated,
						size = props.buttonIconSize or IconSize.Medium,
						variant = props.buttonVariant or ButtonVariant.Utility,
					}),
				})
				else React.createElement("Frame", {
					AnchorPoint = props.anchorPoint,
					BackgroundTransparency = 1,
					Position = props.anchorPosition,
					Size = UDim2.fromScale(0, 0),
					ZIndex = if FFlagLuaAppSduiGameTileFeedback then props.zIndex else nil,
					ref = ref,
				}),

			OverflowMenu = if overflowMenuOpen
				then React.createElement(Menu, {
					align = props.popoverAlign or PopoverAlign.End,
					isOpen = true,
					items = items,
					onPressedOutside = onPressedOutside,
					side = props.popoverSide or PopoverSide.Bottom,
					size = props.menuItemSize or InputSize.Medium,
					width = props.menuWidth,
					anchorRef = ref,
					ref = ref3,
				})
				else nil,
		}))
	end
	return nil
end

return React.memo(OverflowMenu)