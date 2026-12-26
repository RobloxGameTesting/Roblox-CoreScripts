local drawer = script:FindFirstAncestor("Drawer")
local UserInputService = game:GetService("UserInputService")
local parent = drawer.Parent
local React = require(parent.React)
local ReactIs = require(parent.ReactIs)
local Foundation = require(parent.Foundation)
local ReactOtter = require(parent.ReactOtter)
local Signals = require(parent.Signals)
local GetDrawerVisibleStore = require(script.Parent.Parent.Stores.GetDrawerVisibleStore)
local useSetDrawerVisible = require(script.Parent.Parent.Hooks.useSetDrawerVisible)
local useSetDrawerShouldMount = require(script.Parent.Parent.Hooks.useSetDrawerShouldMount)
local useSetDrawerAnimating = require(script.Parent.Parent.Hooks.useSetDrawerAnimating)
local Scrim = require(script.Parent.Scrim)
local Constants = require(script.Parent.Parent.Constants)
local Types = require(script.Parent.Parent.Types)
local Enum2 = require(script.Parent.Parent.Enum)
local DrawerPanelStatus = Enum2.DrawerPanelStatus
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceWrapper = FocusNavigationUtils.FocusNavigableSurfaceWrapper
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local InputHandlers = require(parent.InputHandlers)

local SharedFlags = require(parent.SharedFlags)
local FFlagEnableDrawerAnimatingHook = SharedFlags.FFlagEnableDrawerAnimatingHook
local FFlagSideSheetOpenPeoplePage = SharedFlags.FFlagSideSheetOpenPeoplePage
local FFlagKeepSideSheetOpenBesideMenu = SharedFlags.FFlagKeepSideSheetOpenBesideMenu
local v = FFlagSideSheetOpenPeoplePage or FFlagKeepSideSheetOpenBesideMenu
local FFlagFixOverlayTopInsetForDeviceSafeInsets = SharedFlags.FFlagFixOverlayTopInsetForDeviceSafeInsets

