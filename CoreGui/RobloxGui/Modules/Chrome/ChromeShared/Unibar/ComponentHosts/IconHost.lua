local ChromeShared = script:FindFirstAncestor("ChromeShared")

local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local React = require(CorePackages.Packages.React)

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls
local FFlagEnableWhatsNew = SharedFlags.FFlagEnableWhatsNew
local FFlagAllowGrayUnsupportedFeatures = SharedFlags.FFlagAllowGrayUnsupportedFeatures

local whatsNewAnchor =
	if FFlagEnableWhatsNew then require(CorePackages.Workspace.Packages.WhatsNew).WhatsNewAnchor else nil

local Flags = require(script.Parent.Parent.Parent.Parent.Flags)
local FFlagUnibarMenuOpenHamburger = Flags.FFlagUnibarMenuOpenHamburger
local FFlagUnibarMenuOpenSubmenu = Flags.FFlagUnibarMenuOpenSubmenu

local ChromeSharedFlags = require(ChromeShared.Flags)
local FFlagChromeNineDotActivityIndicator = ChromeSharedFlags.FFlagChromeNineDotActivityIndicator
local FFlagTokenizeUnibarConstantsWithStyleProvider = ChromeSharedFlags.FFlagTokenizeUnibarConstantsWithStyleProvider

local UIBlox = require(CorePackages.Packages.UIBlox)

local Foundation = require(CorePackages.Packages.Foundation)
local useCursor = Foundation.Hooks.useCursor
local StatusIndicator = Foundation.StatusIndicator
local StatusIndicatorVariant = Foundation.Enums.StatusIndicatorVariant

local Interactable = UIBlox.Core.Control.Interactable
local ControlState = UIBlox.Core.Control.Enum.ControlState
local useStyle = UIBlox.Core.Style.useStyle
local withTooltip = UIBlox.App.Dialog.TooltipV2.withTooltip

local Constants = require(ChromeShared.Unibar.Constants)

local Service = require(ChromeShared.Service)
local ChromeAnalytics = require(ChromeShared.Analytics.ChromeAnalytics)
local Chrome = require(CorePackages.Workspace.Packages.Chrome)
local UnibarStyle = Chrome.UnibarStyle

local useObservableValue = require(ChromeShared.Hooks.useObservableValue)
local useMappedObservableValueBinding = require(ChromeShared.Hooks.useMappedObservableValueBinding)
local useTimeHysteresis = require(ChromeShared.Hooks.useTimeHysteresis)
local shouldRejectMultiTouch = require(ChromeShared.Utility.shouldRejectMultiTouch)

local ChatNotificationBadge = require(script.Parent.ChatNotificationBadge)
local NineDotActivityIndicator = require(script.Parent.NineDotActivityIndicator)
local NineDotNotificationBadge = require(script.Parent.NineDotNotificationBadge)

local isInExperienceUIVREnabled = require(CorePackages.Workspace.Packages.SharedExperimentDefinition).isInExperienceUIVREnabled
local isSpatial
local Panel3DInSpatialUI
local panelType
local TooltipOrientation
local TooltipCallout
local SPATIAL_TOOLTIP_SPACING

local object
if isInExperienceUIVREnabled then
	isSpatial = require(CorePackages.Workspace.Packages.AppCommonLib).isSpatial
	local VrSpatialUi = require(CorePackages.Workspace.Packages.VrSpatialUi)
	Panel3DInSpatialUI = VrSpatialUi.Panel3DInSpatialUI
	panelType = VrSpatialUi.Constants.PanelType
	TooltipOrientation = UIBlox.App.Dialog.Enum.TooltipOrientation
	TooltipCallout = UIBlox.App.Dialog.TooltipCallout
	SPATIAL_TOOLTIP_SPACING = VrSpatialUi.Constants.SPATIAL_TOOLTIP_SPACING
	local uiManager = VrSpatialUi.UIManager
	local mappedSignal = require(ChromeShared.Service.ChromeUtils).MappedSignal
	local bottomBarVisibility = uiManager.getInstance():getBottomBarVisibility()
	if bottomBarVisibility and isSpatial() then
		object = mappedSignal.new(bottomBarVisibility, function()
			return bottomBarVisibility:get()
		end)
	end
end

