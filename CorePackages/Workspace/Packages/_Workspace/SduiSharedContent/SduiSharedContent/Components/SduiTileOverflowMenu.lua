local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local AppBlox = require(parent.AppBlox)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Responsive = require(parent.Responsive)
local SduiCoreSystem = require(parent.SduiCoreSystem)

local GetInputModeStore = Responsive.GetInputModeStore
local InputSize = Foundation.Enums.InputSize
local getSduiComponentWrapper = SduiCoreSystem.getSduiComponentWrapper
local useGameTileOverflowMenuFocusNavigation = require(parent.GameTile).useGameTileOverflowMenuFocusNavigation
local useOverflowMenuOpen = AppBlox.useOverflowMenuOpen
local useTokens = Foundation.Hooks.useTokens

local FFlagSduiGameTileDirectAction = require(parent.SharedFlags).FFlagSduiGameTileDirectAction

local function SduiTileOverflowMenu(props)
	local tokens = useTokens()
	local overflowMenuOpen = useOverflowMenuOpen(props.menuKey)

	local setFocusRef = useGameTileOverflowMenuFocusNavigation(
		props.menuKey,
		props.isSelected,
		props.parentRef,
		props.onMenuOpenChanged
	)

	local isPointer
	if FFlagSduiGameTileDirectAction then
		isPointer = GetInputModeStore(false).getLastInputType(false) == Responsive.Input.Pointer
	end

	if not props.isHovered and not props.isSelected and not overflowMenuOpen then
		return nil
	end

	if
		FFlagSduiGameTileDirectAction
		and props.directActionComponentConfig
		and props.isHovered
		and not overflowMenuOpen
		and isPointer
	then
		return React.createElement(getSduiComponentWrapper(props.directActionComponentConfig), {
			componentConfig = props.directActionComponentConfig,
			debugName = "SduiTileOverflowMenu.DirectAction",
			sduiContext = props.sduiContext,
			extraLocalProps = {
				anchorPoint = Vector2.new(1, 0),
				position = UDim2.new(1, -tokens.Padding.Medium, 0, tokens.Padding.Medium),
				zIndex = props.zIndex,
			},
		})
	end

	return React.createElement(getSduiComponentWrapper(props.componentConfig), {
		componentConfig = props.componentConfig,
		debugName = props.debugName,
		sduiContext = props.sduiContext,
		extraLocalProps = {
			anchorPoint = Vector2.new(1, 0),
			buttonIconBackgroundStyle = tokens.Color.OverMedia.OverMedia_0,
			buttonSize = InputSize.Small,
			hasOverflowButton = if FFlagSduiGameTileDirectAction
				then isPointer
				else GetInputModeStore(false).getLastInputType(false) == Responsive.Input.Pointer,
			includeMenuItemTelemetry = true,
			menuKey = props.menuKey,
			onMenuOpenChanged = props.onMenuOpenChanged,
			position = UDim2.new(1, -tokens.Padding.Medium, 0, tokens.Padding.Medium),
			setFocusRef = setFocusRef,
			shouldShowAnchor = props.isHovered,
			zIndex = props.zIndex,
		},
	})
end

return React.memo(SduiTileOverflowMenu)