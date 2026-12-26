local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local PeekView = require(parent.PeekView)
local peekView = PeekView.PeekView
local PeekViewState = PeekView.PeekViewState
local RoactUtils = require(parent.RoactUtils)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local BackgroundStyleContext = Foundation.BackgroundStyleContext
local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local Enums = require(ProfilePlatform.Common.Enums)
local FFlagProfilePlatformNewProfileHeader = require(parent.SharedFlags).FFlagProfilePlatformNewProfileHeader
local FFlagProfilePlatformPeekDraggerContrast = require(parent.SharedFlags).FFlagProfilePlatformPeekDraggerContrast
local FFlagProfilePlatformSeededPymk = require(parent.SharedFlags).FFlagProfilePlatformSeededPymk
local FFlagSduiMarkdownTextComponentEnabled = require(parent.SharedFlags).FFlagSduiMarkdownTextComponentEnabled

local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local v = if FFlagProfilePlatformNewProfileHeader then 0 else 25

local function SheetBackground(props)
	local theme = useStyle().Theme
	local value = React.useMemo(function()
		return { Color3 = theme.BackgroundContrast.Color, Transparency = 0 }
	end, { theme })
	return React.createElement(BackgroundStyleContext.Provider, { value = value }, props.children)
end

local function ProfilePeekView(props)
	local statusBarHeight = props.statusBarHeight or useSelector(function(p)
		return p.TopBar.statusBarHeight
	end)
	local style = if FFlagProfilePlatformNewProfileHeader then useStyle() else nil

	local viewStateChanged = React.useCallback(function(p, p2, p3)
		if p == PeekViewState.Closed and props.onClosed then
			props.onClosed()
		end

		if props.onViewStateChanged then
			props.onViewStateChanged(p, p2, p3)
		end
	end, { props.onClosed, props.onViewStateChanged })

	local state, setState = React.useBinding(0)
	local function briefToFullTransitionPercent(value)
		setState(value)
		if props.transitionPercentCallback then
			props.transitionPercentCallback(value)
		end
	end

	local udim
	if FFlagProfilePlatformNewProfileHeader then
		udim = UDim2.new(1, 0, 1, -statusBarHeight)
	else
		udim = UDim2.new(1, 0, 1, -statusBarHeight + v)
	end

	local udim_2
	if FFlagProfilePlatformNewProfileHeader then
		udim_2 = UDim2.new(0, 0, 0, statusBarHeight)
	else
		udim_2 = UDim2.new(0, 0, 0, statusBarHeight - v)
	end

	local isUser = FFlagProfilePlatformNewProfileHeader
		and FFlagProfilePlatformPeekDraggerContrast
		and props.profileType == Enums.ProfileTypes.User
	local contrast = if isUser then style.Tokens.Color.System.Contrast else nil

	return React.createElement(View, {
		tag = "position-top-left",
		Size = UDim2.new(props.viewWidth or UDim.new(1, 0), UDim.new(1, 0)),
	}, {
		StatusBarSpace = if FFlagProfilePlatformNewProfileHeader
			then nil
			else React.createElement(View, {
				tag = "position-top-left bg-surface-0",
				Size = UDim2.new(1, 0, 0, statusBarHeight),
				BorderSizePixel = 0,
				ZIndex = 999,
			}),
		ProfileContent = React.createElement(View, {
			Size = udim,
			Position = udim_2,
		}, {
			PeekView = React.createElement(peekView, {
				hasScrim = true,
				fullViewContentHeight = props.fullViewContentHeight,
				briefViewContentHeight =
					if props.briefViewContentHeight then props.briefViewContentHeight else UDim.new(0.5, 0),
				bottomDockedContainerHeight = props.bottomDockedContainerHeight,
				bottomDockedContainerContent = { PeekViewBottomBar = props.bottomBarSlot },
				mountAsFullView = props.mountAsFullView,
				mountAnimation = props.mountAnimation,
				viewStateChanged = viewStateChanged,
				peekViewState = if FFlagProfilePlatformSeededPymk then props.peekViewState else nil,
				briefToFullTransitionPercent = briefToFullTransitionPercent,
				hasSolidDragger = if FFlagProfilePlatformNewProfileHeader and props.profileType == Enums.ProfileTypes.User
					then false
					else nil,

				draggerImageStyle = contrast,
			}, {
				UIListLayout = React.createElement("UIListLayout", {
					Padding = UDim.new(0, 0),
					SortOrder = Enum.SortOrder.LayoutOrder,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					VerticalAlignment = Enum.VerticalAlignment.Top,
				}),
				Content = if FFlagSduiMarkdownTextComponentEnabled
					then React.createElement(SheetBackground, nil, { Content = props.contentSlot })
					else props.contentSlot,
			}),
		}),
		PeekViewTopBar = if FFlagProfilePlatformNewProfileHeader
			then React.createElement("CanvasGroup", {
				Position = UDim2.new(0, 0, 0, 0),
				Size = UDim2.new(1, 0, 0, statusBarHeight + 56),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				GroupTransparency = state:map(function(value)
					return 1 - value
				end),
				ZIndex = 1000,
			}, {
				StatusBarBackground = React.createElement("Frame", {
					Position = UDim2.new(0, 0, 0, 0),
					Size = UDim2.new(1, 0, 0, statusBarHeight),
					BackgroundColor3 = style.Theme.BackgroundDefault.Color,
					BackgroundTransparency = 0,
					BorderSizePixel = 0,
				}),
				TopBarSlotContainer = React.createElement("Frame", {
					Position = UDim2.new(0, 0, 0, statusBarHeight),
					Size = UDim2.new(1, 0, 0, 56),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
				}, { TopBar = props.topBarSlot }),
			})
			else nil,

		TransparentTopBarOverlay = if FFlagProfilePlatformNewProfileHeader
			then nil
			else React.createElement("CanvasGroup", {
				Size = UDim2.new(1, 0, 0, 56),
				Position = UDim2.new(0, 0, 0, statusBarHeight),
				BackgroundTransparency = 1,
				ZIndex = 1000,
				GroupTransparency = state:map(function(value)
					return 1 - value
				end),
			}, { TopBar = props.topBarSlot }),
	})
end

return ProfilePeekView