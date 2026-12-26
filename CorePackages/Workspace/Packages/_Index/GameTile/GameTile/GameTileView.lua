local GameTile = script:FindFirstAncestor("GameTile")

local parent = GameTile.Parent
local React = require(parent.React)
local Style = require(parent.Style)
local useDesignTokens = Style.useDesignTokens
local UIBlox = require(parent.UIBlox)

local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local LoadableImage = UIBlox.App.Loading.LoadableImage
local useCursor = UIBlox.App.SelectionCursor.useCursor

local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local RightAlignedButtonWrapper = require(GameTile.Footer.RightAlignedButtonWrapper)
local ZoomAnimatedFrame = require(GameTile.ZoomAnimatedFrame)
local GameTileViewConfig = require(GameTile.GameTileViewConfig)
local FFlagLuaAppContinueSortInstantPlay = require(parent.SharedFlags).FFlagLuaAppContinueSortInstantPlay
local FFlagLuaAppMigrateGameTileHoverFixes = require(parent.SharedFlags).FFlagLuaAppMigrateGameTileHoverFixes

local FFlagLuaAppHomePageFirstImageLoadObserver = require(parent.SharedFlags).FFlagLuaAppHomePageFirstImageLoadObserver

local function GameTileView(props)
	local designTokens = useDesignTokens()
	local numLinesForTitle = if props.isUnifiedGameTile then props.numLinesForTitle or 1 else nil
	local numLinesForMetadata = props.numLinesForMetadata or 1
	local textSizeOffset = props.textSizeOffset
	local tokens = useTokens()

	local elementSizes = GameTileViewConfig.getElementSizes(
		designTokens,
		textSizeOffset,
		if props.isUnifiedGameTile then numLinesForTitle else nil,
		if props.isUnifiedGameTile then tokens else nil,
		if props.isUnifiedGameTile then true else nil,
		numLinesForMetadata
	)

	local offset
	if tokens and props.isUnifiedGameTile then
		offset = tokens.Radius.Medium
	else
		offset = designTokens.Size.Size_200
	end
	local udim = UDim.new(0, offset)
	local selectionImageObject = useCursor(udim)

	local v
	if tokens and props.isUnifiedGameTile then
		v = tokens.Typography.TitleMedium
	else
		v = designTokens.Typography.TitleLarge
	end
	local fontSize = v.FontSize
	local emphasis
	if tokens and props.isUnifiedGameTile then
		emphasis = tokens.Color.Content.Emphasis
	else
		emphasis = designTokens.Color.Content.Emphasis
	end

	local size_100 = designTokens.Size.Size_100
	local offset2
	if props.isUnifiedGameTile then
		offset2 = props.hoverPadding or designTokens.Size.Size_300
	else
		offset2 = designTokens.Size.Size_300
	end
	local playButtonHeight = if props.hidePlayButton then 0 else elementSizes.playButtonHeight

	local xOffset
	if props.isUnifiedGameTile then
		xOffset = if props.isContained then props.containmentSidePadding or tokens.Padding.Medium else 0
	elseif props.isContained then
		xOffset = designTokens.Size.Size_300
	else
		xOffset = 0
	end

	local size_300
	if props.hidePlayButton or props.isContained and props.isUnifiedGameTile then
		size_300 = 0
	else
		size_300 = designTokens.Size.Size_300
	end

	local isHovered = props.isHovered

	local isUnifiedGameTile = FFlagLuaAppMigrateGameTileHoverFixes and isHovered and props.isUnifiedGameTile

	local udim_2 = UDim.new(
		1,
		-(if props.isUnifiedGameTile then xOffset else designTokens.Size.Size_300 + xOffset)
	)

	local size = props.Size or UDim2.fromScale(1, 1)
	if isHovered then
		size += UDim2.fromOffset(offset2 * 2, offset2 * 2)
	end

	local footerHeight = GameTileViewConfig.getFooterHeight(
		designTokens,
		props.isContained,
		props.footerMetadata == nil,
		props.title == nil,
		textSizeOffset,
		props.extraFooterSpace,
		numLinesForTitle,
		tokens,
		props.isUnifiedGameTile,
		props.numLinesForMetadata
	)

	local footerTopPadding = if props.title or props.footerMetadata then elementSizes.footerTopPadding else 0
	local paddingAboveMetadata = if props.title and props.footerMetadata then elementSizes.paddingAboveMetadata else 0
	local titleHeight = if props.title then elementSizes.titleHeight else 0

	local transparency
	if tokens and props.isUnifiedGameTile then
		transparency = isHovered and tokens.Color.Surface.Surface_100.Transparency or 1
	else
		transparency = isHovered and designTokens.Color.Surface.Surface_300.Transparency or 1
	end

	local color3
	if tokens and props.isUnifiedGameTile then
		color3 = tokens.Color.Surface.Surface_100.Color3
	else
		color3 = designTokens.Color.Surface.Surface_300.Color3
	end

	if props.backgroundStyle then
		transparency = isHovered and props.backgroundStyle.Transparency or 1
		color3 = props.backgroundStyle.Color3
	end

	local ref = React.useRef(false)

	local callback = React.useCallback(function(...)
		ref.current = false
		if props.onGuiStateChanged then
			props.onGuiStateChanged(...)
		end
	end, { props.onGuiStateChanged })

	local callback2 = React.useCallback(function()
		if props.onTouchLongPress and not props.isDisabled then
			local current = ref.current
			ref.current = true
			if current == false then
				props.onTouchLongPress()
			end
		end
	end, { props.onTouchLongPress, props.isDisabled })

	local callback3 = React.useCallback(function()
		if ref.current then
			ref.current = false
			return
		end

		if props.onActivated and not props.isDisabled then
			props.onActivated()
		end
	end, { props.onActivated, props.isDisabled })

	local callback4
	if FFlagLuaAppContinueSortInstantPlay then
		callback4 = React.useCallback(function()
			if ref.current then
				ref.current = false
				return
			end

			if props.onMetadataActivated and not props.isDisabled then
				props.onMetadataActivated()
			end
		end, { props.onMetadataActivated, props.isDisabled })
	end

	local hasOnMetadataActivated
	if FFlagLuaAppContinueSortInstantPlay then
		hasOnMetadataActivated = props.isTouchPreferredInput and props.onMetadataActivated ~= nil
	end

	return React.createElement(ZoomAnimatedFrame, {
		isZoomEnabled = isHovered,
		expansionOffsetX = size_100 * 2,
		expansionOffsetTop = size_100,
		expansionOffsetBottom = playButtonHeight
			+ size_300
			+ (props.hidePlayButton and 0 or size_100) / (props.imageAspectRatio or 1)
			+ size_100
			+ (if props.hideMetadata and props.footerMetadata then elementSizes.metadataHeight else 0),
		reducedMotion = props.reducedMotion,
	}, {
		HoverShadow = isHovered and React.createElement(ImageSetLabel, {
			Position = UDim2.new(0.5, 0, 0.5, 2),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Size = UDim2.new(1, offset2 + 18, 1, offset2 + 20),
			Image = Images["component_assets/dropshadow_56_8"],
			ImageColor3 = designTokens.Color.Common.Shadow.Color3,
			ImageTransparency = designTokens.Color.Common.Shadow.Transparency,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(35, 35, 37, 37),
			ZIndex = -1,
		}) or nil,

		GameTileContent = React.createElement("TextButton", {
			SelectionOrder = props.SelectionOrder,
			ref = props.forwardRef,
			Size = size,
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			SelectionImageObject = selectionImageObject,
			Active = not props.isDisabled,
			[React.Change.GuiState] = callback,
			[React.Event.Activated] = callback3,
			[React.Event.SelectionGained] = props.onSelectionGained,
			[React.Event.SelectionLost] = props.onSelectionLost,
			[React.Event.TouchLongPress] = callback2,
			ClipsDescendants = false,
			Text = "",
			BackgroundTransparency = transparency,
			BackgroundColor3 = color3,
			AutoButtonColor = false,
			Selectable = props.Selectable,
			[React.Tag] = "data-testid=--game-tile",
		}, {
			UIPadding = isHovered and React.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, offset2),
				PaddingTop = UDim.new(0, offset2),
				PaddingRight = UDim.new(0, offset2),
				PaddingBottom = UDim.new(0, offset2),
			}) or nil,
			UICorner = React.createElement("UICorner", {
				CornerRadius = if FFlagLuaAppMigrateGameTileHoverFixes and props.isUnifiedGameTile
					then udim
					else udim + UDim.new(0, offset2),
			}),
			UIListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			ThumbnailFrame = React.createElement("Frame", {
				[React.Tag] = FFlagLuaAppHomePageFirstImageLoadObserver and "observed-image" or nil,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, 0),
				LayoutOrder = 1,
				ZIndex = -1,
			}, {
				Thumbnail = if props.thumbnailComponent
					then props.thumbnailComponent
					else React.createElement(LoadableImage, {
						BackgroundTransparency = 1,
						Image = props.image,
						Size = UDim2.new(
							1,
							0,
							1,
							if props.isContained and not isUnifiedGameTile then offset else 0
						),

						cornerRadius = udim,
						showFailedStateWhenLoadingFailed = true,
						useShimmerAnimationWhileLoading = true,
						ZIndex = -2,
						ScaleType = if props.isContained and not isUnifiedGameTile then Enum.ScaleType.Tile else nil,

						TileSize =
							if props.isContained and not isUnifiedGameTile then UDim2.new(1, 0, 1, -offset) else nil,
					}),

				ContainedBackgroundTop = if props.isContained and not isUnifiedGameTile
					then React.createElement("Frame", {
						Size = UDim2.new(1, 0, 0, footerHeight - offset),
						Position = UDim2.new(0, 0, 1, 0),
						BackgroundTransparency = 0,
						ZIndex = -1,
						BackgroundColor3 = color3,
						BorderSizePixel = 0,
					})
					else nil,

				UIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
					AspectRatio = props.imageAspectRatio or 1,
				}),
				ThumbnailOverlay = props.thumbnailOverlay,
				OverflowMenu = props.overflowMenu,
			}),
			BottomContent = React.createElement(
				"Frame",
				{
					Size = UDim2.new(1, 0, 0, footerHeight),
					LayoutOrder = 2,
					BackgroundTransparency = if props.isContained then 0 else 1,
					BackgroundColor3 = color3,
					BorderSizePixel = 0,
					Active = if FFlagLuaAppContinueSortInstantPlay and hasOnMetadataActivated
						then not props.isDisabled
						else nil,

					[React.Change.GuiState] =
						if FFlagLuaAppContinueSortInstantPlay and hasOnMetadataActivated then callback else nil,

					[React.Event.TouchTap] =
						if FFlagLuaAppContinueSortInstantPlay and hasOnMetadataActivated then callback4 else nil,

					[React.Event.TouchLongPress] =
						if FFlagLuaAppContinueSortInstantPlay and hasOnMetadataActivated then callback2 else nil,
				},
				{
					UICorner =
						if props.isContained then React.createElement("UICorner", {
							CornerRadius = udim,
						}) else nil,

					TextWrapper = React.createElement(RightAlignedButtonWrapper, {
						Button = props.rightCornerButton,
						Padding = UDim.new(0, if props.isContained then 0 else designTokens.Size.Size_300),
						Content = React.createElement(React.Fragment, nil, {
							Title = props.title and React.createElement("TextLabel", {
								Position = UDim2.new(0, xOffset, 0, footerTopPadding),
								Size = UDim2.new(1, -2 * xOffset, 0, titleHeight),
								BackgroundTransparency = 1,
								Text = props.title,
								FontFace = normalizeFontFace(v.Font),
								TextSize = fontSize,
								TextTransparency = emphasis.Transparency,
								TextColor3 = emphasis.Color3,
								TextWrapped =
									if numLinesForTitle and props.isUnifiedGameTile then numLinesForTitle > 1 else false,

								TextTruncate = Enum.TextTruncate.SplitWord,
								TextXAlignment = Enum.TextXAlignment.Left,
								TextYAlignment = if props.isUnifiedGameTile
									then Enum.TextYAlignment.Top
									else Enum.TextYAlignment.Center,
								LayoutOrder = 3,
							}) or nil,
							Metadata = props.footerMetadata and React.createElement("Frame", {
								Position = UDim2.new(
									0,
									xOffset,
									0,
									titleHeight + footerTopPadding + paddingAboveMetadata
								),
								Size = UDim2.new(udim_2, UDim.new(0, elementSizes.metadataHeight)),
								ClipsDescendants = false,
								BackgroundTransparency = 1,
								LayoutOrder = 5,
							}, { MetadataContent = props.footerMetadata }),
							ExtraContent = props.extraFooterContent
								and props.extraFooterSpace
								and React.createElement("Frame", {
									Size = UDim2.new(1, -xOffset * 2, 0, props.extraFooterSpace),
									Position = UDim2.new(
										0,
										xOffset,
										0,
										titleHeight + footerTopPadding + paddingAboveMetadata
											+ elementSizes.metadataHeight
									),
									BackgroundTransparency = 1,
								}, { props.extraFooterContent }),
						}),
					}),
				}
			) or nil,

			PaddingAboveActionRow = isHovered and React.createElement("Frame", {
				LayoutOrder = 6,
				Size = UDim2.fromOffset(0, size_300),
				BackgroundTransparency = 1,
			}) or nil,
			ActionRow = isHovered and React.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, playButtonHeight),
				BackgroundTransparency = 1,
				LayoutOrder = 7,
			}, { Content = props.hoverActionRow }) or nil,
		}),
	})
end

return GameTileView