local MenuIconContext =
	if FFlagEnableConsoleExpControls then require(ChromeShared.Parent.Parent.TopBar.Components.MenuIconContext) else nil

local valuesByKey = {}

function areTooltipsDisplaying(): boolean
	local now = tick()
	for _, value in valuesByKey do
		if value.displaying or now - value.time < 0.15 then
			return true
		end
	end
	return false
end

function logTooltipState(id, displaying: boolean)
	if not valuesByKey[id] or valuesByKey[id].displaying ~= displaying then
		valuesByKey[id] = {
			displaying = displaying,
			time = tick(),
		}
	end
end

function NotificationBadge(props)
	if not props.integration then
		return nil
	end

	local notification = props.integration.integration and props.integration.integration.notification or nil
	local state, setState = React.useBinding(notification and notification:get().value or 0)
	local state2, setState2 = React.useState(false)

	React.useEffect(function()
		if not notification then
			return
		end

		local connection = notification:connect(function()
			local value = notification:get().value or 0
			setState2(value > 0)
			setState(value)
		end)
		return function()
			connection:disconnect()
		end
	end, { props.integration.integration.id })

	local ICON_BADGE_OFFSET_X, ICON_BADGE_OFFSET_Y

	if FFlagTokenizeUnibarConstantsWithStyleProvider then
		local result = UnibarStyle.use()
		ICON_BADGE_OFFSET_X = result.ICON_BADGE_OFFSET_X
		ICON_BADGE_OFFSET_Y = result.ICON_BADGE_OFFSET_Y
	else
		ICON_BADGE_OFFSET_X = Constants.ICON_BADGE_OFFSET_X
		ICON_BADGE_OFFSET_Y = Constants.ICON_BADGE_OFFSET_Y
	end

	local minBadgeCount = props.minBadgeCount or 0

	local hasNotificationBadge = state2 or minBadgeCount > 0

	local value = state:map(function(value)
		return math.min(math.max(value, minBadgeCount), 99)
	end)

	return React.createElement(
		"Frame",
		{
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Visible = props.toggleTransition and props.toggleTransition:map(function(_)
				return true
			end) or true,
			ZIndex = 2,
		},
		{
			Badge = if hasNotificationBadge
				then React.createElement(StatusIndicator, {
					value = value,
					variant = StatusIndicatorVariant.Emphasis,
					AnchorPoint = Vector2.new(0, 0),
					Position = UDim2.new(0, ICON_BADGE_OFFSET_X, 0, ICON_BADGE_OFFSET_Y),
				})
				else nil,

			ActivityIndicator = if FFlagChromeNineDotActivityIndicator and props.integration.id == "nine_dot"
				then React.createElement(NineDotActivityIndicator, {
					hasNotificationBadge = hasNotificationBadge,
					position = UDim2.new(0, ICON_BADGE_OFFSET_X, 0, ICON_BADGE_OFFSET_Y),
					visible = props.showNineDotActivityIndicator == true,
				})
				else nil,
		}
	)
end

function NotificationIndicator(props)
	local observableValue = useObservableValue(Service:notificationIndicator())
	props.setIconVisible(not observableValue)

	return (React.createElement("Frame", {
		Name = "NotificationIndicatorFrame",
		Size = UDim2.new(1, 0, 1, 0),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
	}, {
		IntegrationIcon = observableValue and observableValue.component(props) or nil,
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
		}),
	}))
end

function HighlightCircle(props)
	local ICON_HIGHLIGHT_SIZE
	if FFlagTokenizeUnibarConstantsWithStyleProvider then
		ICON_HIGHLIGHT_SIZE = UnibarStyle.use().ICON_HIGHLIGHT_SIZE
	else
		ICON_HIGHLIGHT_SIZE = Constants.ICON_HIGHLIGHT_SIZE
	end

	return React.createElement("Frame", {
		Name = props.name or "Highlighter",
		Size = ICON_HIGHLIGHT_SIZE,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		BackgroundColor3 = props.color.Color,
		BackgroundTransparency = props.color.Transparency,
		BorderSizePixel = 0,
		Visible = props.visible,
	}, {
		corner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})
end

