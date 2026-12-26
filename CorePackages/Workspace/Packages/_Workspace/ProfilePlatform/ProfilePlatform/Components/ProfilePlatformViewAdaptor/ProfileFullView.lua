local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local UserInputService = game:GetService("UserInputService")

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)

local AppBlox = require(parent.AppBlox)
local FullscreenPageWithSafeArea = AppBlox.FullscreenPageWithSafeArea

local Enums = require(ProfilePlatform.Common.Enums)
local useProfileFormFactor = require(ProfilePlatform.Hooks.useProfileFormFactor)
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local useIsMeTab = require(ProfilePlatform.Hooks.useIsMeTab)
local Constants = require(ProfilePlatform.Common.Constants)
local AppNavBar = require(parent.AppNavBar)
local VisibilityControl = AppNavBar.VisibilityControl
local FFlagAXEnableProfileTab = require(parent.SharedFlags).FFlagAXEnableProfileTab
local FFlagProfilePlatformMeTabScrollAway = require(ProfilePlatform.Flags.FFlagProfilePlatformMeTabScrollAway)

local View = Foundation.View
local IconButton = Foundation.IconButton
local IconSize = Foundation.Enums.IconSize
local useStyle = UIBlox.Core.Style.useStyle

local function ProfileFullView(props)
	local style = useStyle()
	local theme = style.Theme

	local profileFormFactor = useProfileFormFactor()
	local isWide = profileFormFactor.formFactor == Enums.ProfileFormFactor.Wide

	local profileWrapperContext = if FFlagAXEnableProfileTab then useProfileWrapperContext() else nil
	local forceFullView = if FFlagAXEnableProfileTab then profileWrapperContext.forceFullView == true else nil
	local isMeTab = if FFlagAXEnableProfileTab then useIsMeTab() else nil
	local offset = if isWide then 36 else 16
	local offset2 = if isWide then 24 else 16
	local x = if isWide and (not FFlagAXEnableProfileTab or not isMeTab) then 1018 else math.huge
	local profileJsonComponent = useProfileJsonComponent(Enums.Components.CoverPhoto) or {}

	local yOffset
	if forceFullView then
		yOffset = 0
	elseif profileJsonComponent.coverPhotoId ~= nil then
		yOffset = -Constants.PAGE_PADDING
	else
		yOffset = 56
	end

	local state, setState = React.useState(0)
	local flag = state > 50
	local forceFullView2 = if FFlagProfilePlatformMeTabScrollAway then forceFullView else nil
	local ref = if FFlagProfilePlatformMeTabScrollAway then React.useRef(false) else nil
	local ref2 = if FFlagProfilePlatformMeTabScrollAway then React.useRef(0) else nil

	local callback = React.useCallback(function(scrollingFrame)
		local canvasPosition = scrollingFrame.CanvasPosition
		local y = math.abs(canvasPosition.Y)
		setState(y)

		if forceFullView2 then
			if ref.current then
				local y2 = canvasPosition.Y - ref2.current
				if y2 ~= 0 then
					VisibilityControl.onTouchMoved(-y2)
				end
			end
			ref2.current = canvasPosition.Y
		end
	end, { if FFlagProfilePlatformMeTabScrollAway then forceFullView2 else nil })

	if FFlagProfilePlatformMeTabScrollAway then
		React.useEffect(function()
			if not forceFullView2 then
				return function() end
			end
			local touchStartedConnection = UserInputService.TouchStarted:Connect(function()
				ref.current = true
			end)
			local touchEndedConnection = UserInputService.TouchEnded:Connect(function()
				ref.current = false
				VisibilityControl.onTouchEnded()
			end)
			return function()
				touchStartedConnection:Disconnect()
				touchEndedConnection:Disconnect()
				VisibilityControl.show()
			end
		end, { forceFullView2 })
	end

	local element = React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 56),
		Position = UDim2.fromOffset(0, 0),
		BackgroundColor3 = theme.BackgroundDefault.Color,
		BackgroundTransparency = if flag then 0.1 else 1,
		BorderSizePixel = 0,
		ZIndex = 1000,
	}, {
		DropShadow = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 2),
			Position = UDim2.new(0, 0, 1, 0),
			BackgroundColor3 = theme.DropShadow.Color,
			BackgroundTransparency = if flag then theme.DropShadow.Transparency else 1,
			BorderSizePixel = 0,
		}),

		HeaderContent = React.createElement(View, {
			Size = UDim2.fromScale(1, 1),
			tag = "padding-medium",
		}, {
			CloseButton = React.createElement(IconButton, {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 0, 0.5, 0),
				iconSize = IconSize.Medium,
				icon = "icons/navigation/close",
				onActivated = props.navigateBack,
				backgroundTransparency = 1,
			}),
		}),
	})

	local contentFrame = React.createElement("Frame", {
		Size = UDim2.fromScale(1, if isWide then 0 else 1),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 0, yOffset),
	}, {
		UIListLayout = if isWide
			then React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 0),
			})
			else nil,

		ConstrainedContent = React.createElement("Frame", {
			Size = UDim2.fromScale(1, if isWide then 0 else 1),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = if isWide then 1 else nil,
		}, {
			UISizeConstraint =
				if isWide then React.createElement("UISizeConstraint", {
					MaxSize = Vector2.new(x, math.huge),
				}) else nil,

			UIPadding = React.createElement("UIPadding", {
				PaddingLeft = if FFlagAXEnableProfileTab and isMeTab then nil
					elseif isWide then UDim.new(0, offset)
					else nil,

				PaddingRight = if FFlagAXEnableProfileTab and isMeTab then nil
					elseif isWide then UDim.new(0, offset)
					else nil,

				PaddingTop = if FFlagAXEnableProfileTab and isMeTab then UDim.new(0, 24)
					elseif isWide then UDim.new(0, offset2)
					else nil,

				PaddingBottom = UDim.new(0, offset2),
			}),

			Content = props.renderContent(),
		}),
	})

	return React.createElement(FullscreenPageWithSafeArea, {
		includeStatusBar = not FFlagAXEnableProfileTab or not forceFullView,
		useFullScalePage = FFlagAXEnableProfileTab and forceFullView or nil,
		BackgroundColor3 = theme.BackgroundDefault.Color,
		BackgroundTransparency = theme.BackgroundDefault.Transparency,
	}, {
		ContentContainer = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, {
			ScrollingFrame = React.createElement("ScrollingFrame", {
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromOffset(0, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ScrollBarThickness = 0,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				CanvasSize = UDim2.new(1, 0, 0, 0),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				Selectable = false,
				ElasticBehavior = Enum.ElasticBehavior.Never,
				[React.Change.CanvasPosition] = callback,
			}, { ContentFrame = contentFrame }),
		}),

		StickyHeader = if FFlagAXEnableProfileTab and forceFullView then nil else element,
	})
end

return ProfileFullView