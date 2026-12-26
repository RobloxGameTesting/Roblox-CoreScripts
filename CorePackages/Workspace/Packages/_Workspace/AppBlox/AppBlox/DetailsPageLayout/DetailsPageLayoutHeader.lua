local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Responsive = require(parent.Responsive)

local View = Foundation.View
local IconButton = Foundation.IconButton
local useTokens = Foundation.Hooks.useTokens
local useDeviceInsets = Responsive.useDeviceInsets

local DetailsPageLayoutContext = require(script.Parent.DetailsPageLayoutContext)

local function DetailsPageLayoutHeader(props, ref)
	local tokens = useTokens()
	local deviceInsets = useDeviceInsets()
	local detailsPageLayout = React.useContext(DetailsPageLayoutContext)
	local setHasHeader = detailsPageLayout.setHasHeader

	React.useEffect(function()
		setHasHeader(true)
		return function()
			setHasHeader(false)
		end
	end, { setHasHeader })

	local hasFullBleed = detailsPageLayout.hasFullBleed
	local headerBarHeight = detailsPageLayout.headerBarHeight
	local stickyHeaderActive = detailsPageLayout.stickyHeaderActive
	local headerOpacity = detailsPageLayout.headerOpacity
	local top = deviceInsets.top
	local onClose = detailsPageLayout.onClose
	local isFullscreenOverlay = detailsPageLayout.isFullscreenOverlay
	local onExitFullscreenOverlay = detailsPageLayout.onExitFullscreenOverlay
	local closeIconName = props.closeIconName or Foundation.Enums.IconName.ChevronLargeLeft
	local backgroundColor = props.backgroundColor or tokens.Color.Surface.Surface_0
	local rowalignycenterfillsizefull0autoypaddingxmedium = Responsive.useBreakpointXOrSmaller(Responsive.Keys.Small)
	local testId = detailsPageLayout.testId

	assert(testId, "DetailsPageLayout.Header must be used within DetailsPageLayout.Root")

	local onActivated
	if isFullscreenOverlay and onExitFullscreenOverlay then
		onActivated = onExitFullscreenOverlay
	else
		onActivated = onClose
	end

	local icon = if isFullscreenOverlay then Foundation.Enums.IconName.ChevronLargeLeft else closeIconName
	local headerOpacity2 = if isFullscreenOverlay then nil else headerOpacity
	local visible = if hasFullBleed and headerOpacity2
		then headerOpacity2:map(function(value: number)
			return value >= 0.5
		end)
		else nil

	local headerOpacity3 = props.children
		and (hasFullBleed and headerOpacity2 or not hasFullBleed or stickyHeaderActive)

	local closeButton
	if onActivated then
		closeButton = React.createElement(IconButton, {
			variant = Foundation.Enums.ButtonVariant.Utility,
			size = if rowalignycenterfillsizefull0autoypaddingxmedium
				then Foundation.Enums.InputSize.Medium
				else Foundation.Enums.InputSize.Large,
			icon = icon,
			onActivated = onActivated,
			testId = if testId then `{testId}--close-button` else nil,
		})
	end

	local headerContent
	if props.fullWidthContent then
		headerContent = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "fill size-full-0" },
			{
				CloseButtonOverlay = if closeButton
					then React.createElement(
						View,
						{
							ZIndex = 2,
							AnchorPoint = Vector2.new(0, 0.5),
							Position = UDim2.new(
								0,
								if rowalignycenterfillsizefull0autoypaddingxmedium then tokens.Padding.Medium else tokens.Padding.XLarge,
								0.5,
								math.floor(top / 2)
							),
							tag = {
								["auto-xy radius-medium"] = props.backgroundColor ~= nil,
								["auto-xy radius-medium bg-over-media-0"] = props.backgroundColor == nil,
							},
							backgroundStyle = if props.backgroundColor
								then { Color3 = backgroundColor.Color3, Transparency = backgroundColor.Transparency }
								else nil,
						},
						{ CloseButton = closeButton }
					)
					else nil,

				Children = if headerOpacity3
					then React.createElement(View, {
						Size = UDim2.new(1, 0, 1, -top),
						Position = UDim2.new(0, 0, 0, top),
						Visible = visible,
					}, {
						Content = React.createElement(React.Fragment, nil, props.children),
					})
					else nil,
			}
		)
	else
		headerContent = React.createElement(View, {
			LayoutOrder = 1,
			tag = {
				["row align-y-center fill size-full-0 auto-y padding-x-medium"] = rowalignycenterfillsizefull0autoypaddingxmedium,
				["row align-y-center fill size-full-0 auto-y padding-x-xlarge"] = not rowalignycenterfillsizefull0autoypaddingxmedium,
			},
			padding = if top > 0 then { top = UDim.new(0, top) } else nil,
		}, {
			Container = if closeButton
				then React.createElement(
					View,
					{
						tag = {
							["auto-xy radius-medium"] = props.backgroundColor ~= nil,
							["auto-xy radius-medium bg-over-media-0"] = props.backgroundColor == nil,
						},
						backgroundStyle = if props.backgroundColor
							then { Color3 = backgroundColor.Color3, Transparency = backgroundColor.Transparency }
							else nil,
					},
					{ CloseButton = closeButton }
				)
				else nil,

			Children = if headerOpacity3
				then React.createElement(View, {
					tag = "fill auto-y",
					LayoutOrder = 1,
					Visible = visible,
				}, {
					Content = React.createElement(React.Fragment, nil, props.children),
				})
				else nil,
		})
	end

	return React.createElement(View, {
		ZIndex = 2,
		Size = UDim2.new(1, 0, 0, headerBarHeight),
		tag = "col",
		backgroundStyle = if not hasFullBleed or not headerOpacity2
			then {
				Color3 = backgroundColor.Color3,
				Transparency = backgroundColor.Transparency,
			}
			else headerOpacity2:map(function(value: number)
				return {
					Color3 = backgroundColor.Color3,
					Transparency = math.lerp(1, backgroundColor.Transparency, value),
				}
			end),
		ref = ref,
	}, {
		HeaderContent = headerContent,
		BottomBorder = React.createElement(View, {
			LayoutOrder = 2,
			backgroundStyle = if headerOpacity2
				then headerOpacity2:map(function(value: number)
					return {
						Color3 = tokens.Color.Stroke.Muted.Color3,
						Transparency = math.lerp(1, tokens.Color.Stroke.Muted.Transparency, value),
					}
				end)
				else {
					Color3 = tokens.Color.Stroke.Muted.Color3,
					Transparency = tokens.Color.Stroke.Muted.Transparency,
				},
			testId = if testId then `{testId}--header--bottom-border` else nil,
			Size = UDim2.new(1, 0, 0, tokens.Stroke.Standard),
		}),
	})
end

return React.memo(React.forwardRef(DetailsPageLayoutHeader))