function TooltipButton(props)
	local ICON_HIGHLIGHT_SIZE = if FFlagTokenizeUnibarConstantsWithStyleProvider
		then UnibarStyle.use().ICON_HIGHLIGHT_SIZE
		else Constants.ICON_HIGHLIGHT_SIZE

	local ref = React.useRef(nil)
	local secondaryAction = props.integration.integration.secondaryAction
	local draggable = props.integration.integration.draggable or false
	local ref2 = React.useRef(nil)

	React.useEffect(function()
		return function()
			if ref2.current then
				ref2.current:Disconnect()
				ref2.current = nil
			end
		end
	end, {})

	local timeHysteresis, fn

	if secondaryAction then
		timeHysteresis, fn = useTimeHysteresis(0.05, 0.15, 0.35)
	else
		timeHysteresis, fn = useTimeHysteresis(0.6, 0.65, 0.7)
	end

	local timeHysteresis2, fn2 = useTimeHysteresis(0, 0, 0.65)
	local state, setState = React.useState(false)

	local timeHysteresis3, fn3 = useTimeHysteresis(0, 1)
	local spatial = if isInExperienceUIVREnabled then isSpatial() else nil

	local observableValue = if isInExperienceUIVREnabled then useObservableValue(Service:getTopBarVisibiity()) else nil

	local observableValue2 = if isInExperienceUIVREnabled and object then useObservableValue(object) else nil

	local flag = false
	if isInExperienceUIVREnabled and spatial and not observableValue and not observableValue2 then
		flag = true
		draggable = draggable and not flag
	end

	local onStateChanged = React.useCallback(
		function(p, p2)
			if isInExperienceUIVREnabled and flag then
				return
			end

			if
				p2 == ControlState.Selected and (p == ControlState.Default or p == ControlState.Hover)
				or p2 == ControlState.Selected and p == ControlState.Default
			then
				Service:setSelected(props.integration.id)
			end

			local hovered = p2 ~= ControlState.Default
			props.setHovered(hovered)
			local isHover = p2 == ControlState.Hover
			fn(isHover, isHover and timeHysteresis2 or areTooltipsDisplaying())
			if isHover then
				Service:onIntegrationHovered():fire(props.integration.id)
			end
			if not hovered then
				fn3(false)
			end
		end,
		if isInExperienceUIVREnabled then {
			props.setHovered,
			fn,
			fn3,
			timeHysteresis2,
			spatial,
			flag,
		} else { props.setHovered, fn, fn3, timeHysteresis2 }
	)

	local callback = React.useCallback(function(_, input)
		if not draggable then
			return
		end

		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			local position = input.Position
			fn3(true, true)
			ChromeAnalytics.default:onIconTouchBegan(props.integration.id)

			if not ref2.current then
				ref2.current = UserInputService.InputChanged:Connect(function(input2, _)
					if shouldRejectMultiTouch(input, input2) then
						return
					end

					if Service:isWindowOpen(props.integration.id) or not ref2.current then
						return
					end

					local inputPosition = input2.Position

					local distance = math.abs((position - inputPosition).Magnitude)

					if distance > Constants.DRAG_MAGNITUDE_THRESHOLD then
						ChromeAnalytics.default:onIconDrag(props.integration.id)
						Service:storeChromeInteracted()
						Service:toggleWindow(props.integration.id)
						Service:gesture(props.integration.id, ref2, input)
					end
				end)
			end
		end
	end, { draggable })
	local callback2 = React.useCallback(function(_, input)
		if not draggable then
			return
		end

		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			fn3(false)
			if ref2.current then
				ref2.current:Disconnect()
				ref2.current = nil
				Service:gesture(props.integration.id, nil)
			end
		end
	end, { draggable })

	local active = (timeHysteresis or timeHysteresis2 or state) and not timeHysteresis3
	if isInExperienceUIVREnabled and active and flag then
		active = false
	end

	logTooltipState(props.integration.id, active)

	local menuIcon = if FFlagEnableConsoleExpControls then React.useContext(MenuIconContext) else nil

	local callback3 = React.useCallback(function(p)
		local id
		if FFlagEnableConsoleExpControls then
			id = Service:menuList():get()[1].id
		end

		return React.createElement(Interactable, {
			Name = (if FFlagEnableConsoleExpControls then Constants.ICON_NAME_PREFIX else "IconHitArea_")
				.. props.integration.id,
			Size = ICON_HIGHLIGHT_SIZE,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			onStateChanged = onStateChanged,
			ref = ref,
			SelectionOrder = if FFlagUnibarMenuOpenHamburger or FFlagUnibarMenuOpenSubmenu
				then props.integration.order
				else 100 - props.integration.order,
			Position = props.isCurrentlyOpenSubMenu:map(function(flag: boolean?)
				return UDim2.new(0.5, 0, 0.5, if not FFlagEnableConsoleExpControls and flag then 1 else 0)
			end),
			SelectionImageObject = useCursor(Foundation.Enums.CursorType.SkinToneCircle),
			SelectionGroup = true,
			SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
			SelectionBehaviorDown = props.isCurrentlyOpenSubMenu:map(function(flag: boolean?)
				if active and secondaryAction or flag then
					return Enum.SelectionBehavior.Escape
				end
				return Enum.SelectionBehavior.Stop
			end),
			NextSelectionLeft =
				if FFlagEnableConsoleExpControls and props.integration.id == id then menuIcon.menuIconRef else nil,

			[React.Change.AbsolutePosition] = p,
			[React.Change.AbsoluteSize] = p,
			[React.Event.InputBegan] = callback,
			[React.Event.InputEnded] = callback2,
			[React.Event.Activated] = function()
				if isInExperienceUIVREnabled and spatial then
					if flag then
						return
					end
					Service:onTriggerVRToggleButton():fire(true)
				end

				fn3(true, true)
				props.integration.activated()
				if ref2.current then
					ref2.current:Disconnect()
					ref2.current = nil
					Service:gesture(props.integration.id, nil)
				end
			end,
		}, {
			corner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})
	end, {
		onStateChanged,
		fn,
		fn3,
		callback,
		callback2,
		props.isCurrentlyOpenSubMenu,
		active,
		secondaryAction,
		if isInExperienceUIVREnabled then flag else nil,
		if FFlagEnableConsoleExpControls then menuIcon.menuIconRef else nil,
	})

	local ref3 = React.useRef(nil)
	local callback4 = React.useCallback(function(current)
		local mouseEnterConnection
		local mouseLeaveConnection
		local destroyingConnection
		local function callback()
			if mouseEnterConnection then
				mouseEnterConnection:disconnect()
				mouseEnterConnection = nil
			end
			if mouseLeaveConnection then
				mouseLeaveConnection:disconnect()
				mouseLeaveConnection = nil
			end
			if destroyingConnection then
				destroyingConnection:disconnect()
				destroyingConnection = nil
			end
		end

		if current ~= ref3.current then
			pcall(callback)
			if current then
				mouseEnterConnection = current.MouseEnter:Connect(function()
					fn2(true, true)
				end)
				mouseLeaveConnection = current.MouseLeave:Connect(function()
					fn2(false)
				end)
				destroyingConnection = current.Destroying:Connect(function()
					fn2(false)
				end)
			end
			ref3.current = current
		end
	end, { fn2 })

	local buttonProps = if secondaryAction
		then {
			text = secondaryAction.label,
			onStateChanged = function(_, p)
				if p == ControlState.Selected then
					setState(true)
				else
					setState(false)
				end
			end,
			onActivated = function()
				secondaryAction.activated(props.integration)
			end,
			NextSelectionUp = ref,
			NextSelectionLeft = ref,
			NextSelectionRight = ref,
			NextSelectionDown = ref,
		}
		else nil

	if isInExperienceUIVREnabled and spatial then
		local state2, setState2 = React.useBinding(Vector2.zero)
		local state3, setState3 = React.useBinding(Vector2.zero)

		local callback5 = React.useCallback(function(guiObject)
			setState2(guiObject.AbsolutePosition)
			setState3(guiObject.AbsoluteSize)
		end, { setState2, setState3 })

		return React.createElement(React.Fragment, nil, {
			VRSpatialTooltip = if active and Panel3DInSpatialUI
				then React.createElement(Panel3DInSpatialUI, {
					panelType = panelType.ToolTipsContainer,
					renderFunction = function(vector2: Vector2)
						local vector2_2 = Vector2.new(
							state2:getValue().X + state3:getValue().X / 2,
							vector2.Y - SPATIAL_TOOLTIP_SPACING
						)
						return React.createElement(TooltipCallout, {
							textAlignment = Enum.TextXAlignment.Center,
							headerText = props.integration.integration.label,
							orientation = TooltipOrientation.Top,
							distanceOffset = 0,
							triggerPointCenter = vector2_2,
							contentOffsetVector = Vector2.zero,
							triggerPointRadius = Vector2.zero,
							buttonProps = buttonProps,
							ref = if secondaryAction then callback4 else nil,
						})
					end,
				})
				else nil,
			callback3(callback5),
		})
	end
	return withTooltip({
		headerText = props.integration.integration.label,
		hotkeyCodes = props.integration.integration.hotkeyCodes,
		textAlignment = Enum.TextXAlignment.Left,
		buttonProps = buttonProps,
		ref = if secondaryAction then callback4 else nil,
	}, {
		active = active,
		guiTarget = CoreGui,
		DisplayOrder = 10,
	}, callback3)
