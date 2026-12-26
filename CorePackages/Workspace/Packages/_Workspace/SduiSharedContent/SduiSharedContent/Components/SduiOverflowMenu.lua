local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local AppBlox = require(parent.AppBlox)
local OverflowMenu = AppBlox.OverflowMenu
local getOverflowMenuSignalStore = AppBlox.getOverflowMenuSignalStore
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local useBackButtonBinding = SduiSharedUtilities.useBackButtonBinding
local useUidRefString = require(parent.SduiCoreSystem).useUidRefString
local SduiCompat = require(parent.SduiCompat)
local Foundation = require(parent.Foundation)

local FFlagLuaAppSduiGameTileFeedback = require(parent.SharedFlags).FFlagLuaAppSduiGameTileFeedback
local FFlagSduiOverflowMenuHideWhenEmpty = require(parent.SharedFlags).FFlagSduiOverflowMenuHideWhenEmpty

local function addMenuItemTelemetry(items)
	local list = {}
	for _, item in items do
		if typeof(item.id) == "string" and item.id ~= "" then
			table.insert(list, item.id)
		end
	end
	local availableMenuItemIds = table.concat(list, ",")

	local menuItemTelemetry = {}
	for _, item in items do
		if not item.onActivated or typeof(item.id) ~= "string" or item.id == "" then
			table.insert(menuItemTelemetry, item)
		else
			local clone = table.clone(item)
			function clone.onActivated(_, _, _)
				item.onActivated(nil, nil, {
					menuItemId = item.id,
					availableMenuItemIds = availableMenuItemIds,
				})
			end
			table.insert(menuItemTelemetry, clone)
		end
	end
	return menuItemTelemetry
end

local function SduiOverflowMenu(props)
	local uidRefString = useUidRefString()
	local menuKey = if FFlagLuaAppSduiGameTileFeedback and props.menuKey
		then props.menuKey
		else `sdui-overflow-menu-{uidRefString.current}`

	local anchorPoint = props.anchorPoint or Vector2.new(0, 0)
	local position = props.position or UDim2.new(0, 0, 0, 0)

	local v
	local v2
	if FFlagLuaAppSduiGameTileFeedback then
		v = props.hasOverflowButton == nil or props.hasOverflowButton
		v2 = props.shouldShowAnchor == nil or props.shouldShowAnchor
	end

	local result
	if FFlagLuaAppSduiGameTileFeedback then
		result = React.useMemo(function()
			if not props.includeMenuItemTelemetry then
				return props.items
			end

			return addMenuItemTelemetry(props.items)
		end, { props.items, props.includeMenuItemTelemetry })
	end

	local callback = React.useCallback(function()
		getOverflowMenuSignalStore().closeMenu(menuKey)
	end, { menuKey })
	local backButtonBinding = useBackButtonBinding(callback)

	local menuItems = if FFlagLuaAppSduiGameTileFeedback then result else props.items
	local count = 0
	for _ in menuItems do
		count += 1
	end
	if count ~= #menuItems then
		local menuItems2 = {}
		for _, menuItem in menuItems do
			table.insert(menuItems2, menuItem)
		end
		menuItems = menuItems2
	end

	if FFlagSduiOverflowMenuHideWhenEmpty and #menuItems == 0 then
		return nil
	end

	local hasLayoutOrder = props.layoutOrder ~= nil
	local props2 = {
		anchorPoint = if hasLayoutOrder then nil else anchorPoint,
		anchorPosition = if hasLayoutOrder then nil else position,

		menuItems = menuItems,
		menuKey = menuKey,
		buttonVariant = props.buttonVariant,
		buttonIconSize = props.buttonSize,
		buttonIcon = props.buttonIcon,
		buttonIconBackgroundStyle = props.buttonIconBackgroundStyle,
		menuItemSize = props.menuItemSize,
		popoverAlign = props.popoverAlign,
		popoverSide = props.popoverSide,
		menuWidth = props.menuWidth,
		hasOverflowButton = not FFlagLuaAppSduiGameTileFeedback or v,
		shouldShowAnchor = not FFlagLuaAppSduiGameTileFeedback or v2,
		buttonIsCircular = props.buttonIsCircular,
		buttonTag = props.buttonTag,
		setFocusRef =
			if FFlagLuaAppSduiGameTileFeedback and props.setFocusRef then props.setFocusRef else backButtonBinding,
		onMenuOpenChanged = if FFlagLuaAppSduiGameTileFeedback then props.onMenuOpenChanged else nil,
		zIndex = if FFlagLuaAppSduiGameTileFeedback then props.zIndex else nil,
	}
	if hasLayoutOrder then
		return React.createElement(Foundation.View, {
			LayoutOrder = props.layoutOrder,
			tag = "auto-xy",
		}, {
			OverflowMenu = React.createElement(OverflowMenu, props2),
		})
	end
	return React.createElement(OverflowMenu, props2)
end

return React.memo(SduiOverflowMenu)