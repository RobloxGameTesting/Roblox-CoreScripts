local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local View = Foundation.View
local Image = Foundation.Image
local Text = Foundation.Text
local Icon = Foundation.Icon
local Skeleton = Foundation.Skeleton
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local Radius = Foundation.Enums.Radius

local FFlagAppChatMomentShareCardUseFoundationImage = require(AppChat.Flags.FFlagAppChatMomentShareCardUseFoundationImage)
local FFlagAppChatNativeFoundationCornerRadii = require(AppChat.Flags.FFlagAppChatNativeFoundationCornerRadii)
local FFlagAppChatMomentShareCardLoadingSkeletons = require(AppChat.Flags.FFlagAppChatMomentShareCardLoadingSkeletons)
local FFlagAppChatMomentShareCardHideMomentsGlyph = require(AppChat.Flags.FFlagAppChatMomentShareCardHideMomentsGlyph)

local v = FFlagAppChatNativeFoundationCornerRadii and FFlagAppChatMomentShareCardUseFoundationImage

local GameCardError = require(script.Parent.Parent.GameCardComponents.GameCardError)
local MomentDetailsStatus = require(script.Parent.MomentDetailsStatus)

local MomentShareCardUnavailable = require(script.Parent.MomentShareCardUnavailable)

local function toUDim(offset) -- 4 equivalent calls inferred from this helper
	return if type(offset) == "number" then UDim.new(0, offset) else offset
end

local function roundedCorner(props)
	if props == nil then
		return nil
	end
	return React.createElement("UICorner", {
		TopLeftRadius = toUDim(props.topLeft), -- inferred equivalent call
		TopRightRadius = toUDim(props.topRight), -- inferred equivalent call
		BottomLeftRadius = toUDim(props.bottomLeft), -- inferred equivalent call
		BottomRightRadius = toUDim(props.bottomRight), -- inferred equivalent call
	})
end

local function MomentShareCardView(props)
	if props.status == MomentDetailsStatus.Error then
		return React.createElement(GameCardError)
	elseif props.status == MomentDetailsStatus.Unavailable or props.status == MomentDetailsStatus.Locked then
		return React.createElement(MomentShareCardUnavailable)
	end

	return React.createElement(View, {
		tag = "col auto-y",
		testId = "MomentShareCardView",
		Size = UDim2.fromOffset(props.mediaSize, 0),
		LayoutOrder = props.LayoutOrder,
	}, {
		MomentSharePlaceholder = React.createElement(View, {
			tag = "clip",
			testId = "MomentSharePlaceholder",
			Size = UDim2.fromOffset(props.mediaSize, props.mediaSize),
			LayoutOrder = 1,
		}, {
			MomentShareCardPoster = if props.hasMedia
				then React.createElement(
					View,
					{ tag = "size-full", testId = "MomentShareCardPoster" },
					{
						ShimmerClip = if not props.isPosterLoaded
							then React.createElement("CanvasGroup", {
								BackgroundTransparency = 1,
								ClipsDescendants = true,
								Size = UDim2.fromScale(1, 1),
								ZIndex = 1,
								[React.Tag] = "data-testid=MomentShareCardPosterShimmer",
							}, {
								Corner = roundedCorner(props.cornerRadii),
								Shimmer = React.createElement(Skeleton, {
									radius = Radius.None,
									Size = UDim2.fromScale(1, 1),
								}),
							})
							else nil,

						Poster = if props.posterContent ~= nil
							then (if v then React.createElement(Image, {
								tag = "size-full",
								ImageContent = props.posterContent,
								ScaleType = Enum.ScaleType.Crop,
								ZIndex = 2,
								testId = "MomentShareCardPosterImage",
								cornerRadius = props.cornerRadii,
							}) else React.createElement("ImageLabel", {
								BackgroundTransparency = 1,
								Size = UDim2.fromScale(1, 1),
								ImageContent = props.posterContent,
								ScaleType = Enum.ScaleType.Crop,
								ZIndex = 2,
								[React.Tag] = "data-testid=MomentShareCardPosterImage",
							}, {
								Corner = roundedCorner(props.cornerRadii),
							}))
							else nil,
					}
				)
				else nil,

			MomentSharePlayButton = if props.isVideo
				then React.createElement(
					View,
					{
						tag = "row align-x-center align-y-center position-center-center anchor-center-center size-1200-1200 radius-circle clip bg-over-media-0",
						testId = "MomentSharePlayButton",
						ZIndex = 2,
					},
					{
						Glyph = React.createElement(Icon, {
							name = IconName.PlayLarge,
							size = IconSize.Medium,
							style = props.playIconStyle,
						}),
					}
				)
				else nil,

			InteractionOverlay = React.createElement(View, {
				tag = "size-full",
				testId = "MomentShareInteractionOverlay",
				onActivated = props.onActivated,
				cornerRadius = if FFlagAppChatNativeFoundationCornerRadii then props.cornerRadii else nil,
				selection = { Selectable = props.selectable },
				ZIndex = 3,
			}, {
				Corner = if not FFlagAppChatNativeFoundationCornerRadii then roundedCorner(props.cornerRadii) else nil,
			}),
		}),
		Footer = React.createElement(
			View,
			{ tag = "col size-full-0 auto-y padding-medium", testId = "MomentShareFooter", LayoutOrder = 2 },
			{
				Username = if FFlagAppChatMomentShareCardLoadingSkeletons and props.isUsernameLoading
					then React.createElement(
						View,
						{ tag = "row align-y-center size-full-500", LayoutOrder = 1 },
						{
							Skeleton = React.createElement(Skeleton, {
								Size = UDim2.fromScale(0.6, 1),
								radius = Radius.Small,
								testId = "MomentShareUsernameSkeleton",
							}),
						}
					)
					elseif props.username
					then React.createElement(Text, {
						tag = "size-full-500 text-title-medium text-align-x-left text-truncate-end content-emphasis",
						Text = props.username,
						LayoutOrder = 1,
					})
					else nil,

				Metadata = if props.metadataText or FFlagAppChatMomentShareCardLoadingSkeletons and props.isMetadataLoading
					then React.createElement(
						View,
						{
							tag = "row align-y-center gap-xsmall size-full-500",
							testId = "MomentShareMetadata",
							LayoutOrder = 2,
						},
						{
							MomentsGlyph = if FFlagAppChatMomentShareCardHideMomentsGlyph
								then nil
								else React.createElement(Icon, {
									name = IconName.Moments,
									size = IconSize.Small,
									testId = "MomentShareMomentsGlyph",
									LayoutOrder = 1,
								}),
							MetadataText = if FFlagAppChatMomentShareCardLoadingSkeletons and props.isMetadataLoading
								then React.createElement(Skeleton, {
									Size = UDim2.fromScale(0.7, 1),
									radius = Radius.Small,
									testId = "MomentShareMetadataSkeleton",
									LayoutOrder = 2,
								})
								else React.createElement(Text, {
									tag = "fill auto-y text-body-medium text-align-x-left text-truncate-end content-default",
									Text = props.metadataText,
									LayoutOrder = 2,
								}),
						}
					)
					else nil,
			}
		),
	})
end

return React.memo(MomentShareCardView)