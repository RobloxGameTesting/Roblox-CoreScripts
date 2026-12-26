local ChromeShared = script:FindFirstAncestor("ChromeShared")

local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls
local FFlagEnableMenuTrailingBadge = SharedFlags.FFlagEnableMenuTrailingBadge
local FFlagAllowGrayUnsupportedFeatures = SharedFlags.FFlagAllowGrayUnsupportedFeatures
local defineFastFlag = game:DefineFastFlag("AvatarSwitcherHamburgerExposure", false)
local defineFastString = game:DefineFastString("AvatarSwitcherIXPLayer", "UIEcosystem.User.Migration")

local Flags = require(script.Parent.Parent.Parent.Flags)
local FFlagUnibarMenuOpenSubmenu = Flags.FFlagUnibarMenuOpenSubmenu

local ChromeSharedFlags = require(ChromeShared.Flags)
local FFlagTokenizeUnibarConstantsWithStyleProvider = ChromeSharedFlags.FFlagTokenizeUnibarConstantsWithStyleProvider

local React = require(CorePackages.Packages.React)
local UIBlox = require(CorePackages.Packages.UIBlox)

local gamepadUtils =
	if FFlagEnableConsoleExpControls then require(CorePackages.Workspace.Packages.InputUi).Gamepad.GamepadUtils else nil

local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local useStyle = UIBlox.Core.Style.useStyle
local Interactable = UIBlox.Core.Control.Interactable
local ControlState = UIBlox.Core.Control.Enum.ControlState
local VerticalScrollView = UIBlox.App.Container.VerticalScrollView
local ScrollBarType = UIBlox.App.Container.Enum.ScrollBarType
local ReactOtter = require(CorePackages.Packages.ReactOtter)
local IXPServiceWrapper = require(CorePackages.Workspace.Packages.IxpServiceWrapper).IXPServiceWrapper

local Foundation = require(CorePackages.Packages.Foundation)
local useCursor = Foundation.Hooks.useCursor

local Service = require(ChromeShared.Service)
local Chrome = require(CorePackages.Workspace.Packages.Chrome)
local ViewportUtil = require(ChromeShared.Service.ViewportUtil)
local Constants = require(ChromeShared.Unibar.Constants)

local MenuIconContext =
	if FFlagEnableConsoleExpControls then require(ChromeShared.Parent.Parent.TopBar.Components.MenuIconContext) else nil

local SubMenuContext = require(ChromeShared.Unibar.SubMenuContext)
local MenuTrailingBadge = if FFlagEnableMenuTrailingBadge then require(ChromeShared.Unibar.MenuTrailingBadge) else nil
local UnibarStyle = Chrome.UnibarStyle

local UserInputService = game:GetService("UserInputService")

local useChromeMenuItems = require(ChromeShared.Hooks.useChromeMenuItems)
local useObservableValue = require(ChromeShared.Hooks.useObservableValue)
local useTopbarInsetHeight = require(ChromeShared.Hooks.useTopbarInsetHeight)
local useMappedObservableValue = require(ChromeShared.Hooks.useMappedObservableValue)

local defineFastFlag2 = game:DefineFastFlag("FixChromeIntegrationLayoutBug", false)

local isSpatial = require(CorePackages.Workspace.Packages.AppCommonLib).isSpatial

local isInExperienceUIVREnabled = require(CorePackages.Workspace.Packages.SharedExperimentDefinition).isInExperienceUIVREnabled
local InExperienceUIVRIXP = require(CorePackages.Workspace.Packages.SharedExperimentDefinition).InExperienceUIVRIXP

local UIManager
if isInExperienceUIVREnabled then
	local VrSpatialUi = require(CorePackages.Workspace.Packages.VrSpatialUi)
	UIManager = VrSpatialUi.UIManager
end

local IconHost = require(ChromeShared.Unibar.ComponentHosts.IconHost)
local RoundedSlot = Foundation.Enums.CursorType.RoundedSlot

local vector2 = Vector2.new(0, 0)

local _ = {
	Closed = 0,
	Open = 1,
}
local currentSet = {}

local function isOverDisabledRow(vector: Vector2): boolean
	for _, instance in CoreGui:GetGuiObjectsAtPosition(vector.X, vector.Y) do
		for ancestor in currentSet do
			if instance == ancestor or instance:IsDescendantOf(ancestor) then
				return true
			end
		end
	end
	return false
end
local items = {}
local currentObservableValue

