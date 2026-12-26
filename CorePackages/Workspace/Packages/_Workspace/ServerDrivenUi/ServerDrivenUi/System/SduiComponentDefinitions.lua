local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local t = require(parent.t)
local CollectionViews = require(parent.CollectionViews)
local CollectionViewTypes = CollectionViews.CollectionViewTypes
local CollectionItemSize = CollectionViewTypes.CollectionItemSize
local ItemHeightMode = require(ServerDrivenUi.Content.Collections.ItemHeightMode)

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiComponentType = SduiCoreSystem.SduiComponentType
local SduiParsers = SduiCoreSystem.SduiParsers
local getSduiComponentRegistry = SduiCoreSystem.getSduiComponentRegistry

local FFlagLuaAppRespectClipAncestorImpressions = require(parent.SharedFlags).FFlagLuaAppRespectClipAncestorImpressions

local parseCallbackProp_ = SduiParsers.parseCallbackProp_
local parseUiComponentProp_ = SduiParsers.parseUiComponentProp_
local parseLazyUiComponentProp_ = SduiParsers.parseLazyUiComponentProp_
local parseIntegerProp_ = SduiParsers.parseIntegerProp_
local parseNumberProp_ = SduiParsers.parseNumberProp_
local parseUDim2Prop_ = SduiParsers.parseUDim2Prop_
local parseUDimProp_ = SduiParsers.parseUDimProp_
local parseImageStringProp_ = SduiParsers.parseImageStringProp_
local parseVector2Prop_ = SduiParsers.parseVector2Prop_
local parseColor3Prop_ = SduiParsers.parseColor3Prop_
local parseBooleanProp_ = SduiParsers.parseBooleanProp_
local parseGradientProp_ = SduiParsers.parseGradientProp_
local parseIconProp_ = SduiParsers.parseIconProp_
local parseTypographyTokenProp_ = SduiParsers.parseTypographyTokenProp_
local parseColorTokenProp_ = SduiParsers.parseColorTokenProp_
local parseImageSetOrImageProp_ = SduiParsers.parseImageSetOrImageProp_
local parseStringProp_ = SduiParsers.parseStringProp_
local parseFocusNavActionsProp_ = SduiParsers.parseFocusNavActionsProp_

local getArrayMetatableParser = SduiParsers.getArrayMetatableParser
local getEngineEnumParser = SduiParsers.getEngineEnumParser
local getLuaTableEnumParser = SduiParsers.getLuaTableEnumParser
local FFlagSduiTileDisableLegacyHover = require(ServerDrivenUi.Flags).FFlagSduiTileDisableLegacyHover
local FFlagSduiEnableHeroUnitBottomRow = require(ServerDrivenUi.Flags).FFlagSduiEnableHeroUnitBottomRow
local FFlagSduiExperienceDetailsSocialProof = require(parent.SharedFlags).FFlagSduiExperienceDetailsSocialProof
local FFlagSduiChipAccessoryProps = require(parent.SharedFlags).FFlagSduiChipAccessoryProps
local FFlagLuaAppDismissUnlockUpsell = require(parent.SharedFlags).FFlagLuaAppDismissUnlockUpsell
local FFlagLuaAppSduiGameTileFeedback = require(parent.SharedFlags).FFlagLuaAppSduiGameTileFeedback
local FFlagMigrateSduiButton = require(parent.SharedFlags).FFlagMigrateSduiButton
local FFlagMigrateSduiChip = require(parent.SharedFlags).FFlagMigrateSduiChip
local FFlagSduiGameTileDirectAction = require(parent.SharedFlags).FFlagSduiGameTileDirectAction
local FFlagSduiOptionSelectorFeed = require(parent.SharedFlags).FFlagSduiOptionSelectorFeed
local FFlagSduiOptionSelectorCollection = require(parent.SharedFlags).FFlagSduiOptionSelectorCollection
local FFlagSduiCollectionGridPlaceholder = require(parent.SharedFlags).FFlagSduiCollectionGridPlaceholder

local FFlagSduiCollectionCarouselPlaceholderItem = require(parent.SharedFlags).FFlagSduiCollectionCarouselPlaceholderItem
local FFlagSduiCollectionGridRevealRows = require(parent.SharedFlags).FFlagSduiCollectionGridRevealRows
local FFlagSduiIndividualFeedItemSpacing = require(parent.SharedFlags).FFlagSduiIndividualFeedItemSpacing

local FFlagLuaAppSduiSearchAutocompleteSuggestionComponent = require(parent.SharedFlags).FFlagLuaAppSduiSearchAutocompleteSuggestionComponent
local FFlagLuaAppHeroUnitSecondaryLabelText = require(ServerDrivenUi.FFlagLuaAppHeroUnitSecondaryLabelText)
local FFlagLuaAppSduiFullBleedHero = require(parent.SharedFlags).FFlagLuaAppSduiFullBleedHero

local FFlagLuaAppSduiPersonalizedRecommendationsEntryPoint = require(parent.SharedFlags).FFlagLuaAppSduiPersonalizedRecommendationsEntryPoint

local v = {}

local v2 = if FFlagLuaAppSduiPersonalizedRecommendationsEntryPoint then { onActivated = parseCallbackProp_ } else nil

local SduiComponentDefinitions = {}
SduiComponentDefinitions.__index = SduiComponentDefinitions