local function fn(props)
	local setDrawerVisible = useSetDrawerVisible()
	local setDrawerShouldMount = useSetDrawerShouldMount()

	local fn2 = if FFlagEnableDrawerAnimatingHook then useSetDrawerAnimating() else function(_: boolean) end
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local state, setState = React.useBinding(DrawerPanelStatus.Scrollable)
	local result = React.useMemo(function()
		return state:map(function(value)
			return value == DrawerPanelStatus.Scrollable
		end)
	end, {})

	local zIndex = React.useMemo(function()
		return state:map(function(value): number
			if value == DrawerPanelStatus.Movable then
				return 3
			end
			return 1
		end)
	end, {})

	local backgroundColor = React.useMemo(function()
		local backgroundStyle = props.backgroundStyle
		if backgroundStyle == nil then
			return nil
		end
		if ReactIs.isBinding(backgroundStyle) then
			return backgroundStyle:map(function(value)
				return value.Color3
			end)
		end
		return backgroundStyle.Color3
	end, { props.backgroundStyle })

	local backgroundTransparency = React.useMemo(function()
		local backgroundStyle = props.backgroundStyle
		if backgroundStyle == nil then
			return nil
		end
		if ReactIs.isBinding(backgroundStyle) then
			return backgroundStyle:map(function(value)
				return value.Transparency
			end)
		end
		return backgroundStyle.Transparency
	end, { props.backgroundStyle })

	local topOffset = props.topOffset or 0
	local bottomOffset = props.bottomOffset or 0
	local leftOffset = props.leftOffset or 0
	local deviceSafeInsets = if FFlagFixOverlayTopInsetForDeviceSafeInsets then props.deviceSafeInsets else nil
	local allowOutsideInteraction = v and props.allowOutsideInteraction == true
	local current = props.menuWidth + leftOffset
	local ref3 = React.useRef(false)

	local callback = React.useCallback(
		function(p)
			if FFlagEnableDrawerAnimatingHook then
				fn2(false)
			end
			if state:getValue() == DrawerPanelStatus.Closing then
				setState(DrawerPanelStatus.Scrollable)
			end
			if p == -current then
				setDrawerShouldMount(false)
			end
		end,
		if v or FFlagEnableDrawerAnimatingHook then { current, fn2, setDrawerShouldMount } else {}
	)
	local menuPosX, fn3 = ReactOtter.useAnimatedBinding(-current, callback)

	local ref4 = React.useRef(current)
	ref4.current = current

	local ref5 = React.useRef(nil)
	local animatedBinding, fn4 = ReactOtter.useAnimatedBinding(1)

	local fn5 = if v
		then React.useCallback(function(p): boolean
			local current = ref5.current
			if current == nil then
				return false
			end

			local position = p.Position
			local absolutePosition = current.AbsolutePosition
			local absoluteSize = current.AbsoluteSize
			return position.X >= absolutePosition.X
				and position.X <= absolutePosition.X + absoluteSize.X
				and position.Y >= absolutePosition.Y
				and position.Y <= absolutePosition.Y + absoluteSize.Y
		end, {})
		else nil

	local callback2 = React.useCallback(
		function(source)
			setDrawerVisible(false)
			setState(DrawerPanelStatus.Closing)
			if props.onDrawerClosedAnalytics then
				props.onDrawerClosedAnalytics({ source = source })
			end
		end,
		if v then { props.onDrawerClosedAnalytics, setDrawerVisible } else { props.onDrawerClosedAnalytics }
	)

	local callback3 = React.useCallback(
		function(p)
			if not ref3.current then
				return
			end
			if state:getValue() == DrawerPanelStatus.Closing then
				return
			end
			if allowOutsideInteraction and not fn5(p) then
				return
			end
			ref.current = p.Position
			ref2.current = DateTime.now().UnixTimestampMillis
			setState(DrawerPanelStatus.Static)
		end,
		if v then { allowOutsideInteraction, fn5 } else {}
	)

	local callback4 = React.useCallback(
		function(p)
			if not ref3.current then
				ref.current = nil
				ref2.current = nil
				return
			end

			if ref.current == nil or ref2.current == nil or state:getValue() ~= DrawerPanelStatus.Movable then
				ref.current = nil
				ref2.current = nil
				return
			end
			local dx = ref.current.X - p.Position.X
			local product = ref4.current * Constants.DRAWER_SWIPE_THRESHOLD_PERCENT
			if dx >= product then
				callback2("swipe")
			elseif dx > 0 then
				local progress = (DateTime.now().UnixTimestampMillis - ref2.current) / 1000
				if progress > 0.01 and dx / progress >= Constants.DRAWER_VELOCITY_THRESHOLD then
					callback2("swipe")
				end
			end

			if state:getValue() ~= DrawerPanelStatus.Closing then
				if FFlagEnableDrawerAnimatingHook then
					fn2(true)
				end
				fn3(ReactOtter.ease(0, Constants.DRAWER_ANIM_SETTINGS))
				setState(DrawerPanelStatus.Scrollable)
			end

			ref.current = nil
			ref2.current = nil
		end,
		if FFlagEnableDrawerAnimatingHook then { callback2, fn2 } else {}
	)

	local callback5 = React.useCallback(function(p)
		if not ref3.current then
			return
		end
		if ref.current == nil or state:getValue() == DrawerPanelStatus.Closing then
			return
		end

		local dx = p.Position.X - ref.current.X
		if state:getValue() == DrawerPanelStatus.Static then
			local dy = p.Position.Y - ref.current.Y
			if math.abs(dx) > math.abs(dy) then
				setState(DrawerPanelStatus.Movable)
			else
				setState(DrawerPanelStatus.Scrollable)
			end
		end

		if state:getValue() == DrawerPanelStatus.Movable and dx < 0 then
			fn3((ReactOtter.instant(dx)))
		end

		if p.Position.X > ref.current.X then
			ref.current = p.Position
		end
	end, {})

	React.useEffect(function()
		local getDrawerVisible = GetDrawerVisibleStore(false).getDrawerVisible
		return Signals.createEffect(function(p)
			local drawerVisible = getDrawerVisible(p)
			ref3.current = drawerVisible

			local v2 = if drawerVisible then 0 else -ref4.current
			if FFlagEnableDrawerAnimatingHook then
				fn2(true)
			end
			fn3(ReactOtter.ease(v2, Constants.DRAWER_ANIM_SETTINGS))

			if not v then
				local SCRIM_TRANSPARENCY = if drawerVisible then Constants.SCRIM_TRANSPARENCY else 1
				fn4(ReactOtter.ease(SCRIM_TRANSPARENCY, Constants.DRAWER_ANIM_SETTINGS))
			end
		end)
	end, if FFlagEnableDrawerAnimatingHook then { fn2 } else {})

	if v then
		React.useEffect(function()
			local getDrawerVisible = GetDrawerVisibleStore(false).getDrawerVisible
			return Signals.createEffect(function(p)
				local SCRIM_TRANSPARENCY
				if getDrawerVisible(p) and not allowOutsideInteraction then
					SCRIM_TRANSPARENCY = Constants.SCRIM_TRANSPARENCY
				else
					SCRIM_TRANSPARENCY = 1
				end

				fn4(ReactOtter.ease(SCRIM_TRANSPARENCY, Constants.DRAWER_ANIM_SETTINGS))
			end)
		end, { allowOutsideInteraction })
	end

	React.useEffect(function()
		if v and not ref3.current and menuPosX:getValue() ~= -current then
			fn3((ReactOtter.instant(-current)))
		end
	end, { current })

	React.useEffect(
		function()
			local touchStartedConnection = UserInputService.TouchStarted:Connect(callback3)
			local touchEndedConnection = UserInputService.TouchEnded:Connect(callback4)
			local touchMovedConnection = UserInputService.TouchMoved:Connect(callback5)
			return function()
				touchStartedConnection:Disconnect()
				touchEndedConnection:Disconnect()
				touchMovedConnection:Disconnect()
			end
		end,
		if v then { callback4, callback5, callback3 } else {}
	)

	local onActivated = React.useCallback(function()
		if state:getValue() == DrawerPanelStatus.Closing then
			return
		end

		if state:getValue() ~= DrawerPanelStatus.Movable then
			callback2("shield")
		end
	end, { state, callback2 })

	local visible = if v
		then React.useMemo(function()
			return React.joinBindings({
				menuPosX = menuPosX,
				scrimTransparency = animatedBinding,
			}):map(function(value)
				return value.menuPosX > -current or value.scrimTransparency < 1
			end)
		end, { current })
		else animatedBinding:map(function(value)
			return value < 1
		end)

	local children = {
		DrawerContent = React.createElement("ScrollingFrame", {
			ref = ref5,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Selectable = false,
			Size = UDim2.new(0, props.menuWidth, 1, -topOffset - bottomOffset),
			Position = UDim2.new(0, leftOffset, 0, topOffset),
			CanvasSize = UDim2.new(0, props.menuWidth, 0, 0),
			Active = result,
			BorderSizePixel = 0,
			ScrollBarThickness = 0,
			ClipsDescendants = true,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ScrollingEnabled = result,
			ZIndex = 2,
		}, props.children),
		DeviceSafeInsetsBackground = if deviceSafeInsets
			then React.createElement(Foundation.View, {
				Position = UDim2.fromOffset(-deviceSafeInsets.left, -deviceSafeInsets.top),
				Size = UDim2.new(1, deviceSafeInsets.left, 1, deviceSafeInsets.top + deviceSafeInsets.bottom),
				backgroundStyle = props.backgroundStyle,
				ZIndex = 0,
			})
			else nil,

		SinkInput = React.createElement("ImageButton", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = if deviceSafeInsets then UDim2.fromOffset(-deviceSafeInsets.left, -deviceSafeInsets.top) else nil,

			Size = if deviceSafeInsets
				then UDim2.new(1, deviceSafeInsets.left, 1, deviceSafeInsets.top + deviceSafeInsets.bottom)
				else UDim2.fromScale(1, 1),
			Selectable = false,
			AutoButtonColor = false,
			ZIndex = zIndex,
		}),
	}

	local customEventHandlers = React.useMemo(function()
		return {
			[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					if state:getValue() ~= DrawerPanelStatus.Closing then
						callback2("focus-navigation-back")
					end
					object:cancel()
				end),
			},
		}
	end, { callback2 })

	return React.createElement(Foundation.View, {
		testId = v and "drawer-root" or nil,
		Size = if allowOutsideInteraction then UDim2.new(0, current, 1, 0) else UDim2.fromScale(1, 1),
		ClipsDescendants = allowOutsideInteraction,
		backgroundStyle = { Transparency = 1 },
		Visible = visible,
	}, {
		Scrim = if allowOutsideInteraction then nil
			elseif deviceSafeInsets then React.createElement(Foundation.View, {
				Position = UDim2.fromOffset(-deviceSafeInsets.left, -deviceSafeInsets.top),
				Size = UDim2.new(
					1,
					deviceSafeInsets.left + deviceSafeInsets.right,
					1,
					deviceSafeInsets.top + deviceSafeInsets.bottom
				),
				backgroundStyle = { Transparency = 1 },
				ZIndex = 1,
			}, {
				Scrim = React.createElement(Scrim, {
					onActivated = onActivated,
					transparencyBinding = animatedBinding,
					zIndex = 1,
					isModal = props.scrimIsModal,
				}),
			})
			else React.createElement(Scrim, {
				onActivated = onActivated,
				transparencyBinding = animatedBinding,
				zIndex = 1,
				isModal = props.scrimIsModal,
			}),
		DrawerAnimatedFrame = React.createElement(FocusNavigableSurfaceWrapper, {
			surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.Drawer,
			frameProps = {
				Position = menuPosX:map(function(xOffset)
					return UDim2.fromOffset(xOffset, 0)
				end),
				ZIndex = 2,
				Size = UDim2.new(0, current, 1, 0),
				BorderSizePixel = 0,
				BackgroundColor3 = backgroundColor,
				BackgroundTransparency = backgroundTransparency,
				Selectable = false,
				SelectionBehaviorRight = if allowOutsideInteraction then Enum.SelectionBehavior.Escape else nil,
			},
			isIsolated = true,
			customEventHandlers = customEventHandlers,
		}, children),
	})
end

return React.memo(fn)