end

function IconHost(props)
	if not props.integration or not props.integration.component then
		warn("IconHost has no component to render")
	end

	local visible, setVisible = React.useBinding(false)
	local visible2, setVisible2 = React.useBinding(true)

	local style = useStyle()

	local theme = style.Theme
	local backgroundOnHover = theme.BackgroundOnHover

	local ICON_CELL_WIDTH
	if FFlagTokenizeUnibarConstantsWithStyleProvider then
		ICON_CELL_WIDTH = UnibarStyle.use().ICON_CELL_WIDTH
	else
		ICON_CELL_WIDTH = Constants.ICON_CELL_WIDTH
	end

	local mappedObservableValueBinding = useMappedObservableValueBinding(
		Service:currentSubMenu(),
		function(id)
			return id == props.integration.id
		end
	)

	local isDisabled = FFlagAllowGrayUnsupportedFeatures and props.integration.integration.isDisabled == true

	local children = {
		React.createElement(FFlagAllowGrayUnsupportedFeatures and isDisabled and "CanvasGroup" or "Frame", {
			Name = "IntegrationIconFrame",
			Size = UDim2.new(1, 0, 1, 0),
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			Visible = visible2,
			GroupTransparency = if FFlagAllowGrayUnsupportedFeatures and isDisabled then 0.5 else nil,
		}, {
			IntegrationIcon = props.integration and props.integration.component and props.integration.component(props)
				or nil,

			UIListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
			}),
		}),
		if props.integration.integration.flashNotificationSource
			then React.createElement(NotificationIndicator, {
				integration = props.integration,
				setIconVisible = setVisible2,
			})
			else nil,

		React.createElement(HighlightCircle, {
			name = "SelectedHighlighter",
			color = backgroundOnHover,
			visible = mappedObservableValueBinding,
		}),
		React.createElement(HighlightCircle, {
			name = "Highlighter",
			color = backgroundOnHover,
			visible = visible,
		}),
		if props.integration.id == "chat"
			then React.createElement(ChatNotificationBadge, {
				iconHostProps = props,
				NotificationBadge = NotificationBadge,
			})
			elseif FFlagChromeNineDotActivityIndicator and props.integration.id == "nine_dot"
			then React.createElement(NineDotNotificationBadge, {
				iconHostProps = props,
				NotificationBadge = NotificationBadge,
			})
			else React.createElement(NotificationBadge, props),
		if props.disableButtonBehaviors then nil else React.createElement(TooltipButton, {
			integration = props.integration,
			setHovered = setVisible,
			isCurrentlyOpenSubMenu = mappedObservableValueBinding,
		}),
	}

	local props2 = {
		Size = UDim2.new(0, ICON_CELL_WIDTH, 0, ICON_CELL_WIDTH),
		LayoutOrder = props.integration.order,
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		Position = props.position,
		Visible = props.visible,
		ZIndex = if FFlagEnableConsoleExpControls then nil else props.integration.order,
	}

	if FFlagEnableWhatsNew then
		return React.createElement("Frame", props2, {
			WhatsNewAnchor = React.createElement(whatsNewAnchor, {
				anchorId = props.integration.id,
				tag = "size-full",
			}, children),
		})
	end

	return React.createElement("Frame", props2, children)
end

return IconHost