function SduiComponentDefinitions.new()
	local iconOverrides = {
		anchorPoint = parseVector2Prop_,
		automaticSize = getEngineEnumParser(Enum.AutomaticSize),
		backgroundColor3 = parseColor3Prop_,
		backgroundTransparency = parseNumberProp_,
		layoutOrder = parseIntegerProp_,
		position = parseUDim2Prop_,
		size = parseUDim2Prop_,
		zIndex = parseNumberProp_,
	}

	local textOverrides = Cryo.Dictionary.union({
		richText = parseBooleanProp_,
		text = parseStringProp_,
		textTruncate = getEngineEnumParser(Enum.TextTruncate),
		textWrapped = parseBooleanProp_,
		textXAlignment = getEngineEnumParser(Enum.TextXAlignment),
		textYAlignment = getEngineEnumParser(Enum.TextYAlignment),
	}, iconOverrides)

	local layoutOverrides = {
		columnGap = parseNumberProp_,
		sideMargin = parseNumberProp_,
		numColumns = parseNumberProp_,
		fractionalItemAmount = parseNumberProp_,
		loadMoreThreshold = parseNumberProp_,
		verticalGap = parseNumberProp_,
	}

	local self = {
		_registeredComponents = {
			[SduiComponentType.AttributionRow] = {
				component = require(parent.SduiSharedContent).SduiAttributionRow,
				propParsers = {
					layoutOrder = parseIntegerProp_,
					position = parseUDim2Prop_,
					size = parseUDim2Prop_,
					onActivated = parseCallbackProp_,
					rightButtonContent = parseUiComponentProp_,
					title = parseStringProp_,
					titleFontStyle = parseTypographyTokenProp_,
					titleTextColor = parseColorTokenProp_,
					subtitle = parseStringProp_,
					subtitleFontStyle = parseTypographyTokenProp_,
					subtitleTextColor = parseColor3Prop_,
					subtitleIconName = getLuaTableEnumParser(Foundation.Enums.IconName, "string"),
					subtitleIconSize = getLuaTableEnumParser(Foundation.Enums.IconSize, "string"),
					subtitleIconStyle = parseColorTokenProp_,
					subtitleIconVariant = getLuaTableEnumParser(Foundation.Enums.IconVariant, "string"),
					subtitleBackgroundIconName = getLuaTableEnumParser(Foundation.Enums.IconName, "string"),
					subtitleBackgroundIconStyle = parseColorTokenProp_,
					subtitleOnActivated = parseCallbackProp_,
					caption = parseStringProp_,
					captionTextColor = parseColorTokenProp_,
					captionFontStyle = parseTypographyTokenProp_,
					textContainerSize = parseUDim2Prop_,
					image = parseImageStringProp_,
					imageSize = parseUDim2Prop_,
				},
				propInterface = {
					title = t.string,
					subtitle = t.string,
				},
			},
			[SduiComponentType.Button] = if FFlagMigrateSduiButton
				then nil
				else {
					component = require(parent.SduiFoundation).SduiButton,
					propParsers = {
						anchorPoint = parseVector2Prop_,
						cursorType = getLuaTableEnumParser(Foundation.Enums.CursorType, "string"),
						fillBehavior = getLuaTableEnumParser(Foundation.Enums.FillBehavior, "string"),
						icon = parseIconProp_,
						inputDelay = parseNumberProp_,
						isDisabled = parseBooleanProp_,
						isLoading = parseBooleanProp_,
						layoutOrder = parseIntegerProp_,
						onActivated = parseCallbackProp_,
						position = parseUDim2Prop_,
						selectable = parseBooleanProp_,
						size = getLuaTableEnumParser(Foundation.Enums.InputSize, "string"),
						tag = parseStringProp_,
						testId = parseStringProp_,
						text = parseStringProp_,
						variant = getLuaTableEnumParser(Foundation.Enums.ButtonVariant, "string"),
						visible = parseBooleanProp_,
						width = parseUDimProp_,
						zIndex = parseNumberProp_,
					},
				},
			[SduiComponentType.CollectionCarousel] = {
				component = require(ServerDrivenUi.Content.Collections.SduiCollectionCarousel),
				propParsers = {
					anchorPoint = parseVector2Prop_,
					position = parseUDim2Prop_,
					size = parseUDim2Prop_,
					collectionItemSize = getLuaTableEnumParser(CollectionItemSize, "string"),
					itemHeightFromWidth = parseUDimProp_,
					headerComponent = parseUiComponentProp_,
					itemHeightMode = getLuaTableEnumParser(ItemHeightMode, "string"),
					layoutOverrides = layoutOverrides,
					numColumnsOverride = parseNumberProp_,
					scrollingEnabledOverride = parseBooleanProp_,
					maxItemsToShow = parseNumberProp_,
					shouldUseFrameBoundsForImpressions = parseBooleanProp_,
					respectClipAncestors = if FFlagLuaAppRespectClipAncestorImpressions then parseBooleanProp_ else nil,
					backgroundMuralUrl = parseImageStringProp_,
					onScrollToEnd = parseCallbackProp_,
					scrollThresholdFromEnd = parseNumberProp_,
					itemTemplateKey = parseStringProp_,
					focusNavActionsComponent = parseUiComponentProp_,
					disableSelectionOrder = parseBooleanProp_,
					numItemsToRenderOffScreen = parseNumberProp_,
					items = getArrayMetatableParser(parseLazyUiComponentProp_),
					impressionEventName = parseStringProp_,
					skipItemImpressionsLog = parseBooleanProp_,
					enableHoverOverflow = parseBooleanProp_,
				},
			},
			[SduiComponentType.VariableItemWidthCarousel] = {
				component = require(ServerDrivenUi.Content.Collections.SduiVariableItemWidthCarousel),
			},
			[SduiComponentType.CollectionGridPlaceholder] = if FFlagSduiCollectionGridPlaceholder
				then {
					component = require(ServerDrivenUi.Content.Collections.SduiCollectionGridPlaceholder),
				}
				else nil,

			[SduiComponentType.CollectionCarouselPlaceholder] = {
				component = require(ServerDrivenUi.Content.Collections.SduiCollectionCarouselPlaceholder),
			},
			[SduiComponentType.PlaceholderTile] = if FFlagSduiCollectionCarouselPlaceholderItem
				then { component = require(parent.SduiSharedContent).SduiPlaceholderTile }
				else nil,

			[SduiComponentType.OptionSelectorCollection] = if FFlagSduiOptionSelectorCollection
				then {
					component = require(ServerDrivenUi.Content.Collections.SduiOptionSelectorCollection),
				}
				else nil,

			[SduiComponentType.OptionSelectorRow] = if FFlagSduiOptionSelectorFeed
				then {
					component = require(ServerDrivenUi.Content.Collections.SduiOptionSelectorRow),
				}
				else nil,

			[SduiComponentType.OptionSelectorFeed] = if FFlagSduiOptionSelectorFeed
				then {
					component = require(ServerDrivenUi.Content.Collections.SduiOptionSelectorFeed),
				}
				else nil,

			[SduiComponentType.CollectionGrid] = {
				component = require(ServerDrivenUi.Content.Collections.SduiCollectionGrid),
				propParsers = {
					anchorPoint = parseVector2Prop_,
					position = parseUDim2Prop_,
					size = parseUDim2Prop_,
					bufferRowsBelowScreen = parseNumberProp_,
					bufferRowsAboveScreen = parseNumberProp_,
					collectionItemSize = getLuaTableEnumParser(CollectionItemSize, "string"),
					disableRelativeGap = parseBooleanProp_,
					focusNavActionsComponent = parseUiComponentProp_,
					headerComponent = parseUiComponentProp_,
					itemHeightFromWidth = parseUDimProp_,
					itemTemplateKey = parseStringProp_,
					layoutOverrides = layoutOverrides,
					maxNumRows = parseNumberProp_,
					shouldUseFrameBoundsForImpressions = parseBooleanProp_,
					disableSelectionOrder = parseBooleanProp_,
					items = getArrayMetatableParser(parseLazyUiComponentProp_),
					thresholdRowsFromBottom = parseNumberProp_,
					onReachedThresholdFromEnd = parseCallbackProp_,
					impressionEventName = parseStringProp_,
					skipItemImpressionsLog = parseBooleanProp_,
				},
				propInterface = { itemHeightFromWidth = t.UDim },
			},
			[SduiComponentType.RevealRowsButtonWithDivider] = if FFlagSduiCollectionGridRevealRows
				then {
					component = require(ServerDrivenUi.Content.Collections.SduiRevealRowsButtonWithDivider),
				}
				else nil,

			[SduiComponentType.Dialog] = {
				component = require(ServerDrivenUi.Content.SduiDialog),
				propParsers = {
					size = getLuaTableEnumParser(Foundation.Enums.DialogSize, "string"),
					image = parseStringProp_,
					imageAspectRatio = parseNumberProp_,
					titleText = parseStringProp_,
					bodyText = parseStringProp_,
					bodyComponent = parseUiComponentProp_,
					actionsLabel = parseStringProp_,
					actionsOrientation = getLuaTableEnumParser(Foundation.Enums.Orientation, "string"),
					primaryButtonAction = parseCallbackProp_,
					primaryButtonText = parseStringProp_,
					primaryButtonIcon = parseIconProp_,
					primaryButtonInputDelay = parseNumberProp_,
					primaryButtonSideEffectAction = parseCallbackProp_,
					secondaryButtonAction = parseCallbackProp_,
					secondaryButtonText = parseStringProp_,
					secondaryButtonIcon = parseIconProp_,
					secondaryButtonInputDelay = parseNumberProp_,
					secondaryButtonSideEffectAction = parseCallbackProp_,
					onClose = parseCallbackProp_,
					disablePortal = parseBooleanProp_,
					hasBackdrop = parseBooleanProp_,
				},
			},
			[SduiComponentType.Divider] = {
				component = require(ServerDrivenUi.Content.SduiDivider),
				propParsers = {
					anchorPoint = parseVector2Prop_,
					backgroundColor3 = parseColor3Prop_,
					position = parseUDim2Prop_,
					size = parseUDim2Prop_,
				},
			},
			[SduiComponentType.FocusNavActions] = {
				component = require(ServerDrivenUi.FocusNavigation.SduiFocusNavActions),
				propParsers = { focusNavActions = parseFocusNavActionsProp_ },
				propInterface = { focusNavActions = t.table },
			},
			[SduiComponentType.Fragment] = { component = React.Fragment },
			[SduiComponentType.FullBleedHero] = if FFlagLuaAppSduiFullBleedHero
				then {
					component = require(ServerDrivenUi.Content.SduiFullBleedHero),
				}
				else nil,

			[SduiComponentType.GameTileActiveFriendsFooter] = {
				component = require(ServerDrivenUi.Content.SduiGameTileActiveFriendsFooter),
				propParsers = {
					anchorPoint = parseVector2Prop_,
					automaticSize = getEngineEnumParser(Enum.AutomaticSize),
					backgroundColor3 = parseColor3Prop_,
					layoutOrder = parseIntegerProp_,
					position = parseUDim2Prop_,
					size = parseUDim2Prop_,
					zIndex = parseNumberProp_,
					universeId = parseStringProp_,
					iconWidth = parseNumberProp_,
					maxAvatars = parseNumberProp_,
					onActivated = parseCallbackProp_,
				},
				propInterface = { universeId = t.union(t.string, t.number) },
			},
			[SduiComponentType.HeroUnit] = {
				component = require(ServerDrivenUi.Content.SduiHeroUnit),
				propParsers = {
					backgroundComponent = parseUiComponentProp_,
					bottomRowComponent = parseUiComponentProp_,
					ctaButtonComponent = parseUiComponentProp_,
					gradient = parseGradientProp_,
					headerComponent = parseUiComponentProp_,
					onActivated = parseCallbackProp_,
					overlayComponent = parseUiComponentProp_,
					backgroundImage = parseImageStringProp_,
					foregroundImage = parseImageStringProp_,
					titleImage = parseImageStringProp_,
				},
			},
			[SduiComponentType.HoldToPlay] = {
				component = require(ServerDrivenUi.FocusNavigation.SduiHoldToPlay),
				propParsers = {
					universeId = parseStringProp_,
					placeId = parseStringProp_,
				},
				propInterface = { universeId = t.union(t.string, t.number) },
			},
			[SduiComponentType.Image] = {
				component = require(parent.SduiSharedContent).SduiImage,
				propParsers = {
					anchorPoint = parseVector2Prop_,
					aspectRatio = parseNumberProp_,
					automaticSize = getEngineEnumParser(Enum.AutomaticSize),
					backgroundStyle = parseColorTokenProp_,
					clipsDescendants = parseBooleanProp_,
					cornerRadius = parseUDimProp_,
					cursorType = getLuaTableEnumParser(Foundation.Enums.CursorType, "string"),
					image = parseImageStringProp_,
					imageStyle = parseColorTokenProp_,
					layoutOrder = parseIntegerProp_,
					onActivated = parseCallbackProp_,
					position = parseUDim2Prop_,
					resampleMode = getEngineEnumParser(Enum.ResamplerMode),
					scaleType = getEngineEnumParser(Enum.ScaleType),
					size = parseUDim2Prop_,
					sizeConstraint = getEngineEnumParser(Enum.SizeConstraint),
					tag = parseStringProp_,
					tileSize = parseUDim2Prop_,
					visible = parseBooleanProp_,
					zIndex = parseNumberProp_,
				},
			},
			[SduiComponentType.SingleItemCollection] = {
				component = require(ServerDrivenUi.Content.SduiSingleItemCollection),
				propParsers = {
					anchorPoint = parseVector2Prop_,
					automaticSize = getEngineEnumParser(Enum.AutomaticSize),
					position = parseUDim2Prop_,
					size = parseUDim2Prop_,
					item = parseLazyUiComponentProp_,
					impressionEventName = parseStringProp_,
					skipItemImpressionsLog = parseBooleanProp_,
				},
			},
			[SduiComponentType.PlayButton] = {
				component = require(parent.SduiSharedContent).SduiPlayButton,
				propParsers = {
					anchorPoint = parseVector2Prop_,
					layoutOrder = parseIntegerProp_,
					position = parseUDim2Prop_,
					tag = parseStringProp_,
					width = parseUDimProp_,
					onActivatedEffect = parseCallbackProp_,
				},
				propInterface = { universeId = t.union(t.string, t.number) },
			},
			[SduiComponentType.SectionHeader] = {
				component = require(ServerDrivenUi.Content.SduiSectionHeader),
				propParsers = {
					anchorPoint = parseVector2Prop_,
					automaticSize = getEngineEnumParser(Enum.AutomaticSize),
					layoutOrder = parseIntegerProp_,
					position = parseUDim2Prop_,
					size = parseUDim2Prop_,
					zIndex = parseNumberProp_,
					iconComponent = parseUiComponentProp_,
					rightComponent =
						if FFlagLuaAppSduiPersonalizedRecommendationsEntryPoint then parseUiComponentProp_ else nil,

					infoText = parseStringProp_,
					onTitleActivated = parseCallbackProp_,
					onSubtitleActivated = parseCallbackProp_,
					onInfoIconActivated = parseCallbackProp_,
					subtitleColor = parseColor3Prop_,
					subtitleComponent = parseUiComponentProp_,
					subtitleIcon = parseIconProp_,
					subtitleIconWidth = parseNumberProp_,
					subtitleFontStyle = parseTypographyTokenProp_,
					subtitleGap = parseNumberProp_,
					subtitleText = parseStringProp_,
					titleColor = parseColor3Prop_,
					titleComponent = parseUiComponentProp_,
					titleGap = parseNumberProp_,
					titleIcon = parseIconProp_,
					titleIconWidth = parseNumberProp_,
					titleFontStyle = parseTypographyTokenProp_,
					titleText = parseStringProp_,
					verticalGap = parseNumberProp_,
					allowInteractionForDirectionalInput = parseBooleanProp_,
				},
			},
			[SduiComponentType.SearchAutocompleteSuggestion] = if FFlagLuaAppSduiSearchAutocompleteSuggestionComponent
				then {
					component = require(ServerDrivenUi.Content.SduiSearchAutocompleteSuggestion),
					propInterface = {
						title = t.string,
						isRich = t.optional(t.boolean),
					},
				}
				else nil,

			[SduiComponentType.SeeAllTile] = {
				component = require(parent.GameCollections).SeeAllTile,
				propParsers = {
					layoutOrder = parseNumberProp_,
					size = parseUDim2Prop_,
					onActivated = parseCallbackProp_,
					icon = parseIconProp_,
					title = parseStringProp_,
				},
			},
			[SduiComponentType.SlotOverlay] = {
				component = require(ServerDrivenUi.Content.SduiSlotOverlay),
				propParsers = {
					anchorPoint = parseVector2Prop_,
					automaticSize = getEngineEnumParser(Enum.AutomaticSize),
					layoutOrder = parseIntegerProp_,
					position = parseUDim2Prop_,
					size = parseUDim2Prop_,
					zIndex = parseNumberProp_,
					topLeftSlot = parseUiComponentProp_,
					topMiddleSlot = parseUiComponentProp_,
					topRightSlot = parseUiComponentProp_,
					centerLeftSlot = parseUiComponentProp_,
					centerMiddleSlot = parseUiComponentProp_,
					centerRightSlot = parseUiComponentProp_,
					bottomLeftSlot = parseUiComponentProp_,
					bottomMiddleSlot = parseUiComponentProp_,
					bottomRightSlot = parseUiComponentProp_,
					padding = parseNumberProp_,
				},
			},
			[SduiComponentType.Text] = {
				component = require(parent.SduiSharedContent).SduiText,
				propParsers = {
					anchorPoint = parseVector2Prop_,
					aspectRatio = parseNumberProp_,
					automaticSize = getEngineEnumParser(Enum.AutomaticSize),
					backgroundStyle = parseColorTokenProp_,
					children = parseUiComponentProp_,
					cornerRadius = parseUDimProp_,
					cursorType = getLuaTableEnumParser(Foundation.Enums.CursorType, "string"),
					fontStyle = parseTypographyTokenProp_,
					isDisabled = parseBooleanProp_,
					layoutOrder = parseIntegerProp_,
					onActivated = parseCallbackProp_,
					onSecondaryActivated = parseCallbackProp_,
					padding = parseNumberProp_,
					position = parseUDim2Prop_,
					richText = parseBooleanProp_,
					rotation = parseNumberProp_,
					scale = parseNumberProp_,
					selectable = parseBooleanProp_,
					size = parseUDim2Prop_,
					sizeConstraint = getEngineEnumParser(Enum.SizeConstraint),
					tag = parseStringProp_,
					testId = parseStringProp_,
					text = parseStringProp_,
					textStyle = parseColorTokenProp_,
					textTruncate = getEngineEnumParser(Enum.TextTruncate),
					textWrapped = parseBooleanProp_,
					textXAlignment = getEngineEnumParser(Enum.TextXAlignment),
					textYAlignment = getEngineEnumParser(Enum.TextYAlignment),
					visible = parseBooleanProp_,
					zIndex = parseNumberProp_,
				},
			},
			[SduiComponentType.TextIconRow] = {
				component = require(ServerDrivenUi.Content.SduiTextIconRow),
				propParsers = {
					anchorPoint = parseVector2Prop_,
					automaticSize = getEngineEnumParser(Enum.AutomaticSize),
					layoutOrder = parseIntegerProp_,
					position = parseUDim2Prop_,
					selectable = parseBooleanProp_,
					size = parseUDim2Prop_,
					zIndex = parseNumberProp_,
					iconFirst = parseBooleanProp_,
					onActivated = parseCallbackProp_,
					text = parseStringProp_,
					textColor = parseColor3Prop_,
					fontStyle = parseTypographyTokenProp_,
					gap = parseNumberProp_,
					icon = parseIconProp_,
					iconWidth = parseNumberProp_,
					iconColor = parseColor3Prop_,
					textOverrides = textOverrides,
					iconOverrides = iconOverrides,
					textFlexMode = getEngineEnumParser(Enum.UIFlexMode),
					backgroundStyle = parseColorTokenProp_,
					cornerRadius = parseUDimProp_,
				},
			},
			[SduiComponentType.TextPill] = {
				component = require(ServerDrivenUi.Content.SduiTextPill),
				propParsers = {
					anchorPoint = parseVector2Prop_,
					backgroundColor3 = parseColor3Prop_,
					position = parseUDim2Prop_,
					size = parseUDim2Prop_,
					textColor3 = parseColor3Prop_,
					fontStyle = parseTypographyTokenProp_,
				},
			},
			[SduiComponentType.Tile] = {
				component = require(ServerDrivenUi.Content.SduiTile),
				propParsers = {
					anchorPoint = parseVector2Prop_,
					automaticSize = getEngineEnumParser(Enum.AutomaticSize),
					backgroundColor3 = parseColor3Prop_,
					layoutOrder = parseNumberProp_,
					position = parseUDim2Prop_,
					selectionOrder = parseNumberProp_,
					size = parseUDim2Prop_,
					zIndex = parseNumberProp_,
					backgroundImage = parseImageSetOrImageProp_,
					backgroundImageComponent = parseUiComponentProp_,
					backgroundStyle = parseColorTokenProp_,
					containmentPadding = parseNumberProp_,
					cornerRadius = parseNumberProp_,
					ctaButtonComponent = parseUiComponentProp_,
					footerComponent = parseUiComponentProp_,
					image = parseImageStringProp_,
					imageAspectRatio = parseNumberProp_,
					imageComponent = parseUiComponentProp_,
					isContained = parseBooleanProp_,
					onActivated = parseCallbackProp_,
					thumbnailBackgroundStyle = parseColorTokenProp_,
					thumbnailOverlayComponent = parseUiComponentProp_,
					titleComponent = parseUiComponentProp_,
					titleFont = parseTypographyTokenProp_,
					titleLines = parseIntegerProp_,
					titleText = parseStringProp_,
					enableLegacyHoverState = if FFlagSduiTileDisableLegacyHover then nil else parseBooleanProp_,
					focusNavActionsComponent = parseUiComponentProp_,
					bottomButtonComponent = parseUiComponentProp_,
					bottomButtonGap = parseNumberProp_,
					holdActionConfig = {
						onHoldCompleted = parseCallbackProp_,
						focusNavigationEventName = parseStringProp_,
						keyCode = getEngineEnumParser(Enum.KeyCode),
					},
				},
			},
			[SduiComponentType.TileFooter] = {
				component = require(ServerDrivenUi.Content.SduiTileFooter),
				propParsers = {
					anchorPoint = parseVector2Prop_,
					automaticSize = getEngineEnumParser(Enum.AutomaticSize),
					layoutOrder = parseIntegerProp_,
					position = parseUDim2Prop_,
					selectable = parseBooleanProp_,
					size = parseUDim2Prop_,
					zIndex = parseNumberProp_,
					sectionGap = parseNumberProp_,
					textIconGap = parseNumberProp_,
					fontStyle = parseTypographyTokenProp_,
					iconColor = parseColor3Prop_,
					iconWidth = parseNumberProp_,
					leftIcon = parseIconProp_,
					leftIconComponent = parseUiComponentProp_,
					leftText = parseStringProp_,
					leftTextFlexMode = getEngineEnumParser(Enum.UIFlexMode),
					onActivated = parseCallbackProp_,
					rightIcon = parseIconProp_,
					rightIconComponent = parseUiComponentProp_,
					rightText = parseStringProp_,
					rightTextFlexMode = getEngineEnumParser(Enum.UIFlexMode),
					textColor = parseColor3Prop_,
				},
			},
			[SduiComponentType.View] = {
				component = require(parent.SduiSharedContent).SduiView,
				propParsers = {
					anchorPoint = parseVector2Prop_,
					aspectRatio = parseNumberProp_,
					automaticSize = getEngineEnumParser(Enum.AutomaticSize),
					backgroundStyle = parseColorTokenProp_,
					children = parseUiComponentProp_,
					clipsDescendants = parseBooleanProp_,
					cornerRadius = parseUDimProp_,
					cursorType = getLuaTableEnumParser(Foundation.Enums.CursorType, "string"),
					groupTransparency = parseNumberProp_,
					isDisabled = parseBooleanProp_,
					layoutOrder = parseIntegerProp_,
					onActivated = parseCallbackProp_,
					onSecondaryActivated = parseCallbackProp_,
					padding = parseNumberProp_,
					position = parseUDim2Prop_,
					rotation = parseNumberProp_,
					scale = parseNumberProp_,
					selectable = parseBooleanProp_,
					selectionGroup = parseBooleanProp_,
					size = parseUDim2Prop_,
					sizeConstraint = getEngineEnumParser(Enum.SizeConstraint),
					tag = parseStringProp_,
					testId = parseStringProp_,
					visible = parseBooleanProp_,
					zIndex = parseNumberProp_,
				},
			},
		},
	}

	self._registeredComponents[SduiComponentType.CountdownTextIconRow] = {
		component = require(ServerDrivenUi.Content.SduiCountdownTextIconRow),
		propParsers = Cryo.Dictionary.join(self._registeredComponents[SduiComponentType.TextIconRow], {
			endTimestamp = parseNumberProp_,
			formatStringHoursMinutes = parseStringProp_,
			defaultString = parseStringProp_,
		}),
	}
	self._registeredComponents[SduiComponentType.GameTile] = {
		component = require(ServerDrivenUi.Content.SduiGameTile),
		propParsers = Cryo.Dictionary.join(self._registeredComponents[SduiComponentType.Tile].propParsers, {
			universeId = parseStringProp_,
			placeId = parseStringProp_,
			collectionId = if FFlagLuaAppSduiGameTileFeedback then parseStringProp_ else nil,
			hiddenStateComponent = if FFlagLuaAppSduiGameTileFeedback then parseLazyUiComponentProp_ else nil,
			overflowMenuComponent = if FFlagLuaAppSduiGameTileFeedback then parseLazyUiComponentProp_ else nil,
			directActionComponent = if FFlagSduiGameTileDirectAction then parseLazyUiComponentProp_ else nil,
			disableHoldToPlay = parseBooleanProp_,
			ratingText = parseStringProp_,
			playerCount = parseNumberProp_,
		}),
		propInterface = {
			universeId = t.union(t.string, t.number),
			placeId = t.union(t.string, t.number),
		},
	}

	if FFlagLuaAppSduiGameTileFeedback then
		self._registeredComponents[SduiComponentType.GameTileHiddenState] = {
			component = require(ServerDrivenUi.Content.SduiGameTileHiddenState),
		}
	end

	if FFlagSduiEnableHeroUnitBottomRow then
		self._registeredComponents[SduiComponentType.HeroUnitBottomRow] = {
			component = require(ServerDrivenUi.Content.SduiHeroUnitBottomRow),
			propParsers = {
				layoutOrder = parseIntegerProp_,
				position = parseUDim2Prop_,
				zIndex = parseNumberProp_,
				ctaButton = parseUiComponentProp_,
				labelText = parseStringProp_,
				secondaryLabelText = if FFlagLuaAppHeroUnitSecondaryLabelText then parseStringProp_ else nil,
				rightLabelContent = parseUiComponentProp_,
			},
		}
	end

	local registeredComponents = self._registeredComponents
	local chip = SduiComponentType.Chip
	local registeredComponent

	if FFlagMigrateSduiChip then
		registeredComponent = nil
	else
		registeredComponent = {
			component = require(parent.SduiFoundation).SduiChip,
			propParsers = {
				anchorPoint = parseVector2Prop_,
				layoutOrder = parseIntegerProp_,
				position = parseUDim2Prop_,
				text = parseStringProp_,
				leadingIconName = parseStringProp_,
				leadingIconVariant = getLuaTableEnumParser(Foundation.Enums.IconVariant, "string"),
				leadingIsCircular = parseBooleanProp_,
				leadingOnActivated = parseCallbackProp_,
				trailingIconName = parseStringProp_,
				trailingIconVariant = getLuaTableEnumParser(Foundation.Enums.IconVariant, "string"),
				trailingIsCircular = parseBooleanProp_,
				trailingOnActivated = parseCallbackProp_,
				onActivated = parseCallbackProp_,
				isChecked = parseBooleanProp_,
				size = getLuaTableEnumParser(Foundation.Enums.ChipSize, "string"),
			},
			propInterface = if FFlagSduiChipAccessoryProps
				then {
					leading = t.optional(t.table),
					trailing = t.optional(t.table),
				}
				else nil,
		}
	end

	registeredComponents[chip] = registeredComponent

	self._registeredComponents[SduiComponentType.DualActionChip] = {
		component = require(parent.SduiSharedContent).SduiDualActionChip,
		propParsers = {
			anchorPoint = parseVector2Prop_,
			layoutOrder = parseIntegerProp_,
			position = parseUDim2Prop_,
			text = parseStringProp_,
			leadingIconName = parseStringProp_,
			leadingIconVariant = getLuaTableEnumParser(Foundation.Enums.IconVariant, "string"),
			leadingOnActivated = parseCallbackProp_,
			trailingIconName = parseStringProp_,
			trailingIconVariant = getLuaTableEnumParser(Foundation.Enums.IconVariant, "string"),
			trailingOnActivated = parseCallbackProp_,
		},
	}
	self._registeredComponents[SduiComponentType.AssociatedItemsRow] = {
		component = require(ServerDrivenUi.Content.SduiAssociatedItemsRow),
		propParsers = {
			layoutOrder = parseIntegerProp_,
			items = getArrayMetatableParser(parseLazyUiComponentProp_),
			footerComponent = parseUiComponentProp_,
		},
	}

	self._registeredComponents[SduiComponentType.ExperienceAssociatedItemsRow] = {
		component = require(ServerDrivenUi.Content.ExperienceDetails.ExperienceAssociatedItemsRow),
		propParsers = {
			layoutOrder = parseIntegerProp_,
			items = getArrayMetatableParser(parseLazyUiComponentProp_),
			universeId = parseStringProp_,
		},
		propInterface = { universeId = t.string },
	}
	self._registeredComponents[SduiComponentType.ExperienceDetailsVoteChip] = {
		component = require(ServerDrivenUi.Content.ExperienceDetails.ExperienceDetailsVoteChip),
		propParsers = {
			layoutOrder = parseIntegerProp_,
			universeId = parseStringProp_,
		},
		propInterface = { universeId = t.string },
	}
	self._registeredComponents[SduiComponentType.ExperienceDetailsFavoriteChip] = {
		component = require(ServerDrivenUi.Content.ExperienceDetails.ExperienceDetailsFavoriteChip),
		propParsers = {
			layoutOrder = parseIntegerProp_,
			universeId = parseStringProp_,
		},
		propInterface = { universeId = t.string },
	}
	self._registeredComponents[SduiComponentType.ExperienceDetailsNotifyChip] = {
		component = require(ServerDrivenUi.Content.ExperienceDetails.ExperienceDetailsNotifyChip),
		propParsers = {
			layoutOrder = parseIntegerProp_,
			universeId = parseStringProp_,
		},
		propInterface = { universeId = t.string },
	}
	self._registeredComponents[SduiComponentType.ExperienceDetailsActiveChip] = {
		component = require(ServerDrivenUi.Content.ExperienceDetails.ExperienceDetailsActiveChip),
		propParsers = {
			layoutOrder = parseIntegerProp_,
			universeId = parseStringProp_,
		},
		propInterface = { universeId = t.string },
	}
	self._registeredComponents[SduiComponentType.ExperienceDetailsShareChip] = {
		component = require(ServerDrivenUi.Content.ExperienceDetails.ExperienceDetailsShareChip),
		propParsers = {
			layoutOrder = parseIntegerProp_,
			universeId = parseStringProp_,
		},
		propInterface = { universeId = t.string },
	}
	self._registeredComponents[SduiComponentType.ExperienceDetailsReportChip] = {
		component = require(ServerDrivenUi.Content.ExperienceDetails.ExperienceDetailsReportChip),
		propParsers = {
			layoutOrder = parseIntegerProp_,
			universeId = parseStringProp_,
		},
		propInterface = { universeId = t.string },
	}

	if FFlagSduiExperienceDetailsSocialProof then
		self._registeredComponents[SduiComponentType.ExperienceDetailsConnectionsPlayedChip] = {
			component = require(ServerDrivenUi.Content.ExperienceDetails.ExperienceDetailsConnectionsPlayedChip),
			propParsers = {
				layoutOrder = parseIntegerProp_,
				universeId = parseStringProp_,
			},
			propInterface = { universeId = t.string },
		}
		self._registeredComponents[SduiComponentType.ExperienceDetailsConnectionsPlayedTextRow] = {
			component = require(ServerDrivenUi.Content.ExperienceDetails.ExperienceDetailsConnectionsPlayedTextRow),
			propParsers = {
				layoutOrder = parseIntegerProp_,
				universeId = parseStringProp_,
				name = parseStringProp_,
			},
			propInterface = {
				universeId = t.string,
				name = t.optional(t.string),
			},
		}
	end

	self._registeredComponents[SduiComponentType.VerticalFeed] = {
		component = require(parent.SduiSharedContent).SduiVerticalFeed,
		propParsers = {
			layoutOrder = parseIntegerProp_,
			feedItems = getArrayMetatableParser(parseLazyUiComponentProp_),
			gapBetweenFeedItems = parseNumberProp_,
			gapAfterFirstFeedItem = if FFlagSduiIndividualFeedItemSpacing then parseNumberProp_ else nil,
			thresholdFromEnd = parseNumberProp_,
			onScrollToEnd = parseCallbackProp_,
			onRefresh = parseCallbackProp_,
			stickyItems = getArrayMetatableParser(parseUiComponentProp_),
			gapAfterStickyItems = parseIntegerProp_,
			gapBetweenStickyItems = parseIntegerProp_,
			stickyPaddingTop = parseIntegerProp_,
			stickyPaddingBottom = parseIntegerProp_,
			stickyBackgroundStyle = parseColorTokenProp_,
			stickyContentTag = parseStringProp_,
			backgroundStyle = parseColorTokenProp_,
		},
	}

	self._registeredComponents[SduiComponentType.BadgeTile] = {
		component = require(ServerDrivenUi.Content.SduiBadgeTile),
		propParsers = Cryo.Dictionary.join(self._registeredComponents[SduiComponentType.Tile].propParsers, {
			imageCornerRadius = parseNumberProp_,
			imagePadding = parseNumberProp_,
		}),
	}
	self._registeredComponents[SduiComponentType.Badge] = {
		component = require(parent.SduiSharedContent).SduiBadge,
		propParsers = {
			anchorPoint = parseVector2Prop_,
			layoutOrder = parseIntegerProp_,
			position = parseUDim2Prop_,
			visible = parseBooleanProp_,
			zIndex = parseNumberProp_,
			text = parseStringProp_,
			icon = parseStringProp_,
			variant = getLuaTableEnumParser(Foundation.Enums.BadgeVariant, "string"),
		},
	}

	self._registeredComponents[SduiComponentType.SongTile] = {
		component = require(ServerDrivenUi.Content.SduiSongTile),
	}
	self._registeredComponents[SduiComponentType.InfoTable] = {
		component = require(parent.SduiSharedContent).SduiInfoTable,
		propParsers = {
			layoutOrder = parseIntegerProp_,
			gridTag = parseStringProp_,
			items = getArrayMetatableParser(parseLazyUiComponentProp_),
			numColumns = parseIntegerProp_,
			tag = parseStringProp_,
		},
		propInterface = { items = t.array(t.table) },
	}
	self._registeredComponents[SduiComponentType.InfoTableCell] = {
		component = require(parent.AppBlox).InfoTableCell,
		propParsers = {
			labelComponent = parseUiComponentProp_,
			isLastInSingleColumn = parseBooleanProp_,
			numColumns = parseIntegerProp_,
			onActivated = parseCallbackProp_,
			valueComponent = parseUiComponentProp_,
		},
		propInterface = {
			labelComponent = t.table,
			valueComponent = t.table,
			isLastInSingleColumn = t.optional(t.boolean),
		},
	}
	self._registeredComponents[SduiComponentType.ExpandableText] = {
		component = require(parent.SduiSharedContent).SduiExpandableText,
		propParsers = {
			layoutOrder = parseIntegerProp_,
			text = parseStringProp_,
			compactNumberOfLines = parseIntegerProp_,
			fontStyle = parseTypographyTokenProp_,
			textStyle = parseColorTokenProp_,
			pressedTextStyle = parseColorTokenProp_,
			expandedInitially = parseBooleanProp_,
			avoidBlankLineClip = parseBooleanProp_,
			onExpandChanged = parseCallbackProp_,
			headerComponent = parseUiComponentProp_,
		},
		propInterface = { text = t.string },
	}
	self._registeredComponents[SduiComponentType.OverflowMenu] = {
		component = require(parent.SduiSharedContent).SduiOverflowMenu,
		propParsers = {
			anchorPoint = parseVector2Prop_,
			layoutOrder = parseIntegerProp_,
			position = parseUDim2Prop_,
			zIndex = parseNumberProp_,
			buttonVariant = getLuaTableEnumParser(Foundation.Enums.ButtonVariant, "string"),
			buttonSize = getLuaTableEnumParser(Foundation.Enums.InputSize, "string"),
			buttonIcon = getLuaTableEnumParser(Foundation.Enums.IconName, "string"),
			buttonIconBackgroundStyle = parseColorTokenProp_,
			menuItemSize = getLuaTableEnumParser(Foundation.Enums.InputSize, "string"),
			popoverAlign = getLuaTableEnumParser(Foundation.Enums.PopoverAlign, "string"),
			popoverSide = getLuaTableEnumParser(Foundation.Enums.PopoverSide, "string"),
			menuWidth = parseUDimProp_,
			items = if FFlagLuaAppSduiPersonalizedRecommendationsEntryPoint then getArrayMetatableParser(v2) else nil,
		},

		propInterface = { items = t.table },
	}

	if FFlagLuaAppDismissUnlockUpsell then
		self._registeredComponents[SduiComponentType.AgeCheckUpsellRow] = {
			component = require(ServerDrivenUi.Content.SduiAgeCheckUpsellRow),
			propParsers = {
				leading = parseUiComponentProp_,
				content = parseUiComponentProp_,
				trailing = parseUiComponentProp_,
				onActivated = parseCallbackProp_,
				tag = parseStringProp_,
				leadingTag = parseStringProp_,
				contentTag = parseStringProp_,
				trailingTag = parseStringProp_,
				layoutOrder = parseIntegerProp_,
				position = parseUDim2Prop_,
				zIndex = parseNumberProp_,
				testId = parseStringProp_,
			},
		}
	end

	setmetatable(self, SduiComponentDefinitions)
	return self
