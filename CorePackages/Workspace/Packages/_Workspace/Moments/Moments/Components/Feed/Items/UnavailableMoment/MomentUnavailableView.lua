local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local Icon = Foundation.Icon
local Text = Foundation.Text
local View = Foundation.View

local IconSize = Foundation.Enums.IconSize
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance

local useLocalization = Localization.Hooks.useLocalization
local useTokens = Foundation.Hooks.useTokens

local MomentOverlayInsetContext = require(Moments.Components.Feed.Items.Moment.MomentOverlayInsetContext)
local FFlagMomentsHideNavBarOnScroll = require(Moments.Flags.FFlagMomentsHideNavBarOnScroll)

local v = {
	title = "Feature.Moments.Label.MomentRemovedTitle",
	body = "Feature.Moments.Label.MomentRemovedBody",
}

local v2 = {
	title = "Feature.Moments.Label.MomentUnavailable",
	body = "Feature.Moments.Label.MomentUnavailableDefault",
}

local options = {
	duration = 0.75,
	easingStyle = { 0.37, 0, 0.63, 1 },
}

local function MomentUnavailableView(props)
	local tokens = useTokens()
	local localization = useLocalization(if props.isModerated then v else v2)
	local animate = props.animate

	local ref = React.useRef(animate)
	local ref2 = React.useRef(nil)
	local callback = React.useCallback(function(x: number)
		local current = ref2.current
		if ref.current and current ~= nil then
			current(ReactOtter.ease(if x >= 0.5 then 0 else 1, options))
		end
	end, {})
	local animatedBinding, current = ReactOtter.useAnimatedBinding(0, callback)

	React.useEffect(function()
		ref.current = animate
		ref2.current = current
		if animate then
			current(ReactOtter.ease(1, options))
		else
			current(ReactOtter.instant(0))
		end
	end, { animate, current })

	local v3 = 8 / tokens.Size.Size_1200
	local position = animatedBinding:map(function(value: number)
		return UDim2.fromScale(0.5, 0.5 + value * v3)
	end)

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "size-full bg-surface-0",
		testId = "moments-unavailable-moment",
	}, {
		Content = React.createElement(
			View,
			{ tag = "col align-x-center align-y-center size-full padding-x-xlarge", ZIndex = 1 },
			{
				TextBlock = React.createElement(View, {
					tag = "col align-x-center gap-small size-full-0 auto-y",
					sizeConstraint = { MaxSize = Vector2.new(420, math.huge) },
				}, {
					Title = React.createElement(Text, {
						LayoutOrder = 1,
						Text = localization.title,
						tag = "size-full-0 auto-y text-heading-small text-wrap text-align-x-center content-emphasis",
					}),
					Body = React.createElement(Text, {
						LayoutOrder = 2,
						Text = localization.body,
						tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-center content-default",
					}),
				}),
			}
		),

		NextAffordance = React.createElement(View, {
			tag = "position-bottom-center anchor-bottom-center auto-xy",
			padding = {
				bottom = if FFlagMomentsHideNavBarOnScroll and props.bottomInsetRatio ~= nil
					then MomentOverlayInsetContext.mapSlidingInsetPadding(
						props.bottomInsetRatio,
						props.bottomInset or 0,
						tokens.Padding.Small
					)
					else UDim.new(0, (props.bottomInset or 0) + tokens.Padding.Small),
			},
			ZIndex = 2,
		}, {
			NextButton = React.createElement(View, {
				tag = "size-1200 radius-circle",
				onActivated = props.onNext,
				stateLayer = { affordance = StateLayerAffordance.None },
				testId = "moments-unavailable-next",
			}, {
				Arrow = React.createElement(Icon, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = position,
					name = BuilderIcons.Icon.DoubleChevronLargeDown,
					size = IconSize.Large,
					style = tokens.Color.Content.Emphasis,
					testId = "moments-unavailable-next-arrow",
				}),
			}),
		}),
	})
end

return MomentUnavailableView