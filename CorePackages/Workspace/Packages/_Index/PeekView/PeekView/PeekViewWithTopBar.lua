local PeekView = script:FindFirstAncestor("PeekView")
local parent = PeekView.Parent
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local useRouteName = require(parent.Navigation).useRouteName
local AppEventIngestService = require(parent.RoactServiceTags).AppEventIngestService
local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local PeekView2 = require(script.Parent.PeekView)
local PeekViewState = require(script.Parent.PeekViewState)
local peekViewDismissedEvent = require(script.Parent.analytics.peekViewDismissedEvent)

local FFlagProfilePlatformNewProfileHeader = require(parent.SharedFlags).FFlagProfilePlatformNewProfileHeader

local FFlagFixOverlayTopInsetForDeviceSafeInsets = require(parent.SharedFlags).FFlagFixOverlayTopInsetForDeviceSafeInsets
local shouldUseDeviceSafeInsets = require(parent.Display).shouldUseDeviceSafeInsets
local useDeviceInsets = require(parent.Responsive).useDeviceInsets

local function PeekViewWithTopBar(props)
	local roactService = useRoactService(AppEventIngestService)
	local page = useRouteName()

	local style = useStyle()
	local onClosed = props.onClosed
	local onViewStateChanged = props.onViewStateChanged
	local viewStateChanged = React.useCallback(function(p, p2, p3)
		if p == PeekViewState.Closed then
			if onClosed then
				onClosed()
			end

			if p3.dismissMethod and roactService then
				local viewChangedEventMeta = props.viewChangedEventMeta or {}

				peekViewDismissedEvent.logEvent(
					roactService,
					"PeekView",
					Cryo.Dictionary.join(viewChangedEventMeta, p3, { page = page })
				)
			end
		end

		if onViewStateChanged then
			onViewStateChanged(p, p2)
		end
	end, { onClosed, onViewStateChanged, props.viewChangedEventMeta, roactService, page })

	local top
	if FFlagFixOverlayTopInsetForDeviceSafeInsets and shouldUseDeviceSafeInsets then
		top = useDeviceInsets().top
	else
		top = 0
	end

	local state, setState = React.useBinding(0)
	local function briefToFullTransitionPercent(value)
		setState(value)
		if props.transitionPercentCallback then
			props.transitionPercentCallback(value)
		end
	end

	return React.createElement("Frame", {
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(props.viewWidth or UDim.new(1, 0), UDim.new(1, 0)),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, {
		PeekViewTopBar = React.createElement("CanvasGroup", {
			Position = UDim2.new(0, 0, 0, -top),
			Size = UDim2.new(1, 0, 0, props.topBarHeight + top),
			BackgroundColor3 = style.Theme.BackgroundDefault.Color,
			Active = false,
			BackgroundTransparency = 0,
			BorderColor3 = style.Tokens.Color.Common.Shimmer.Color3,
			BorderSizePixel = 0,
			GroupTransparency = state:map(function(value)
				return 1 - value
			end),
			ZIndex = 2,
		}, {
			PeekViewTopBarInner = if top > 0
				then React.createElement("Frame", {
					Position = UDim2.new(0, 0, 0, top),
					Size = UDim2.new(1, 0, 0, props.topBarHeight),
					BackgroundTransparency = 1,
				}, { TopBarSlot = props.topBarSlot })
				else props.topBarSlot,
		}),
		PeekViewContainer = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0, 0, 0, 0),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
		}, {
			PeekView = React.createElement(PeekView2, {
				hasScrim = true,
				fullViewContentHeight = props.fullViewContentHeight,
				briefViewContentHeight = props.briefViewContentHeight,
				bottomDockedContainerHeight = props.bottomDockedContainerHeight,
				bottomDockedContainerContent = { PeekViewBottomBar = props.bottomBarSlot },
				mountAsFullView = props.mountAsFullView,
				mountAnimation = props.mountAnimation,
				viewStateChanged = viewStateChanged,
				briefToFullTransitionPercent = briefToFullTransitionPercent,
				hasSolidDragger = if FFlagProfilePlatformNewProfileHeader then props.hasSolidDragger else nil,
				scrollingFrameRef = props.scrollingFrameRef,
			}, {
				UIListLayout = React.createElement("UIListLayout", {
					Padding = UDim.new(0, 0),
					SortOrder = Enum.SortOrder.LayoutOrder,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					VerticalAlignment = Enum.VerticalAlignment.Top,
				}),
				Content = props.contentSlot,
			}),
		}),
	})
end

return PeekViewWithTopBar