function MenuRow(props)
	local style = useStyle()

	local theme = style.Theme
	local options = {
		Color = Color3.new(0, 0, 0),
		Transparency = 1,
	}
	local ICON_SIZE, SUB_MENU_ROW_HEIGHT, SUBMENU_PADDING_LEFT, SUBMENU_PADDING_RIGHT
	local SUBMENU_ROW_LABEL_FONT, SUBMENU_ROW_PADDING, SUBMENU_ROW_CORNER_RADIUS

	if FFlagTokenizeUnibarConstantsWithStyleProvider then
		local result = UnibarStyle.use()
		ICON_SIZE = result.ICON_SIZE
		SUB_MENU_ROW_HEIGHT = result.SUB_MENU_ROW_HEIGHT
		SUBMENU_PADDING_LEFT = result.SUBMENU_PADDING_LEFT
		SUBMENU_PADDING_RIGHT = result.SUBMENU_PADDING_RIGHT
		SUBMENU_ROW_LABEL_FONT = result.SUBMENU_ROW_LABEL_FONT
		SUBMENU_ROW_PADDING = result.SUBMENU_ROW_PADDING
		SUBMENU_ROW_CORNER_RADIUS = result.SUBMENU_ROW_CORNER_RADIUS
	else
		ICON_SIZE = Constants.ICON_SIZE
		SUB_MENU_ROW_HEIGHT = Constants.SUB_MENU_ROW_HEIGHT
		SUBMENU_PADDING_LEFT = Constants.SUBMENU_PADDING_LEFT
		SUBMENU_PADDING_RIGHT = Constants.SUBMENU_PADDING_RIGHT
		SUBMENU_ROW_LABEL_FONT = Constants.SUBMENU_ROW_LABEL_FONT
		SUBMENU_ROW_PADDING = Constants.SUBMENU_ROW_PADDING
		SUBMENU_ROW_CORNER_RADIUS = Constants.SUBMENU_ROW_CORNER_RADIUS
	end

	local subMenu = React.useContext(SubMenuContext)
	local menuIcon = if FFlagEnableConsoleExpControls then React.useContext(MenuIconContext) else nil

	local state, setState = React.useBinding(options)

	local onStateChanged = React.useCallback(function(_, p)
		if p == ControlState.Pressed then
			setState(theme.BackgroundOnPress)
		elseif p == ControlState.Hover then
			setState(theme.BackgroundOnHover)
		else
			setState(options)
		end
	end)

	local menuTrailingBadgeConfig
	if FFlagEnableMenuTrailingBadge then
		menuTrailingBadgeConfig = props.integration.menuTrailingBadgeConfig
	end
	local isDisabled = FFlagAllowGrayUnsupportedFeatures and props.integration.isDisabled == true

	local ref = if FFlagAllowGrayUnsupportedFeatures then React.useRef(nil) else nil
	if FFlagAllowGrayUnsupportedFeatures then
		React.useEffect(function()
			local current = if ref then ref.current else nil
			if not isDisabled or not current then
				return nil
			end
			currentSet[current] = true
			return function()
				currentSet[current] = nil
			end
		end, { isDisabled })
	end

	local v
	if FFlagAllowGrayUnsupportedFeatures then
		v = { props.id, props.activated, props.integration, isDisabled }
	else
		v = { props.id }
	end
	local callback = React.useCallback(function()
		if FFlagAllowGrayUnsupportedFeatures and isDisabled then
			if props.integration.disabledActivated then
				props.integration.disabledActivated(props.integration)
			end
			return
		end

		if FFlagEnableConsoleExpControls then
			Service:disableFocusNav()
			GuiService.SelectedCoreObject = nil
			Service:setShortcutBar(nil)
			Service:selectedItem():set(nil)
		end

		props.activated()
	end, v)

	local styledTextLabel = React.createElement(StyledTextLabel, {
		size = if FFlagEnableMenuTrailingBadge
			then UDim2.fromScale(1, 1)
			else UDim2.new(1, -ICON_SIZE - SUBMENU_PADDING_LEFT - SUBMENU_PADDING_RIGHT, 1, 0),
		lineHeight = 1,
		fontStyle = SUBMENU_ROW_LABEL_FONT,
		colorStyle = if subMenu then {
				Color = theme.TextEmphasis.Color,
				Transparency = subMenu:map(function(value: number): number
					if FFlagAllowGrayUnsupportedFeatures and isDisabled then
						return 1 - value * 0.5
					end
					return 1 - value
				end),
			}
			elseif FFlagAllowGrayUnsupportedFeatures and isDisabled then {
				Color = theme.TextEmphasis.Color,
				Transparency = 1 - (1 - theme.TextEmphasis.Transparency) * 0.5,
			}
			else theme.TextEmphasis,
		text = props.integration.label,
		textTruncate = Enum.TextTruncate.AtEnd,
		textXAlignment = Enum.TextXAlignment.Left,
		fluidSizing = true,
		richText = true,
	})

	local label
	if FFlagEnableMenuTrailingBadge then
		label = React.createElement("Frame", {
			Size = UDim2.fromScale(0, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, {
			UIFlexItem = React.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }),
			StyledTextLabel = styledTextLabel,
		})
	else
		label = styledTextLabel
	end

	local rowContent = React.createElement(React.Fragment, nil, {
		UIPadding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, SUBMENU_PADDING_LEFT),
			PaddingRight = UDim.new(0, SUBMENU_PADDING_RIGHT),
		}),

		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, SUBMENU_ROW_PADDING),
		}),

		IconHost = React.createElement(IconHost, {
			integration = props,
			disableButtonBehaviors = true,
		}),

		Label = label,
		TrailingBadge = if FFlagEnableMenuTrailingBadge and menuTrailingBadgeConfig
			then React.createElement(MenuTrailingBadge, {
				integrationId = props.integration.id,
				config = menuTrailingBadgeConfig,
			})
			else nil,
	})

	local additionalCameraScaleIfNeeded
	if isInExperienceUIVREnabled and not InExperienceUIVRIXP:isSpatialUIScalingFixEnabled() then
		additionalCameraScaleIfNeeded = UIManager.getInstance():getAdditionalCameraScaleIfNeeded()
	else
		additionalCameraScaleIfNeeded = 1
	end

	return React.createElement(Interactable, {
		Size = UDim2.new(1, 0, 0, SUB_MENU_ROW_HEIGHT * additionalCameraScaleIfNeeded),
		BorderSizePixel = 0,
		BackgroundTransparency = state:map(function(value)
			return value.Transparency
		end),
		BackgroundColor3 = state:map(function(value)
			return value.Color
		end),
		SelectionImageObject = useCursor(RoundedSlot),
		[React.Event.Activated] = callback,
		ref = if FFlagAllowGrayUnsupportedFeatures then ref else nil,
		LayoutOrder = props.order,
		onStateChanged = onStateChanged,
		NextSelectionLeft = if FFlagEnableConsoleExpControls then menuIcon.menuIconRef else nil,
	}, {
		UICorner = React.createElement("UICorner", {
			CornerRadius = UDim.new(0, SUBMENU_ROW_CORNER_RADIUS),
		}),
		RowLabel = if defineFastFlag2
			then React.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				LayoutOrder = props.order,
			}, { RowContent = rowContent })
			else rowContent,
	})
