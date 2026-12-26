local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local Constants = require(AppChat.Constants)
local RoundedVariant = require(AppChat.Enums.RoundedVariant)

local Text = Foundation.Text
local Skeleton = Foundation.Skeleton
local Icon = Foundation.Icon
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens
local useScaledValue = Foundation.Hooks.useScaledValue

local useAbbreviatedNumberLocalization = require(parent.Localization).Hooks.useAbbreviatedNumberLocalization

local GameCardThumbnail = require(script.Parent.GameCardThumbnail)

local v = {
	thumbnailAspectRatio = 16 / 9,
	thumbnailRoundedVariant = RoundedVariant.Top,
	isRepliedTo = false,
	isIncoming = false,
	isPending = false,
}

function GameCardGroupable(p)
	local union = Cryo.Dictionary.union(v, p)
	local tokens = useTokens()
	local text = useAbbreviatedNumberLocalization(union.gamePlayerCount)
	local size_1600 = tokens.Size.Size_1600
	local udim = UDim2.fromOffset(
		useScaledValue(Constants.GameCard.THUMBNAIL_WIDTH),
		useScaledValue(Constants.GameCard.THUMBNAIL_HEIGHT)
	)
	local udim_2 = UDim2.new(1, 0, 0, size_1600)

	local isRepliedTo = union.isRepliedTo

	local textStyle
	if isRepliedTo then
		textStyle = tokens.Color.Content.Default
	else
		textStyle = tokens.Color.Content.Emphasis
	end

	return React.createElement(View, {
		tag = "col auto-xy",
		LayoutOrder = union.LayoutOrder,
	}, {
		ThumbnailContainer = React.createElement(View, {
			Size = udim,
			LayoutOrder = 1,
		}, {
			Thumbnail = React.createElement(GameCardThumbnail, {
				LayoutOrder = 1,
				gameThumbnail = union.gameThumbnail,
				roundedVariant = union.thumbnailRoundedVariant,
				aspectRatio = union.thumbnailAspectRatio,
				onActivated = union.onThumbnailActivated,
				Visible = not union.isLoading,
			}),
		}),

		Footer = React.createElement(View, {
			tag = "padding-medium",
			Size = udim_2,
			LayoutOrder = 2,
		}, {
			Skeleton = React.createElement(View, {
				tag = "col size-full-full gap-xsmall",
				Visible = union.isLoading,
			}, {
				TitleSkeleton = React.createElement(View, {
					tag = "grow-4",
					Size = UDim2.new(0.9, 0, 0, 0),
					LayoutOrder = 1,
				}, {
					React.createElement(Skeleton, {
						tag = "size-full-full",
						radius = Foundation.Enums.Radius.Small,
					}),
				}),
				MetadataSkeleton = React.createElement(View, {
					tag = "grow-3",
					Size = UDim2.new(0.5, 0, 0, 0),
					LayoutOrder = 2,
				}, {
					React.createElement(Skeleton, {
						tag = "size-full-full",
						radius = Foundation.Enums.Radius.Small,
					}),
				}),
			}),

			Content = React.createElement(View, {
				tag = "row size-full-full gap-small items-center align-y-center flex-between",
				Visible = not union.isLoading,
			}, {
				TextContainer = React.createElement(View, {
					tag = "col size-0-full fill align-y-center radius-small",
					LayoutOrder = 1,
					onActivated = union.onMetadataActivated,
					Selectable = union.onMetadataActivated ~= nil,
				}, {
					Title = if union.gameName
						then React.createElement(Text, {
							tag = "auto-y size-full-500 text-title-medium text-align-x-left text-truncate-split",
							Text = union.gameName,
							textStyle = textStyle,
							LayoutOrder = 1,
						})
						else nil,

					Metadata = if union.gameRating or text
						then React.createElement(
							View,
							{ tag = "row auto-y size-full-500 gap-medium align-y-center", LayoutOrder = 2 },
							{
								RatingContainer = if union.gameRating
									then React.createElement(
										View,
										{ tag = "auto-xy row gap-xsmall align-y-center", LayoutOrder = 1 },
										{
											RatingIcon = React.createElement(Icon, {
												name = IconName.ThumbUp,
												size = IconSize.Small,
												LayoutOrder = 1,
											}),
											Rating = React.createElement(Text, {
												tag = "auto-xy text-body-small content-default text-truncate-split",
												Text = union.gameRating,
												LayoutOrder = 2,
											}),
										}
									)
									else nil,

								PlayerCountContainer = if text
									then React.createElement(
										View,
										{ tag = "auto-xy row gap-xsmall align-y-center", LayoutOrder = 2 },
										{
											PlayerCountIcon = React.createElement(Icon, {
												name = IconName.PersonPlay,
												size = IconSize.Small,
												LayoutOrder = 1,
											}),
											PlayerCount = React.createElement(Text, {
												tag = "auto-xy text-body-small content-default text-truncate-split",
												Text = text,
												LayoutOrder = 2,
											}),
										}
									)
									else nil,
							}
						)
						else nil,
				}),

				PlayButton = if union.onPlayButtonActivated and union.playButtonLabel
					then React.createElement(Foundation.Button, {
						text = union.playButtonLabel,
						variant = Foundation.Enums.ButtonVariant.SubEmphasis,
						size = Foundation.Enums.InputSize.Small,
						onActivated = union.onPlayButtonActivated,
						LayoutOrder = 2,
					})
					elseif union.onPlayButtonActivated then React.createElement(Foundation.IconButton, {
						icon = IconName.PlayLarge,
						isCircular = true,
						variant = Foundation.Enums.ButtonVariant.Emphasis,
						onActivated = union.onPlayButtonActivated,
						LayoutOrder = 2,
					})
					else nil,
			}),
		}),
	})
end

return React.memo(GameCardGroupable)