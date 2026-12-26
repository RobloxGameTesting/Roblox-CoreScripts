local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local View = Foundation.View
local Text = Foundation.Text
local Image = Foundation.Image
local Icon = Foundation.Icon
local Button = Foundation.Button
local IconButton = Foundation.IconButton
local Skeleton = Foundation.Skeleton
local ButtonVariant = Foundation.Enums.ButtonVariant
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local InputSize = Foundation.Enums.InputSize
local Radius = Foundation.Enums.Radius
local useTokens = Foundation.Hooks.useTokens
local useScaledValue = Foundation.Hooks.useScaledValue
local useTextSizeOffset = Foundation.Hooks.useTextSizeOffset

local Constants = require(AppChat.Constants)
local FFlagAppChatGenericShareLinkPreview = require(AppChat.Flags.FFlagAppChatGenericShareLinkPreview)
local getGroupCornerRadii = require(AppChat.Components.ChatConversation.Grouping.getGroupCornerRadii)
local loadFoundationCloudAsset = require(AppChat.Utils.loadFoundationCloudAsset)
local AssetCardTypes = require(script.Parent.AssetCardTypes)

local Status = AssetCardTypes.Status

local v = table.freeze({ Color3 = Color3.new(1, 1, 1), Transparency = 1 })

local function ErrorContent(props)
	local image = React.useMemo(function()
		local foundationCloudAsset = loadFoundationCloudAsset("pictograms/alert")
		return foundationCloudAsset
	end, {})

	return React.createElement(
		View,
		{ tag = "col align-x-center gap-small size-full-0 auto-y padding-xxlarge", testId = "AssetCardError" },
		{
			Pictogram = React.createElement(Image, {
				tag = "size-1600 content-system-contrast",
				Image = image,
				ScaleType = Enum.ScaleType.Fit,
				LayoutOrder = 1,
			}),
			Text = if props.text
				then React.createElement(Text, {
					tag = "size-full-0 auto-y text-body-large text-wrap text-align-x-center content-system-contrast",
					Text = props.text,
					LayoutOrder = 2,
				})
				else nil,
		}
	)
end

local function Media(props)
	local tokens = useTokens()
	local scale
	if props.isPictogram then
		scale = props.pictogramScale or 0.66
	else
		scale = FFlagAppChatGenericShareLinkPreview and props.imageScale or 1
	end

	return React.createElement(View, {
		tag = "bg-shift-200",
		testId = "AssetCardMedia",
		Size = UDim2.fromOffset(props.width, math.round(props.width / props.aspectRatio)),
		cornerRadius = props.cornerRadii,
		onActivated = props.onActivated,
		isDisabled = props.isDisabled,
		selection = { Selectable = props.isSelectable },
		cursor = { radius = props.cursorRadius },
		ref = props.mediaRef,
		LayoutOrder = props.LayoutOrder,
	}, {
		Image = if props.image
			then React.createElement(Image, {
				tag = "position-center-center anchor-center-center",
				testId = "AssetCardMediaImage",
				Size = UDim2.fromScale(scale, scale),
				ImageContent = props.image,
				ScaleType = if props.isPictogram then Enum.ScaleType.Fit else Enum.ScaleType.Crop,
				imageStyle = if props.isImageLoading then v
					elseif props.isPictogram then tokens.Color.Content.Emphasis
					else nil,

				cornerRadius = props.cornerRadii,
				ZIndex = 1,
			})
			else nil,

		Overlay = if props.overlayIcon
			then React.createElement(
				View,
				{
					tag = "row align-x-center align-y-center position-center-center anchor-center-center size-1200-1200 radius-circle bg-over-media-0",
					testId = "AssetCardMediaOverlay",
					ZIndex = 3,
				},
				{
					Icon = React.createElement(Icon, {
						name = props.overlayIcon,
						size = IconSize.Medium,
						style = tokens.Color.Content.Emphasis,
					}),
				}
			)
			else nil,
	})
end

