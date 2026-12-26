local CoreGui = game:GetService("CoreGui")

local streamNotifications = script:FindFirstAncestor("StreamNotifications")
local parent = streamNotifications.Parent
local CurrentCamera = workspace.CurrentCamera
local constants = require(streamNotifications.constants)

local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceWrapper = FocusNavigationUtils.FocusNavigableSurfaceWrapper
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local InputHandlers = require(parent.InputHandlers)

local components = streamNotifications.components
local StreamNotificationsHeader = require(components.StreamNotificationsHeader)
local StreamNotificationsContent = require(components.StreamNotificationsContent)

local EventStream = require(streamNotifications.analytics.analyticsService).EventStream
local NotificationHelper = require(parent.NotificationsCommon).NotificationHelper
local analyticsConstants = require(streamNotifications.analytics.analyticsConstants)

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppSupportDeviceSafeInsets = SharedFlags.FFlagLuaAppSupportDeviceSafeInsets
local FFlagKeepSideSheetOpenBesideMenu = SharedFlags.FFlagKeepSideSheetOpenBesideMenu

local StreamNotificationDropdownExperimentation = require(streamNotifications.StreamNotificationDropdownExperimentation)

local function calculateDropdownHeight(y: number): number -- 3 equivalent calls inferred from this helper
	return math.min(
		constants.Dropdown.MaxHeight,
		math.max(y - constants.Dropdown.VerticalMargin, constants.Dropdown.MinHeight)
	)
end

local function StreamNotifications(p)
	local style = useStyle()
	local dropdownEnabled = StreamNotificationDropdownExperimentation.getDropdownEnabled()

	local dropdownHeight, setDropdownHeight = React.useState(if dropdownEnabled then calculateDropdownHeight(CurrentCamera.ViewportSize.Y) else 0) -- inferred equivalent call

	local isSmallScreen, setIsSmallScreen = React.useState(CurrentCamera.ViewportSize.X < constants.Modal.WidthLimit)

	React.useEffect(function()
		if dropdownEnabled then
			setDropdownHeight(calculateDropdownHeight(CurrentCamera.ViewportSize.Y)) -- inferred equivalent call
		end
		local viewportSizeChangedConnection = CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			if dropdownEnabled then
				setDropdownHeight(calculateDropdownHeight(CurrentCamera.ViewportSize.Y)) -- inferred equivalent call
			end
			if CurrentCamera.ViewportSize.X < constants.Modal.WidthLimit then
				setIsSmallScreen(true)
			else
				setIsSmallScreen(false)
			end
		end)
		return function()
			viewportSizeChangedConnection:Disconnect()
		end
	end, { dropdownEnabled })

	local state, setState = React.useState(true)
	local showOverlay = React.useCallback(function(p)
		setState(p)
	end)

	local enabled, setEnabled = React.useState(true)

	local ref = React.useRef(nil)
	local handler = React.useMemo(function()
		return InputHandlers.onRelease(function(object)
			p.displayStream(false)
			NotificationHelper.fireEvent(
				EventStream,
				analyticsConstants.Context.click,
				analyticsConstants.EventNames.closeContent,
				{ closeMethod = analyticsConstants.CloseMethod.focusNavigationBack }
			)
			object:cancel()
		end)
	end, { p.displayStream })

	if dropdownEnabled then
		return React.createElement("Frame", {
			Size = UDim2.new(0, constants.Dropdown.Width, 0, dropdownHeight),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
		}, {
			UIPadding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, constants.Dropdown.PaddingTop),
				PaddingBottom = UDim.new(0, constants.Dropdown.PaddingBottom),
				PaddingLeft = UDim.new(0, constants.Dropdown.HorizontalPadding),
				PaddingRight = UDim.new(
					0,
					constants.Dropdown.HorizontalPadding - constants.Dropdown.ScrollBarThickness
				),
			}),
			UIListLayout = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Vertical,
				Padding = UDim.new(0, constants.Dropdown.HeaderBodyGap),
			}),
			Header = React.createElement(StreamNotificationsHeader, {
				isSmallScreen = false,
				displayStream = p.displayStream,
			}),
			StreamNotificationsContent = React.createElement(StreamNotificationsContent, {
				showOverlay = function() end,
				isSmallScreen = false,
				displayStream = p.displayStream,
				setDisplayScreenGuiEnabled = function() end,
				dropdownHeight = dropdownHeight,
			}),
		})
	end

	local children = {
		TextButtonOverlayBackground = React.createElement("TextButton", {
			ref = ref,
			Selectable = false,
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = if state then style.Theme.Overlay.Transparency else 1,
			BackgroundColor3 = style.Theme.Overlay.Color,
			AutoButtonColor = false,
			BorderSizePixel = 0,
			Text = "",
			[React.Event.Activated] = function()
				p.displayStream(false)
				NotificationHelper.fireEvent(
					EventStream,
					analyticsConstants.Context.click,
					analyticsConstants.EventNames.closeContent,
					{ closeMethod = analyticsConstants.CloseMethod.backgroundOverlay }
				)
			end,
		}, {
			StreamNotificationsFrame = React.createElement("TextButton", {
				Size = if isSmallScreen
					then UDim2.new(1, 0, 1, 0)
					else UDim2.new(0, constants.Modal.Width, 0, constants.Modal.Height),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = style.Theme.BackgroundDefault.Color,
				BackgroundTransparency = style.Theme.BackgroundDefault.Transparency,
				AutoButtonColor = false,
				BorderSizePixel = 0,
				Text = "",
				Selectable = false,
			}, {
				UICorner = React.createElement("UICorner", {
					CornerRadius =
						if not isSmallScreen then UDim.new(0, constants.Modal.CornerRadius) else UDim.new(0, 0),
				}),
				Header = React.createElement(StreamNotificationsHeader, {
					isSmallScreen = isSmallScreen,
					displayStream = p.displayStream,
				}),
				StreamNotificationsContent = React.createElement(StreamNotificationsContent, {
					showOverlay = showOverlay,
					isSmallScreen = isSmallScreen,
					displayStream = p.displayStream,
					setDisplayScreenGuiEnabled = setEnabled,
				}),
			}),
		}),
	}

	local surface = React.createElement(FocusNavigableSurfaceWrapper, {
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isIsolated = true,
		frameProps = { ref = ref },
		customEventHandlers = {
			[FocusNavigationEventNameEnum.NavigateBack] = { handler = handler },
		},
	}, children)

	local displayOrder
	if FFlagKeepSideSheetOpenBesideMenu and p.displayOrder ~= nil then
		displayOrder = p.displayOrder
	else
		displayOrder = 10
	end

	local none = if FFlagLuaAppSupportDeviceSafeInsets then Enum.ScreenInsets.None else nil

	if FFlagKeepSideSheetOpenBesideMenu then
		return ReactRoblox.createPortal({
			ScreenGui = React.createElement("ScreenGui", {
				Enabled = enabled,
				ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
				DisplayOrder = displayOrder,
				ScreenInsets = none,
				IgnoreGuiInset = true,
			}, { Surface = surface }),
		}, CoreGui)
	end

	return ReactRoblox.createPortal({
		ScreenGui = React.createElement("ScreenGui", {
			Enabled = enabled,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			DisplayOrder = displayOrder,
			ScreenInsets = none,
			IgnoreGuiInset = true,
		}, { surface }),
	}, CoreGui)
end

return StreamNotifications