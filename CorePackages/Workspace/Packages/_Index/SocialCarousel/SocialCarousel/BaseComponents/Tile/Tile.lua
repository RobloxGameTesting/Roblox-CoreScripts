local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent
local Foundation = require(parent.Foundation)
local GetTextSize = require(parent.Style).GetTextSize
local React = require(parent.React)

local Enums = Foundation.Enums
local Image = Foundation.Image
local Skeleton = Foundation.Skeleton
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View
local Icon = Foundation.Icon
local IconSize = Foundation.Enums.IconSize
local StatusIndicator = Foundation.StatusIndicator
local StatusIndicatorVariant = Foundation.Enums.StatusIndicatorVariant
local Radius = Foundation.Enums.Radius

local FFlagSocialCarouselShowLoadingSkeleton = require(SocialCarousel.Flags.FFlagSocialCarouselShowLoadingSkeleton)
local FFlagSocialCarouselUnselectableSkeleton = require(SocialCarousel.Flags.FFlagSocialCarouselUnselectableSkeleton)
local FFlagSocialCarouselXSmallTileText = require(SocialCarousel.Flags.FFlagSocialCarouselXSmallTileText)
local FFlagSocialCarouselXXSmallTiles = require(SocialCarousel.Flags.FFlagSocialCarouselXXSmallTiles)
local useXSmallTileTypography = require(SocialCarousel.Hooks.useXSmallTileTypography)

local FIntSocalCarouselMaxNewRequestsCount = require(SocialCarousel.Flags.FIntSocalCarouselMaxNewRequestsCount)

