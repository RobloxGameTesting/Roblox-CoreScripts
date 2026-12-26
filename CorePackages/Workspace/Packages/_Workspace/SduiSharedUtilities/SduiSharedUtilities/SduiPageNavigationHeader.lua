local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local IconButton = Foundation.IconButton
local BuilderIcons = require(parent.BuilderIcons)
local Responsive = require(parent.Responsive)
local usePreferredInput = Responsive.usePreferredInput
local SignalsReact = require(parent.SignalsReact)
local GetDisplayStore = require(parent.Display).GetDisplayStore
local AppHeaderBar = require(parent.AppHeaderBar)

local SduiIntegrationTypes = require(SduiSharedUtilities.SduiIntegrationTypes)
local NavButtonType = SduiIntegrationTypes.NavButtonType

local useScrollAwayHeaderPosition = require(SduiSharedUtilities.useScrollAwayHeaderPosition)

local function calculateSize(p): UDim2
	local displayStore = GetDisplayStore(p)
	local guiInset = displayStore.getGuiInset(p)
	return UDim2.new(1, 0, 0, displayStore.getTopBarHeight(p) - guiInset.top or 0)
end

local function SduiPageNavigationHeader(props)
	local closeCallback = props.closeCallback

	local tokens = useTokens()
	local preferredInput = usePreferredInput()
	local isDirectional = preferredInput == Responsive.Input.Directional
	local size = SignalsReact.useSignalBinding(calculateSize)

	local renderNavigation = React.useMemo(function()
		if
			not isDirectional
			and closeCallback
			and (props.navButtonType == NavButtonType.back or props.navButtonType == NavButtonType.close)
		then
			return function()
				return React.createElement("Frame", {
					Size = UDim2.new(0, tokens.Size.Size_1400, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
				}, {
					UIPadding = React.createElement("UIPadding", {
						PaddingLeft = UDim.new(0, -tokens.Size.Size_250),
					}),
					IconButton = React.createElement(IconButton, {
						SelectionOrder = 10,
						onActivated = closeCallback,
						isCircular = true,
						size = Foundation.Enums.InputSize.Large,
						icon = {
							name = if props.navButtonType == NavButtonType.close
								then BuilderIcons.Icon.X
								else BuilderIcons.Icon.ChevronLargeLeft,
							variant = Foundation.Enums.IconVariant.Regular,
						},
					}),
				})
			end
		end
		return nil
	end, { isDirectional, props.navButtonType, closeCallback })

	local children = {
		AppHeaderBarLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
		}),
		AppHeaderBar = React.createElement(AppHeaderBar.AppHeaderBar, {
			renderNavigation = renderNavigation,
			title = props.title,
			renderUtilities = props.renderUtilities,
			automaticHeight = true,
			paddingLeft = UDim.new(0, 0),
			paddingRight = UDim.new(0, 0),
			isTitleCentered = props.navButtonType ~= NavButtonType.back,
			shouldRenderTitle = true,
			onMedia = false,
		}),
	}

	local position = useScrollAwayHeaderPosition({
		enabled = props.scrollAwayHeader,

		scrollAwayHeight = if props.scrollAwayHeader then size:getValue().Y.Offset else nil,
	})

	return React.createElement("Frame", {
		[React.Tag] = props.contentTag,
		Size = size,
		LayoutOrder = props.layoutOrder or -1,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutomaticSize = if renderNavigation then Enum.AutomaticSize.Y else nil,
		ZIndex = 2,
		ClipsDescendants = false,
	}, {
		Content = React.createElement("Frame", {
			BackgroundColor3 = tokens.Color.Surface.Surface_0.Color3,
			Size = size,
			Position = position,
			BorderSizePixel = 0,
			AutomaticSize = if renderNavigation then Enum.AutomaticSize.Y else nil,
		}, children),
	})
end
return React.memo(SduiPageNavigationHeader)