local function SkeletonRow(props)
	return React.createElement(View, {
		tag = `row align-y-center {props.heightTag}`,
		LayoutOrder = props.LayoutOrder,
	}, {
		Skeleton = React.createElement(Skeleton, {
			Size = UDim2.fromScale(props.width, 1),
			radius = Radius.Small,
			testId = props.testId,
		}),
	})
end

local function Title(props)
	local tokens = useTokens()
	local textSizeOffset = useTextSizeOffset()

	if props.isLoading then
		return React.createElement(SkeletonRow, {
			heightTag = "size-full-500",
			width = 0.6,
			testId = "AssetCardTitleSkeleton",
			LayoutOrder = props.LayoutOrder,
		})
	end
	if props.text == nil then
		return nil
	end

	local titleMedium = tokens.Typography.TitleMedium
	local y = math.ceil((titleMedium.FontSize + textSizeOffset) * titleMedium.LineHeight * props.maxLines)

	return React.createElement(Text, {
		tag = {
			["size-full-0 auto-y text-title-medium text-align-x-left text-truncate-end content-emphasis"] = true,
			["text-wrap"] = props.maxLines > 1,
		},
		testId = "AssetCardTitle",
		Text = props.text,
		sizeConstraint = if props.maxLines > 1 then { MaxSize = Vector2.new(math.huge, y) } else nil,
		LayoutOrder = props.LayoutOrder,
	})
end

local function Subtitle(props)
	if not props.isLoading and props.text == nil then
		return nil
	end

	local tag = {
		["row align-y-center gap-xsmall"] = true,
		["size-full-500"] = props.isLoading,
		["size-full-0 auto-y"] = not props.isLoading,
	}

	return React.createElement(View, {
		tag = tag,
		testId = "AssetCardSubtitle",
		LayoutOrder = props.LayoutOrder,
	}, {
		Icon = if props.icon
			then React.createElement(Icon, {
				name = props.icon,
				size = IconSize.Small,
				testId = "AssetCardSubtitleIcon",
				LayoutOrder = 1,
			})
			else nil,

		Text = if props.isLoading
			then React.createElement(Skeleton, {
				Size = UDim2.fromScale(0.7, 1),
				radius = Radius.Small,
				testId = "AssetCardSubtitleSkeleton",
				LayoutOrder = 2,
			})
			else React.createElement(Text, {
				tag = "fill auto-y text-body-medium text-align-x-left text-truncate-end content-default",
				Text = props.text,
				LayoutOrder = 2,
			}),
	})
end

local function GameStat(props)
	return React.createElement(View, {
		tag = "row align-y-center gap-xsmall auto-xy",
		LayoutOrder = props.LayoutOrder,
	}, {
		Icon = React.createElement(Icon, {
			name = props.icon,
			size = IconSize.Small,
			LayoutOrder = 1,
		}),
		Text = React.createElement(Text, {
			tag = "auto-xy text-body-small content-default",
			Text = props.text,
			LayoutOrder = 2,
		}),
	})
end

local function GameStats(props)
	if props.isLoading then
		return React.createElement(SkeletonRow, {
			heightTag = "size-full-400",
			width = 0.4,
			testId = "AssetCardGameStatsSkeleton",
			LayoutOrder = props.LayoutOrder,
		})
	end
	if props.rating == nil and props.playerCount == nil then
		return nil
	end

	return React.createElement(View, {
		tag = "row align-y-center gap-medium size-full-0 auto-y",
		testId = "AssetCardGameStats",
		LayoutOrder = props.LayoutOrder,
	}, {
		Rating = if props.rating
			then React.createElement(GameStat, { icon = IconName.ThumbUp, text = props.rating, LayoutOrder = 1 })
			else nil,

		PlayerCount = if props.playerCount
			then React.createElement(GameStat, {
				icon = IconName.PersonPlay,
				text = props.playerCount,
				LayoutOrder = 2,
			})
			else nil,
	})
end

