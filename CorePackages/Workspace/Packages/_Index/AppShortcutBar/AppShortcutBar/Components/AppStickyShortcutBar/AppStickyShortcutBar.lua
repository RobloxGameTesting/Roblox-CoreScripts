local AppShortcutBar = script:FindFirstAncestor("AppShortcutBar")
local parent = AppShortcutBar.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Responsive = require(parent.Responsive)
local Display = require(parent.Display)

local useTokens = Foundation.Hooks.useTokens
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useFocusedTextBox = FocusNavigationUtils.useFocusedTextBox
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useSignalState = require(parent.SignalsReact).useSignalState
local LoginStatus = require(parent.RobloxAppEnums).LoginStatus
local defineFastFlag = game:DefineFastFlag("DisallowStickyShortcutBarOnNotLoggedIn", false)

local SharedFlags = require(parent.SharedFlags)
local FFlagUseSignalsForAuthenticationStatus = SharedFlags.FFlagUseSignalsForAuthenticationStatus
local FFlagEnableStickyShortcutBarOnAllPlatforms = SharedFlags.FFlagEnableStickyShortcutBarOnAllPlatforms
local FFlagUnifyShortcutBarUnifiedIXPExposure = SharedFlags.FFlagUnifyShortcutBarUnifiedIXPExposure

local FFlagEnableStickyShortcutBarOnAllPlatformsIxpEnabled = require(AppShortcutBar.Flags).FFlagEnableStickyShortcutBarOnAllPlatformsIxpEnabled

local getAuthenticationStatusStore = if FFlagUseSignalsForAuthenticationStatus
	then require(parent.AuthenticationStatus).GetAuthenticationStatusStore
	else nil

local function selectUserLoggedIn(p)
	return p.AuthenticationStatus and p.AuthenticationStatus.status == LoginStatus.LOGGED_IN
end

local useAppShortcutBarHeight = require(AppShortcutBar.Hooks).useAppShortcutBarHeight
local useIsStickyShortcutBarEnabled = require(AppShortcutBar.Hooks).useIsStickyShortcutBarEnabled
local GetShortcutBarStatusStore = require(AppShortcutBar.Stores.GetShortcutBarStatusStore)
local AppShortcut = require(AppShortcutBar.Components.AppShortcut).AppShortcut
local useStickyShortcutBarExposureLogging = require(AppShortcutBar.Hooks.useStickyShortcutBarExposureLogging)

