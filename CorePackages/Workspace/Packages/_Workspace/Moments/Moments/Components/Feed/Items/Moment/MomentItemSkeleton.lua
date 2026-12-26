local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local AppComposition = require(parent.AppComposition)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local Skeleton = Foundation.Skeleton
local View = Foundation.View

local Radius = Foundation.Enums.Radius

local useCompositionLayout = AppComposition.useCompositionLayout
local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useFormFactor = MomentsCommon.Hooks.useFormFactor
local useTokens = Foundation.Hooks.useTokens

local FormFactor = MomentsCommon.Enums.FormFactor
local GradientBackdrop = MomentsCommon.Components.GradientBackdrop

local momentLayout = require(script.Parent.momentLayout)
local MomentOverlayInsetContext = require(script.Parent.MomentOverlayInsetContext)
local MomentPushedFeedSafeAreaContext = require(script.Parent.MomentPushedFeedSafeAreaContext)
local FFlagMomentsFeedAboveNavBar = require(Moments.Flags.FFlagMomentsFeedAboveNavBar)
local FFlagMomentsHideNavBarOnScroll = require(Moments.Flags.FFlagMomentsHideNavBarOnScroll)

local function MomentItemSkeleton(props)
	local tokens = useTokens()
	local formFactor = useFormFactor()
	local compositionLayout = useCompositionLayout()
	local deviceInsets = useDeviceInsets()
	local isWide = formFactor == FormFactor.Wide
	local margin = compositionLayout.margin
	local size, setSize = React.useBinding(UDim2.fromScale(1, 0))

	local v = 2 * tokens.Padding.XLarge
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setSize(UDim2.new(1, 0, 0, guiObject.AbsoluteSize.Y + v))
	end, { v })

	local momentPushedFeedSafeArea = MomentPushedFeedSafeAreaContext.useMomentPushedFeedSafeArea()
	local v2 = if momentPushedFeedSafeArea ~= nil then momentPushedFeedSafeArea else deviceInsets

	local momentOverlayInset = MomentOverlayInsetContext.useMomentOverlayInset()

	local momentOverlayInsetRatio
	if FFlagMomentsHideNavBarOnScroll then
		momentOverlayInsetRatio = MomentOverlayInsetContext.useMomentOverlayInsetRatio()
	end

	local currentMomentOverlayInset = momentOverlayInset
	local flag = currentMomentOverlayInset > 0

	if FFlagMomentsFeedAboveNavBar then
		currentMomentOverlayInset = 0
		flag = momentOverlayInset > 0
	end
	local bottom = if v2 ~= nil then v2.bottom else 0

	local max = math.max(tokens.Padding.XLarge, bottom)

	local offset
	if flag then
		offset = tokens.Padding.Medium + currentMomentOverlayInset
	else
		offset = max + currentMomentOverlayInset
	end

	local bottom2 = UDim.new(0, offset)

	if momentOverlayInsetRatio ~= nil and momentOverlayInset > 0 then
		bottom2 = MomentOverlayInsetContext.mapSlidingInsetPadding(
			momentOverlayInsetRatio,
			momentOverlayInset,
			tokens.Padding.Medium
		)
	end
	local children = {
		CreatorRow = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "row align-x-left align-y-center gap-small auto-xy" },
			{
				Avatar = React.createElement(Skeleton, {
					LayoutOrder = 1,
					radius = Radius.Circle,
					Size = UDim2.fromOffset(momentLayout.AVATAR_SIZE, momentLayout.AVATAR_SIZE),
				}),
				Username = React.createElement(Skeleton, {
					LayoutOrder = 2,
					radius = Radius.Medium,
					Size = UDim2.fromOffset(momentLayout.USERNAME_SHIMMER.X, momentLayout.USERNAME_SHIMMER.Y),
				}),
			}
		),

		Description = React.createElement(Skeleton, {
			LayoutOrder = 2,
			radius = Radius.Medium,
			Size = UDim2.fromOffset(
				if isWide then 280 else 200,
				14
			),
		}),

		Experience = React.createElement(Skeleton, {
			LayoutOrder = 3,
			radius = Radius.Medium,
			Size = UDim2.fromOffset(tokens.Size.Size_1000, tokens.Size.Size_1000),
		}),
	}

	local BOTTOM_UI_MAX_SIZE = momentLayout.BOTTOM_UI_MAX_SIZE
	local infoFrame

	if v2 ~= nil then
		local padding = {
			top = UDim.new(0, tokens.Padding.XLarge),
			left = UDim.new(0, math.max(margin, v2.left)),
			right = UDim.new(0, math.max(margin, v2.right)),
			bottom = bottom2,
		}
		infoFrame = React.createElement(View, {
			tag = "col align-x-left align-y-bottom gap-medium position-bottom-center anchor-bottom-center size-full-0 auto-y",
			padding = padding,
			testId = "--moments-moment-item-skeleton-info-frame",
			sizeConstraint = { MaxSize = BOTTOM_UI_MAX_SIZE },
			onAbsoluteSizeChanged = onAbsoluteSizeChanged,
			ZIndex = 2,
		}, children)
	else
		infoFrame = React.createElement(View, {
			tag = "col align-x-left align-y-bottom gap-medium position-bottom-center anchor-bottom-center size-full-0 auto-y",
			padding = {
				top = UDim.new(0, tokens.Padding.XLarge),
				left = UDim.new(0, margin),
				right = UDim.new(0, margin),
				bottom = bottom2,
			},
			testId = "--moments-moment-item-skeleton-info-frame",
			sizeConstraint = { MaxSize = BOTTOM_UI_MAX_SIZE },
			onAbsoluteSizeChanged = onAbsoluteSizeChanged,
			ZIndex = 2,
		}, children)
	end

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "size-full clip bg-surface-0",
	}, {
		Media = React.createElement(
			View,
			{ tag = "size-full", ZIndex = 1 },
			{
				Shimmer = React.createElement(Skeleton, { Size = UDim2.fromScale(1, 1) }),
			}
		),

		Overlay = React.createElement(
			View,
			{ tag = "position-bottom-center anchor-bottom-center size-full-0 auto-y", ZIndex = 2 },
			{
				Backdrop = React.createElement(GradientBackdrop, {
					color3 = tokens.Color.Common.Scrim.Color3,
					rotation = 270,
					size = size,
				}),

				InfoFrame = infoFrame,
			}
		),
	})
end

return MomentItemSkeleton