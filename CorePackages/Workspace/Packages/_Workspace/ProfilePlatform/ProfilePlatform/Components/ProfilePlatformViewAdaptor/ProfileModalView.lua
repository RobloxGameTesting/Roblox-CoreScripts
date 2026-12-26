local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local useStatusBarHeight = require(parent.RobloxAppHooks).useStatusBarHeight
local FFlagProfileModalViewStatusBarOffset = require(ProfilePlatform.Flags.FFlagProfileModalViewStatusBarOffset)
local FFlagProfileModalViewBottomSafeArea = require(ProfilePlatform.Flags.FFlagProfileModalViewBottomSafeArea)

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceWrapper = FocusNavigationUtils.FocusNavigableSurfaceWrapper
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local Enums = require(ProfilePlatform.Common.Enums)
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local InputHandlers = require(parent.InputHandlers)
local Display = require(parent.Display)
local useSignalState = require(parent.SignalsReact).useSignalState
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local FFlagFixCommunityProfileWideCoverLayout = require(ProfilePlatform.Flags.FFlagFixCommunityProfileWideCoverLayout)

local Foundation = require(parent.Foundation)
local View = Foundation.View

return function(props)
	local style = useStyle()

	local signalState = useSignalState(Display.GetDisplayStore().getDeviceSafePadding)

	local frameProps = {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = if props.fillPane then UDim2.fromScale(1, 1) else UDim2.new(0, props.viewWidth, 1, 0),
		BackgroundTransparency = style.Theme.BackgroundDefault.Transparency,
		BackgroundColor3 = style.Theme.BackgroundDefault.Color,
		BorderSizePixel = 0,
	}

	local statusBarHeight = if FFlagProfileModalViewStatusBarOffset then useStatusBarHeight() else nil
	local statusBarHeight2 = if FFlagProfileModalViewStatusBarOffset then statusBarHeight else 0

	local yOffset
	if FFlagProfileModalViewStatusBarOffset then
		yOffset = -(statusBarHeight + (if FFlagProfileModalViewBottomSafeArea then signalState.bottom else 0))
	else
		yOffset = 0
	end

	local profileWrapperContext = if FFlagFixCommunityProfileWideCoverLayout then useProfileWrapperContext() else nil

	local profileJsonComponent
	if FFlagFixCommunityProfileWideCoverLayout then
		profileJsonComponent = useProfileJsonComponent(Enums.Components.CoverPhoto)
	end

	local offset
	if
		FFlagFixCommunityProfileWideCoverLayout
		and profileWrapperContext ~= nil
		and profileWrapperContext.profileType == Enums.ProfileTypes.Community
		and profileJsonComponent ~= nil
		and profileJsonComponent.coverPhotoId == nil
	then
		offset = 56
	else
		offset = 0
	end

	local callback = React.useCallback(function(p)
		return React.createElement("TextButton", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0, 0),
			Text = "",
			Selectable = false,
		}, { p })
	end)

	local handler = React.useMemo(function()
		return InputHandlers.onRelease(function(object)
			object:cancel()
			props.navigateBack()
		end)
	end, { props.navigateBack })

	return React.createElement("ImageButton", {
		Position = UDim2.fromOffset(0, -signalState.top),
		Size = UDim2.new(1, signalState.right, 1, signalState.top + signalState.bottom),
		BackgroundTransparency = style.Theme.Overlay.Transparency,
		BackgroundColor3 = style.Theme.Overlay.Color,
		Active = true,
		AutoButtonColor = false,
		[React.Event.Activated] = props.navigateBack,
	}, {
		ProfileWindow = React.createElement(FocusNavigableSurfaceWrapper, {
			surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
			isIsolated = true,
			frameProps = frameProps,
			customEventHandlers = {
				[FocusNavigationEventNameEnum.NavigateBack] = { handler = handler },
			},
		}, {
			callback({
				ProfileTopBarContainer = React.createElement(View, {
					tag = {
						["anchor-top-left"] = FFlagProfileModalViewStatusBarOffset,
						["position-top-left"] = not FFlagProfileModalViewStatusBarOffset,
					},
					Position = if FFlagProfileModalViewStatusBarOffset then UDim2.new(0, 0, 0, statusBarHeight) else nil,

					Size = UDim2.new(1, 0, 0, 56),
					ZIndex = 100,
				}, { ProfileTopBar = props.renderTopBar() }),
				PeekViewContainer = React.createElement("ScrollingFrame", {
					ScrollingDirection = Enum.ScrollingDirection.Y,
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 1, 1, yOffset),
					Position = UDim2.new(0, 0, 0, statusBarHeight2),
					ScrollBarThickness = 0,
					CanvasSize = UDim2.new(1, 0, 0, 0),
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					Selectable = false,
				}, {
					TopInset = if FFlagFixCommunityProfileWideCoverLayout and offset > 0
						then React.createElement("UIPadding", { PaddingTop = UDim.new(0, offset) })
						else nil,

					Content = props.renderContent(),
				}),
			}),
		}),
	})
end