local function Tile(props)
	local tileRef = props.tileRef or React.useRef(nil)
	local tokens = useTokens()
	local v
	local callback
	local v2
	local onAbsoluteSizeChanged
	if FFlagSocialCarouselXXSmallTiles then
		local state, setState = React.useBinding(0)
		v = state
		callback = React.useCallback(function(guiObject)
			setState(guiObject.AbsoluteSize.X * (props.iconScale or 0))
		end, { props.iconScale })
		local state2, setState2 = React.useBinding(0)
		v2 = state2
		onAbsoluteSizeChanged = React.useCallback(function(guiObject)
			setState2(guiObject.AbsoluteSize.X)
		end, {})
	end
	local state, setState = React.useState(false)
	local xSmallTileTypography = if FFlagSocialCarouselXSmallTileText then useXSmallTileTypography() else nil
	local fontStyle = if xSmallTileTypography then xSmallTileTypography.title else tokens.Typography.TitleSmall
	local fontStyle2 = if xSmallTileTypography then xSmallTileTypography.label else tokens.Typography.LabelSmall
	local isLoading = FFlagSocialCarouselShowLoadingSkeleton and props.isLoading

	local result = React.useMemo(
		function()
			if not props.title then
				return Vector2.new(0, 0)
			end

			return GetTextSize(
				props.title,
				fontStyle.FontSize,
				fontStyle.Font,
				Vector2.new(500, 500),
				{ addTemporaryPadding = false }
			)
		end,
		{
			props.title,
			if FFlagSocialCarouselXSmallTileText or FFlagSocialCarouselXXSmallTiles then fontStyle else nil,
		}
	)

	local element = React.useMemo(function()
		if not props.presenceIconEnabled and not props.titleIcon then
			return nil
		end

		if props.presenceIconEnabled then
			return (React.createElement(View, { tag = "size-300-300 bg-system-success radius-circle", LayoutOrder = 1 }))
		end
		if props.titleIcon then
			return (React.createElement(Image, {
				Image = props.titleIcon,
				tag = "size-300-300 radius-circle",
				LayoutOrder = 1,
			}))
		end

		return nil
	end, { props.titleIcon, props.presenceIconEnabled })

	local uiSizeConstraint = React.useMemo(
		function()
			if FFlagSocialCarouselXXSmallTiles and v2 then
				return React.createElement("UISizeConstraint", {
					MaxSize = v2:map(function(value: number): Vector2
						local sum = value - (element and 16 or 0) + 2 * (props.titleOverhang or 0)
						return Vector2.new(math.max(0, sum), result.Y)
					end),
				})
			end

			if not tileRef.current then
				return nil
			end

			local x = if element then tileRef.current.AbsoluteSize.X - 16 else tileRef.current.AbsoluteSize.X
			return (React.createElement("UISizeConstraint", { MaxSize = Vector2.new(x, result.Y) }))
		end,
		{
			result,
			if FFlagSocialCarouselXXSmallTiles then props.titleOverhang else nil,
			if FFlagSocialCarouselXXSmallTiles then v2 else nil,
			if FFlagSocialCarouselXXSmallTiles then element else nil,
		}
	)

	local onStateChanged = React.useCallback(function(p)
		setState(p == Enums.ControlState.Hover or p == Enums.ControlState.Pressed)
	end, {})

	local element2 = React.useMemo(function()
		if not props.subtitle then
			return nil
		end

		return (React.createElement(Text, {
			tag = "size-full-0 auto-y clip text-truncate-end",
			fontStyle = fontStyle2,
			Text = props.subtitle,
			LayoutOrder = 3,
		}))
	end, { props.subtitle, if FFlagSocialCarouselXSmallTileText then fontStyle2 else nil })

	local element3 = React.useMemo(function()
		if not props.badge then
			return nil
		end
		return (React.createElement(StatusIndicator, {
			Position = UDim2.new(0.9, 0, 0.1, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			variant = StatusIndicatorVariant.Emphasis,
			value = tonumber(props.badge),
			max = FIntSocalCarouselMaxNewRequestsCount,
		}))
	end, { props.badge })

	local createElement = React.createElement
	local testId = props.testId

	local itemSize = props.itemSize
	local layoutOrder = props.index

	local onActivated = if isLoading then nil else props.onActivated
	local stateLayer = { affordance = Enums.StateLayerAffordance.None }
	local selection

	if FFlagSocialCarouselUnselectableSkeleton and isLoading then
		selection = { Selectable = false }
	elseif not isLoading and props.selectionOrder then
		selection = {
			SelectionOrder = props.selectionOrder,
			Selectable = props.selectable == nil or props.selectable,
		}
	else
		selection = nil
	end

	local props2 = {
		testId = testId,
		tag = "auto-none",
		Size = itemSize,
		LayoutOrder = layoutOrder,
		ref = tileRef,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		onStateChanged = onStateChanged,
		onActivated = onActivated,
		stateLayer = stateLayer,
		selection = selection,
	}

	return createElement(View, props2, {
		Content = React.createElement(
			View,
			{ tag = "size-full col align-x-center gap-small" },
			{
				Image = if isLoading
					then React.createElement(
						View,
						{ tag = "size-full aspect-1-1", LayoutOrder = 1 },
						{
							AvatarSkeleton = React.createElement(Skeleton, {
								tag = "size-full",
								radius = Radius.Circle,
							}),
						}
					)
					else React.createElement(
						Image,
						{
							Image = props.image,
							tag = {
								["size-full"] = true,
								["aspect-1-1"] = true,
								["bg-shift-300"] = not state and not props.altBackground,
								["bg-system-neutral"] = not state and props.altBackground,
								["radius-circle"] = true,
								["bg-shift-400"] = state and not props.altBackground,
								["bg-system-contrast"] = state and props.altBackground,
								["align-x-center"] = true,
								["align-y-center"] = true,
								row = true,
							},
							LayoutOrder = 1,
							onAbsoluteSizeChanged =
								if FFlagSocialCarouselXXSmallTiles and props.iconScale then callback else nil,
						},
						{
							Icon = if props.icon
								then React.createElement(Icon, {
									name = props.icon,
									size = if FFlagSocialCarouselXXSmallTiles and props.iconScale
										then v
										else IconSize.Large,
									variant = if FFlagSocialCarouselXXSmallTiles then props.iconVariant else nil,
								})
								else nil,
						}
					),

				TextContainer = React.createElement(
					View,
					{ tag = "size-full-0 row auto-y gap-xsmall align-x-center align-y-center", LayoutOrder = 2 },
					{
						TitleIcon = if isLoading then nil else element,
						Title = if props.title and not isLoading
							then React.createElement(Text, {
								tag = "auto-xy text-align-x-left clip text-truncate-end",
								fontStyle = fontStyle,
								Text = props.title,
								LayoutOrder = 2,
							}, { UISizeConstraint = uiSizeConstraint })
							else React.createElement(Skeleton, {
								Size = UDim2.new(1, 0, 0, 16),
								radius = if isLoading then Radius.Small else nil,
								LayoutOrder = 2,
							}),
					}
				),
				Subtitle = if isLoading then nil else element2,
			}
		),
		Badge = if isLoading then nil else element3,
	})
end

return Tile