local function ActionButton(props)
	if props.label then
		return React.createElement(Button, {
			text = props.label,
			icon = props.icon,
			variant = props.variant or ButtonVariant.Standard,
			size = InputSize.Small,
			onActivated = props.onActivated,
			Selectable = props.isSelectable,
			testId = "AssetCardAction",
			LayoutOrder = props.LayoutOrder,
		})
	end
	if props.icon == nil then
		return nil
	end

	return React.createElement(IconButton, {
		icon = props.icon,
		isCircular = true,
		variant = ButtonVariant.Emphasis,
		size = InputSize.Medium,
		onActivated = props.onActivated,
		Selectable = props.isSelectable,
		testId = "AssetCardAction",
		LayoutOrder = props.LayoutOrder,
	})
end

local function AssetCardView(props)
	local tokens = useTokens()
	local width = useScaledValue(Constants.AssetCard.WIDTH)
	local size_500 = tokens.Size.Size_500
	local udim = UDim.new(0, size_500)
	local media = props.media
	local footer = props.footer
	local isReady = props.status == Status.Ready
	local isError = props.status == Status.Error
	local isSelectable = isReady and media.isSelectable

	local groupCornerRadii = getGroupCornerRadii(props.groupShape, size_500)

	local cornerRadii
	if footer then
		cornerRadii = {
			topLeft = groupCornerRadii.topLeft,
			topRight = groupCornerRadii.topRight,
			bottomLeft = 0,
			bottomRight = 0,
		}
	else
		cornerRadii = groupCornerRadii
	end

	return React.createElement(View, {
		tag = "col auto-y",
		testId = "AssetCardView",
		Size = UDim2.fromOffset(width, 0),
		backgroundStyle = tokens.Color.Shift.Shift_400,
		cornerRadius = groupCornerRadii,
		LayoutOrder = props.LayoutOrder,
	}, {
		Error = if isError then React.createElement(ErrorContent, { text = props.errorText }) else nil,
		Media = if not isError
			then React.createElement(Media, {
				image = if isReady then media.image else nil,
				isImageLoading = media.isLoading == true,
				aspectRatio = media.aspectRatio,
				isPictogram = media.isPictogram == true,
				pictogramScale = media.pictogramScale,
				imageScale = if FFlagAppChatGenericShareLinkPreview then media.imageScale else nil,
				overlayIcon = media.overlayIcon,
				onActivated = media.onActivated,
				isDisabled = not isReady,
				isSelectable = isSelectable,
				width = width,
				cornerRadii = cornerRadii,
				cursorRadius = udim,
				mediaRef = if isSelectable then props.mediaRef else nil,
				LayoutOrder = 1,
			})
			else nil,

		Footer = if not isError and footer
			then React.createElement(
				View,
				{
					tag = "row align-y-center gap-medium size-full-0 auto-y padding-medium",
					testId = "AssetCardFooter",
					LayoutOrder = 2,
				},
				{
					TextColumn = React.createElement(View, {
						tag = "col fill gap-xsmall auto-y",
						testId = "AssetCardFooterText",
						onActivated = footer.onActivated,
						isDisabled = not isReady,
						selection = { Selectable = false },
						cursor = { radius = udim },
						LayoutOrder = 1,
					}, {
						Title = React.createElement(Title, {
							text = footer.titleText,
							maxLines = footer.titleMaxLines or 1,
							isLoading = footer.isTitleLoading == true,
							LayoutOrder = 1,
						}),
						Subtitle = React.createElement(Subtitle, {
							text = footer.subtitleText,
							icon = footer.subtitleIcon,
							isLoading = footer.isSubtitleLoading == true,
							LayoutOrder = 2,
						}),
						GameStats = React.createElement(GameStats, {
							rating = if footer.gameStats then footer.gameStats.rating else nil,
							playerCount = if footer.gameStats then footer.gameStats.playerCount else nil,
							isLoading = footer.isGameStatsLoading == true,
							LayoutOrder = 3,
						}),
					}),
					Action = if isReady and footer.action
						then React.createElement(ActionButton, {
							label = footer.action.label,
							variant = footer.action.variant,
							icon = footer.action.icon,
							onActivated = footer.action.onActivated,
							isSelectable = footer.action.isSelectable,
							LayoutOrder = 2,
						})
						else nil,
				}
			)
			else nil,
	})
end

return React.memo(AssetCardView)