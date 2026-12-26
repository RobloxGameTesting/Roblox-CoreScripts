local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local FFlagBuildAdsUiPolish = require(BuildExperience.Flags.FFlagBuildAdsUiPolish)
local useScrollPerformanceTracker = require(BuildExperience.Telemetry.useScrollPerformanceTracker)

local IconButton = Foundation.IconButton
local Divider = Foundation.Divider
local ScrollView = Foundation.ScrollView
local Text = Foundation.Text
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local IconName = Foundation.Enums.IconName
local InputSize = Foundation.Enums.InputSize

local function OverflowMenuPageShell(props)
	local testId = props.testId or "overflow-menu-page"
	local ref = React.useRef(nil)
	useScrollPerformanceTracker(props.scrollPerformanceIntervalName or "BuildOverflowMenuPageShell", ref)
	local contentBody = React.createElement(View, {
		tag = {
			["composition-content-body"] = true,
			["col size-full"] = props.disableScrolling == true,
			["col size-full-0 auto-y"] = props.disableScrolling ~= true,
		},
		testId = `{testId}-content-body`,
	}, { Content = props.content })

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = {
			["composition-layout-detail"] = true,
			["col align-x-center size-full bg-surface-0"] = true,
		},
		testId = testId,
	}, {
		Header = React.createElement(View, {
			LayoutOrder = 1,
			tag = {
				["composition-content-header"] = true,
				["row align-y-center gap-small size-full-0 auto-y padding-y-small"] = true,
			},
			testId = `{testId}-header`,
		}, {
			Close = React.createElement(IconButton, {
				LayoutOrder = 1,
				icon = props.closeIcon or IconName.ChevronLargeLeft,
				isCircular = true,
				isDisabled = props.isCloseDisabled,
				onActivated = props.onClose,
				size = InputSize.Large,
				testId = `{testId}-close`,
				variant = ButtonVariant.Utility,
			}),
			Title = if props.headerContent ~= nil
				then React.createElement(View, {
					LayoutOrder = 2,
					tag = "grow auto-y",
					testId = `{testId}-header-content`,
				}, { Content = props.headerContent })
				else React.createElement(Text, {
					LayoutOrder = 2,
					Text = props.title,
					tag = "fill text-heading-medium text-align-x-left text-truncate-end content-emphasis",
				}),
			Trailing = if props.headerTrailing ~= nil
				then React.createElement(View, {
					LayoutOrder = 3,
					tag = "auto-xy",
					testId = `{testId}-header-trailing`,
				}, { Content = props.headerTrailing })
				else nil,
		}),

		Body = if props.disableScrolling
			then React.createElement(View, {
				LayoutOrder = 2,
				tag = "fill size-full-0 bg-surface-0",
				testId = `{testId}-body`,
			}, { ContentBody = contentBody })
			else React.createElement(ScrollView, {
				LayoutOrder = 2,
				scrollingFrameRef = ref,
				tag = "fill size-full-0 bg-surface-0",
				testId = `{testId}-scroll-view`,
				scroll = {
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					CanvasSize = UDim2.new(1, 0, 0, 0),
					ScrollingDirection = Enum.ScrollingDirection.Y,
				},
			}, { ContentBody = contentBody }),
		FooterDivider = if props.footer ~= nil and props.footerDivider ~= false
			then React.createElement(Divider, {
				LayoutOrder = 3,
				testId = `{testId}-footer-divider`,
			})
			else nil,

		Footer = if props.footer ~= nil
			then React.createElement(View, {
				LayoutOrder = 4,
				ZIndex = if FFlagBuildAdsUiPolish then 2 else nil,
				tag = {
					["composition-content-body"] = true,
					["size-full-0 auto-y"] = true,
				},
				testId = `{testId}-footer-body`,
			}, { Footer = props.footer })
			else nil,
	})
end

return OverflowMenuPageShell