end

function isLeft(horizontalAlignment): boolean
	return horizontalAlignment == Enum.HorizontalAlignment.Left
end

function SubMenu(props)
	local style = useStyle()

	local theme = style.Theme
	local ref = React.useRef(nil)
	local observableValue = useObservableValue(ViewportUtil.screenSize)
	local topbarInsetHeight = useTopbarInsetHeight()
	local UNIBAR_LEFT_MARGIN, ICON_CELL_WIDTH, UNIBAR_END_PADDING, SUB_MENU_ROW_HEIGHT
	local SUBMENU_CORNER_RADIUS, SUBMENU_BOTTOM_PADDING

	if FFlagTokenizeUnibarConstantsWithStyleProvider then
		local result = UnibarStyle.use()
		UNIBAR_LEFT_MARGIN = result.UNIBAR_LEFT_MARGIN
		ICON_CELL_WIDTH = result.ICON_CELL_WIDTH
		UNIBAR_END_PADDING = result.UNIBAR_END_PADDING
		SUB_MENU_ROW_HEIGHT = result.SUB_MENU_ROW_HEIGHT
		SUBMENU_CORNER_RADIUS = result.SUBMENU_CORNER_RADIUS
		SUBMENU_BOTTOM_PADDING = result.SUBMENU_BOTTOM_PADDING
	else
		UNIBAR_LEFT_MARGIN = Constants.UNIBAR_LEFT_MARGIN
		ICON_CELL_WIDTH = Constants.ICON_CELL_WIDTH
		UNIBAR_END_PADDING = Constants.UNIBAR_END_PADDING
		SUB_MENU_ROW_HEIGHT = Constants.SUB_MENU_ROW_HEIGHT
		SUBMENU_CORNER_RADIUS = Constants.SUBMENU_CORNER_RADIUS
		SUBMENU_BOTTOM_PADDING = Constants.SUBMENU_BOTTOM_PADDING
	end
	local halfSUB_MENU_ROW_HEIGHT = SUB_MENU_ROW_HEIGHT * 0.5
	React.useEffect(function()
		local function moveLeft() -- 2 equivalent calls inferred from this helper
			local isAncestor = ref.current and ref.current:IsAncestorOf(GuiService.SelectedCoreObject)
			if isAncestor then
				Service:setSelectedByOffset(-1)
			end
		end

		local function moveRight() -- 2 equivalent calls inferred from this helper
			local isAncestor = ref.current and ref.current:IsAncestorOf(GuiService.SelectedCoreObject)
			if isAncestor then
				Service:setSelectedByOffset(1)
			end
		end

		local inputChangedConnection
		if FFlagEnableConsoleExpControls then
			inputChangedConnection = UserInputService.InputChanged:Connect(function(_)
				local gamepadState = UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1)
				for _, state in gamepadState do
					local keyCode = state.KeyCode
					if keyCode ~= Enum.KeyCode.Thumbstick1 then
						continue
					end
					local stickByDeadzone = gamepadUtils.normalizeStickByDeadzone(Vector2.new(state.Position.X, state.Position.Y))

					local x = stickByDeadzone.X
					if x < -0.5 then
						moveLeft() -- inferred equivalent call
					elseif x > 0.5 then
						moveRight() -- inferred equivalent call
					end
				end
			end)
		end

		local inputBeganConnection = UserInputService.InputBegan:Connect(function(input)
			local keyCode = input.KeyCode
			if keyCode == Enum.KeyCode.Left or keyCode == Enum.KeyCode.DPadLeft then
				moveLeft() -- inferred equivalent call
			elseif keyCode == Enum.KeyCode.Right or keyCode == Enum.KeyCode.DPadRight then
				moveRight() -- inferred equivalent call
			end
		end)

		return function()
			if FFlagEnableConsoleExpControls then
				inputChangedConnection:Disconnect()
			end
			inputBeganConnection:Disconnect()
		end
	end, {})

	if defineFastFlag then
		React.useEffect(function()
			IXPServiceWrapper:LogFlagLinkedUserLayerExposure(defineFastString)
		end, {})
	end

	local sum = topbarInsetHeight + ICON_CELL_WIDTH
	local v = if props and props.items then SUB_MENU_ROW_HEIGHT * #props.items else 0
	local additionalCameraScaleIfNeeded
	if isInExperienceUIVREnabled and not InExperienceUIVRIXP:isSpatialUIScalingFixEnabled() then
		additionalCameraScaleIfNeeded = UIManager.getInstance():getAdditionalCameraScaleIfNeeded()
	else
		additionalCameraScaleIfNeeded = 1
	end

	local product = v * additionalCameraScaleIfNeeded
	local v2 = if props.panelSize then props.panelSize.Y else product
	local spatial = isInExperienceUIVREnabled and isSpatial()

	local y = if spatial then math.min(product, v2) else math.min(observableValue.Y - sum, v)

	if not spatial and v > observableValue.Y - sum then
		local rounded = math.floor((observableValue.Y - sum) / SUB_MENU_ROW_HEIGHT)
		if SUB_MENU_ROW_HEIGHT * rounded + halfSUB_MENU_ROW_HEIGHT <= observableValue.Y - sum then
			y = SUB_MENU_ROW_HEIGHT * rounded + halfSUB_MENU_ROW_HEIGHT
		else
			y = SUB_MENU_ROW_HEIGHT * rounded - halfSUB_MENU_ROW_HEIGHT
		end
	end

	local children = {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		UISizeConstraint = React.createElement("UISizeConstraint", {
			MinSize = if not UserGameSettings.ReducedMotion and props.menuTransition
				then props.menuTransition:map(function(value)
					return Vector2.new(0, y * value)
				end)
				else Vector2.new(0, y),
		}),

		BottomPadding = React.createElement("Frame", {
			Size = UDim2.new(0, 0, 0, SUBMENU_BOTTOM_PADDING),
			BackgroundTransparency = 1,
			LayoutOrder = 10000,
		}),
	}
	for _, props2 in props.items do
		children[props2.id] = React.createElement(MenuRow, props2)
	end

	local mappedObservableValue = useMappedObservableValue(Service:orderAlignment(), isLeft)

	local product2 = style.Theme.BackgroundUIContrast.Transparency * style.Settings.PreferredTransparency

	local anchorPoint
	if spatial then
		anchorPoint = Vector2.new(0, 1)
	elseif mappedObservableValue then
		anchorPoint = Vector2.zero
	else
		anchorPoint = Vector2.new(1, 0)
	end

	return React.createElement("Frame", {
		Size = if spatial
			then UDim2.new(
				1,
				0,
				0,
				if spatial then math.min(product, v2) else product
			)
			else UDim2.new(0, ICON_CELL_WIDTH * 4 + UNIBAR_LEFT_MARGIN + UNIBAR_END_PADDING * 2, 0, 0),
		AnchorPoint = anchorPoint,
		Position =
			if spatial then UDim2.new(0, 0, 1, 0) else UDim2.new(0, -topbarInsetHeight - 2 + UNIBAR_LEFT_MARGIN, 0, 0),
		BackgroundColor3 = theme.BackgroundUIContrast.Color,
		BackgroundTransparency = if props.menuTransition
			then props.menuTransition:map(function(value)
				return product2 + (1 - product2) * (1 - value)
			end)
			else product2,

		AutomaticSize = if spatial then nil else Enum.AutomaticSize.Y,
		ref = ref,
		SelectionGroup = if FFlagEnableConsoleExpControls then true else nil,
		SelectionBehaviorDown = if FFlagEnableConsoleExpControls then Enum.SelectionBehavior.Stop else nil,
	}, {
		UICorner = React.createElement("UICorner", {
			CornerRadius = UDim.new(0, SUBMENU_CORNER_RADIUS),
		}),
		ScrollingFrame = React.createElement(VerticalScrollView, {
			size = UDim2.new(1, 0, 1, 0),
			canvasSizeY = UDim.new(0, if spatial then product else v),
			selectable = false,
			scrollBarType = ScrollBarType.Compact,
		}, children),
	})