end

function SduiComponentDefinitions:getComponentDefinition(key)
	return self._registeredComponents[key] or getSduiComponentRegistry().getComponentDefinition(key)
end

function SduiComponentDefinitions:doesComponentManageChildren(p)
	local componentDefinition = self:getComponentDefinition(p)
	return componentDefinition and componentDefinition.doesManageChildren or false
end

function SduiComponentDefinitions:getComponent(p)
	local componentDefinition = self:getComponentDefinition(p)
	return componentDefinition and componentDefinition.component
end

function SduiComponentDefinitions:getPropParsers(p)
	local componentDefinition = self:getComponentDefinition(p)
	return componentDefinition and componentDefinition.propParsers or v
end

function SduiComponentDefinitions:getPropInterface(p)
	local componentDefinition = self:getComponentDefinition(p)
	return componentDefinition and componentDefinition.propInterface or nil
end

local set = {
	[parseUiComponentProp_] = true,
	[parseCallbackProp_] = true,
	[parseFocusNavActionsProp_] = true,
}

function SduiComponentDefinitions:doesParserRequireRenderContext(key): boolean
	if key and set[key] then
		return true
	elseif typeof(key) == "table" then
		return true
	end

	return false
end

function SduiComponentDefinitions:registerComponent(key, registeredComponent)
	self._registeredComponents[key] = registeredComponent
end

return SduiComponentDefinitions