function AppStickyShortcutBar(props)
	local shortcutBarStatusStore = GetShortcutBarStatusStore(false)
	local tokens = useTokens()
	local appShortcutBarHeight = useAppShortcutBarHeight()
	local isDirectional = Responsive.usePreferredInput() == Responsive.Input.Directional
	local focusedTextBox = useFocusedTextBox()

	local isStickyShortcutBarEnabled
	if FFlagEnableStickyShortcutBarOnAllPlatforms then
		isStickyShortcutBarEnabled = useIsStickyShortcutBarEnabled(props.currentPage)
	end

	local signalState
	if FFlagEnableStickyShortcutBarOnAllPlatforms then
		signalState = useSignalState(Display.GetDisplayStore().getDeviceSafePadding)
	end

	if FFlagEnableStickyShortcutBarOnAllPlatforms then
		signalState = {
			left = math.ceil(signalState.left),
			top = math.ceil(signalState.top),
			right = math.ceil(signalState.right),
			bottom = math.ceil(signalState.bottom),
		}
	end

	local v
	if defineFastFlag then
		if FFlagUseSignalsForAuthenticationStatus then
			v = useSignalState(getAuthenticationStatusStore(false).getStatus) == LoginStatus.LOGGED_IN
		else
			v = useSelector(selectUserLoggedIn)
		end
	end

	local v2 = not props.items
		or #props.items == 0
		or #props.items == 1 and props.items[1].eventName == FocusNavigationEventNameEnum.NavigateBack
		or focusedTextBox
		or defineFastFlag and not v
	if FFlagEnableStickyShortcutBarOnAllPlatforms then
		v2 = not isStickyShortcutBarEnabled
	end

	React.useEffect(function()
		shortcutBarStatusStore.setShortcutBarVisible(not v2)
	end, { v2 })

	if FFlagEnableStickyShortcutBarOnAllPlatformsIxpEnabled and not FFlagUnifyShortcutBarUnifiedIXPExposure then
		useStickyShortcutBarExposureLogging(not v2)
	end

	if FFlagEnableStickyShortcutBarOnAllPlatforms then
		local clamped = math.max(appShortcutBarHeight - signalState.bottom, 0)

		React.useEffect(function()
			shortcutBarStatusStore.setShortcutBarReservedHeight(if v2 then 0 else clamped)
		end, { v2, clamped, shortcutBarStatusStore.setShortcutBarReservedHeight })

		React.useEffect(function()
			return function()
				shortcutBarStatusStore.setShortcutBarReservedHeight(0)
			end
		end, { shortcutBarStatusStore.setShortcutBarReservedHeight })
	end

	if v2 then
		return nil
	end

	local backShortcut
	local children = {
		UIListLayout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, tokens.Gap.Large),
		}),
	}

	local items = if FFlagEnableStickyShortcutBarOnAllPlatforms then props.items or {} else props.items

	local len = if isDirectional then math.min(#items, 4) else #items
	local count = 0
	for _, item in items do
		if count < len and item.eventName ~= FocusNavigationEventNameEnum.NavigateBack then
			count += 1

			local layoutOrder = if isDirectional then len - count + 1 else count

			children["Item_" .. tostring(layoutOrder)] = React.createElement(AppShortcut, {
				layoutOrder = layoutOrder,
				item = item,
			})
		end
		if item.eventName == FocusNavigationEventNameEnum.NavigateBack then
			backShortcut = React.createElement(AppShortcut, { item = item })
		end
	end

	local v3 = FFlagEnableStickyShortcutBarOnAllPlatforms and not props.isLeftNavVisible

	local udim
	if FFlagEnableStickyShortcutBarOnAllPlatforms then
		udim = UDim2.new(
			1,
			signalState.right + (if v3 then signalState.left else 0),
			0,
			appShortcutBarHeight
		)
	else
		udim = UDim2.new(1, 0, 0, appShortcutBarHeight)
	end

	local udim_2
	if FFlagEnableStickyShortcutBarOnAllPlatforms then
		udim_2 = UDim2.new(0, if v3 then -signalState.left else 0, 1, signalState.bottom)
	else
		udim_2 = UDim2.fromScale(0, 1)
	end

	return React.createElement("ImageButton", {
		BackgroundColor3 = tokens.Color.Surface.Surface_0.Color3,
		BackgroundTransparency = tokens.Color.Surface.Surface_0.Transparency,
		BorderSizePixel = 0,
		Size = udim,
		AnchorPoint = Vector2.new(0, 1),
		Position = udim_2,
		Selectable = false,
		AutoButtonColor = false,
	}, {
		Divider = React.createElement("Frame", {
			BackgroundColor3 = tokens.Color.Stroke.Default.Color3,
			BackgroundTransparency = tokens.Color.Stroke.Default.Transparency,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 1),
		}),
		ShortcutsFrame = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0),
		}, {
			UISizeConstraint = React.createElement("UISizeConstraint", {
				MaxSize = Vector2.new(tokens.Size.Size_3000 * 16, appShortcutBarHeight),
			}),
			Padding = React.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, tokens.Size.Size_800),
				PaddingTop = UDim.new(0, tokens.Padding.XSmall),
				PaddingRight = UDim.new(0, tokens.Size.Size_800),
				PaddingBottom = UDim.new(0, tokens.Padding.XSmall),
			}),
			BackShortcutFrame = React.createElement("Frame", {
				Size = UDim2.fromScale(0, 1),
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.XY,
			}, { BackShortcut = backShortcut }),
			RightShortcutsFrame = React.createElement("Frame", {
				Size = UDim2.fromScale(0, 1),
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.fromScale(1, 0.5),
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.X,
			}, children),
		}),
	})
end

return AppStickyShortcutBar