end

return function(p)
	local children = {}

	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)
	local observableValue = useObservableValue(Service:currentSubMenu())

	local _, setState = React.useState(0)

	local chromeMenuItems = useChromeMenuItems()
	local children2 = {}

	local menuTransition, fn = ReactOtter.useAnimatedBinding(0, function(p)
		setState(p)
	end)

	React.useEffect(function()
		items = children2
		currentObservableValue = observableValue

		if observableValue then
			setState(0)
			fn(ReactOtter.spring(1, Constants.MENU_ANIMATION_SPRING))

			ref3.current = UserInputService.TouchStarted:Connect(function(p)
				vector2 = Vector2.new(p.Position.X, p.Position.Y)
			end)

			ref2.current = UserInputService.TouchTap:Connect(function(touchPositions)
				if touchPositions[1] - vector2 ~= Vector2.zero then
					return
				end

				if FFlagAllowGrayUnsupportedFeatures and isOverDisabledRow(touchPositions[1]) then
					return
				end

				local result = Service:currentSubMenu():get()
				if result then
					Service:toggleSubMenu(result)
				end
			end)

			ref.current = UserInputService.InputEnded:Connect(function(input, _)
				if isInExperienceUIVREnabled and isSpatial() and not InExperienceUIVRIXP:isMovePanelToCenter() then
					return
				end

				local isMouseButton1 = input.UserInputType == Enum.UserInputType.MouseButton1

				if
					FFlagAllowGrayUnsupportedFeatures
					and isMouseButton1
					and isOverDisabledRow(Vector2.new(input.Position.X, input.Position.Y))
				then
					return
				end

				local result = Service:currentSubMenu():get()
				if result and isMouseButton1 then
					Service:toggleSubMenu(result)
				end
			end)
		else
			setState(1)
			fn(ReactOtter.spring(0, Constants.MENU_ANIMATION_SPRING))
		end

		return function()
			if ref.current then
				ref.current:Disconnect()
				ref.current = nil
			end
			if ref2.current then
				ref2.current:Disconnect()
				ref2.current = nil
			end
			if ref3.current then
				ref3.current:Disconnect()
				ref3.current = nil
			end
		end
	end, { observableValue })

	if observableValue and chromeMenuItems then
		for _, chromeMenuItem in chromeMenuItems do
			if observableValue == chromeMenuItem.id then
				children2 = chromeMenuItem.children
				break
			end
		end
	end

	if #children2 > 0 then
		children[observableValue] = React.createElement(SubMenu, {
			items = children2,
			menuTransition = menuTransition,
			panelSize = p.panelSize,
		})
	elseif #items > 0 then
		children[currentObservableValue] = React.createElement(SubMenu, {
			items = items,
			menuTransition = menuTransition,
			panelSize = p.panelSize,
		})
	end

	return React.createElement("Frame", {
		Name = "SubMenuHost",
		Size = if isInExperienceUIVREnabled and isSpatial() then UDim2.new(1, 0, 1, 0) else UDim2.new(0, 0, 1, 0),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		ref = if FFlagUnibarMenuOpenSubmenu then p.subMenuHostRef else nil,
	}, React.createElement(SubMenuContext.Provider, { value = menuTransition }, children))
end