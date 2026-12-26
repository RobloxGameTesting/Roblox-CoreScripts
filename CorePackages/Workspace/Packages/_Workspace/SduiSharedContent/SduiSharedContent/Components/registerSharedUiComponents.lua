local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local Foundation = require(parent.Foundation)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiComponentType = SduiCoreSystem.SduiComponentType
local SduiParsers = SduiCoreSystem.SduiParsers
local getSduiComponentRegistry = SduiCoreSystem.getSduiComponentRegistry

local parseBooleanProp_ = SduiParsers.parseBooleanProp_
local parseCallbackProp_ = SduiParsers.parseCallbackProp_
local parseColorTokenProp_ = SduiParsers.parseColorTokenProp_
local parseIntegerProp_ = SduiParsers.parseIntegerProp_
local parseNumberProp_ = SduiParsers.parseNumberProp_
local parseStringProp_ = SduiParsers.parseStringProp_
local parseUDim2Prop_ = SduiParsers.parseUDim2Prop_
local parseUiComponentProp_ = SduiParsers.parseUiComponentProp_
local parseVector2Prop_ = SduiParsers.parseVector2Prop_
local getLuaTableEnumParser = SduiParsers.getLuaTableEnumParser
local FFlagSduiCardComponent = require(parent.SharedFlags).FFlagSduiCardComponent
local FFlagSduiCollectionSlotsLayout = require(SduiSharedContent.Flags.FFlagSduiCollectionSlotsLayout)
local FFlagSduiDropdownChip = require(SduiSharedContent.Flags.FFlagSduiDropdownChip)
local FFlagSDUIContentRowSelectable = require(SduiSharedContent.Flags.FFlagSDUIContentRowSelectable)
local FFlagSduiSnappingFeed = require(SduiSharedContent.Flags.FFlagSduiSnappingFeed)
local FFlagSduiListComponents = require(parent.SharedFlags).FFlagSduiListComponents
local FFlagSduiAccordionComponent = require(parent.SharedFlags).FFlagSduiAccordionComponent
local FFlagSduiBannerComponent = require(parent.SharedFlags).FFlagSduiBannerComponent
local FFlagSduiSheetComponent = require(parent.SharedFlags).FFlagSduiSheetComponent
local FFlagSduiSystemBannerComponent = require(parent.SharedFlags).FFlagSduiSystemBannerComponent
local FFlagSduiInteractableTileWrapper = require(parent.SharedFlags).FFlagSduiInteractableTileWrapper
local FFlagSduiPlayWithReward = require(parent.SharedFlags).FFlagSduiPlayWithReward
local FFlagSduiPlayWithRewardRefactor = require(parent.SharedFlags).FFlagSduiPlayWithRewardRefactor
local FFlagSduiShimmerTextComponentEnabled = require(parent.SharedFlags).FFlagSduiShimmerTextComponentEnabled
local FFlagSduiTooltipComponentEnabled = require(parent.SharedFlags).FFlagSduiTooltipComponentEnabled
local FFlagSduiRevealTextComponentEnabled = require(parent.SharedFlags).FFlagSduiRevealTextComponentEnabled
local FFlagSduiAiOverviewEnabled = require(parent.SharedFlags).FFlagSduiAiOverviewEnabled
local FFlagSduiPreferredTextSizeLineBudgets = require(parent.SharedFlags).FFlagSduiPreferredTextSizeLineBudgets

local FFlagSduiVerticalListWithImpressionsEnabled = require(parent.SharedFlags).FFlagSduiVerticalListWithImpressionsEnabled

local FFlagSduiCollectionCarouselPlaceholderItem = require(parent.SharedFlags).FFlagSduiCollectionCarouselPlaceholderItem
local FFlagEnableGameJoinEarlyAccess = require(parent.SharedFlags).FFlagEnableGameJoinEarlyAccess
local FFlagSduiReactionsComponent = require(parent.SharedFlags).FFlagSduiReactionsComponent
local FFlagSduiMuralSection = require(parent.SharedFlags).FFlagSduiMuralSection
local FFlagMigrateSduiIcon = require(parent.SharedFlags).FFlagMigrateSduiIcon
local FFlagMigrateSduiSkeleton = require(parent.SharedFlags).FFlagMigrateSduiSkeleton

local function registerSharedUiComponents()
	local v = {
		[SduiComponentType.DetailsPageImageHeader] = {
			getLazyComponent = function()
				return require(SduiSharedContent.Components.SduiDetailsPageImageHeader)
			end,
		},
		[SduiComponentType.AvatarGroup] = {
			getLazyComponent = function()
				return require(SduiSharedContent.Components.SduiAvatarGroup)
			end,
		},
		[SduiComponentType.Card] = if FFlagSduiCardComponent
			then {
				getLazyComponent = function()
					return require(SduiSharedContent.Components.SduiCard)
				end,
			}
			else nil,

		[SduiComponentType.Coachmark] = {
			getLazyComponent = function()
				return require(SduiSharedContent.Components.SduiCoachmark)
			end,
		},
		[SduiComponentType.Banner] = if FFlagSduiBannerComponent
			then {
				getLazyComponent = function()
					return require(SduiSharedContent.Components.SduiBanner)
				end,
			}
			else nil,

		[SduiComponentType.Sheet] = if FFlagSduiSheetComponent
			then {
				getLazyComponent = function()
					return require(SduiSharedContent.Components.SduiSheet)
				end,
			}
			else nil,

		[SduiComponentType.SystemBanner] = if FFlagSduiSystemBannerComponent
			then {
				getLazyComponent = function()
					return require(SduiSharedContent.Components.SduiSystemBanner)
				end,
			}
			else nil,

		[SduiComponentType.BannerContext] = {
			getLazyComponent = function()
				return require(SduiSharedContent.Components.SduiBannerContext)
			end,
		},
		[SduiComponentType.ViewportVisibility] = {
			getLazyComponent = function()
				return require(SduiSharedContent.Components.SduiViewportVisibility)
			end,
		},
		[SduiComponentType.InteractableTileWrapper] = if FFlagSduiInteractableTileWrapper
			then {
				getLazyComponent = function()
					return require(SduiSharedContent.Components.SduiInteractableTileWrapper)
				end,
			}
			else nil,

		[SduiComponentType.DropdownChip] = if FFlagSduiDropdownChip
			then {
				getLazyComponent = function()
					return require(SduiSharedContent.Components.SduiDropdownChip)
				end,
			}
			else nil,

		[SduiComponentType.CircleIcon] = {
			getLazyComponent = function()
				return require(SduiSharedContent.Components.SduiCircleIcon)
			end,
		},
		[SduiComponentType.Icon] = if FFlagMigrateSduiIcon
			then nil
			else {
				getLazyComponent = function()
					return require(parent.SduiFoundation).SduiIcon
				end,
				propParsers = {
					name = getLuaTableEnumParser(Foundation.Enums.IconName, "string"),
					style = parseColorTokenProp_,
					size = getLuaTableEnumParser(Foundation.Enums.IconSize, "string"),
					variant = getLuaTableEnumParser(Foundation.Enums.IconVariant, "string"),
					anchorPoint = parseVector2Prop_,
					layoutOrder = parseIntegerProp_,
					position = parseUDim2Prop_,
					visible = parseBooleanProp_,
					zIndex = parseNumberProp_,
					testId = parseStringProp_,
				},
			},

		[SduiComponentType.IconButton] = {
			getLazyComponent = function()
				return require(SduiSharedContent.Components.SduiIconButton)
			end,
		},

		[SduiComponentType.LinkText] = {
			getLazyComponent = function()
				return require(SduiSharedContent.Components.SduiLinkText)
			end,
		},
		[SduiComponentType.ShimmerText] = if FFlagSduiShimmerTextComponentEnabled
			then {
				getLazyComponent = function()
					return require(SduiSharedContent.Components.SduiShimmerText)
				end,
			}
			else nil,

		[SduiComponentType.RevealText] = if FFlagSduiRevealTextComponentEnabled
			then {
				getLazyComponent = function()
					return require(SduiSharedContent.Components.SduiRevealText)
				end,
			}
			else nil,

		[SduiComponentType.LineLimitedText] = if FFlagSduiPreferredTextSizeLineBudgets
			then {
				getLazyComponent = function()
					return require(SduiSharedContent.Components.SduiLineLimitedText)
				end,
			}
			else nil,

		[SduiComponentType.CollectionSlotsLayout] = if FFlagSduiCollectionSlotsLayout
			then {
				getLazyComponent = function()
					return require(SduiSharedContent.Components.SduiCollectionSlotsLayout)
				end,
			}
			else nil,

		[SduiComponentType.ContentRatingLabel] = {
			getLazyComponent = function()
				return require(SduiSharedContent.Components.SduiContentRatingLabel)
			end,
		},
		[SduiComponentType.MediaGallery] = {
			getLazyComponent = function()
				return require(SduiSharedContent.Components.SduiMediaGallery)
			end,
		},
		[SduiComponentType.VideoPlayer] = {
			getLazyComponent = function()
				return require(SduiSharedContent.Components.SduiVideoPlayer)
			end,
		},
		[SduiComponentType.ActionBar] = {
			getLazyComponent = function()
				return require(SduiSharedContent.Components.SduiActionBar)
			end,
		},
		[SduiComponentType.PlayButtonContextualMessage] = {
			getLazyComponent = function()
				return require(SduiSharedContent.Components.SduiPlayButtonContextualMessage)
			end,
		},
		[SduiComponentType.PlusEarlyAccessUpsell] = if FFlagEnableGameJoinEarlyAccess
			then {
				getLazyComponent = function()
					return require(SduiSharedContent.Components.SduiPlusEarlyAccessUpsell)
				end,
			}
			else nil,

		[SduiComponentType.PlayWithReward] = if FFlagSduiPlayWithRewardRefactor then nil
			elseif FFlagSduiPlayWithReward then {
				getLazyComponent = function()
					return require(SduiSharedContent.Components.SduiPlayWithReward)
				end,
			}
			else nil,

		[SduiComponentType.ContentRow] = {
			getLazyComponent = function()
				return require(SduiSharedContent.Components.SduiContentRow)
			end,
			propParsers = {
				leading = parseUiComponentProp_,
				content = parseUiComponentProp_,
				trailing = parseUiComponentProp_,
				onActivated = parseCallbackProp_,
				stateLayerAffordance = getLuaTableEnumParser(Foundation.Enums.StateLayerAffordance, "string"),
				selectable = if FFlagSDUIContentRowSelectable then parseBooleanProp_ else nil,
				tag = parseStringProp_,
				leadingTag = parseStringProp_,
				contentTag = parseStringProp_,
				trailingTag = parseStringProp_,
				layoutOrder = parseIntegerProp_,
				position = parseUDim2Prop_,
				zIndex = parseNumberProp_,
				testId = parseStringProp_,
			},
		},
		[SduiComponentType.ListRoot] = if FFlagSduiListComponents
			then {
				getLazyComponent = function()
					return require(SduiSharedContent.Components.SduiListRoot)
				end,
			}
			else nil,

		[SduiComponentType.ListItem] = if FFlagSduiListComponents
			then {
				getLazyComponent = function()
					return require(SduiSharedContent.Components.SduiListItem)
				end,
			}
			else nil,

		[SduiComponentType.Accordion] = if FFlagSduiAccordionComponent
			then {
				getLazyComponent = function()
					return require(SduiSharedContent.Components.SduiAccordion)
				end,
			}
			else nil,

		[SduiComponentType.AccordionItem] = if FFlagSduiAccordionComponent
			then {
				getLazyComponent = function()
					return require(SduiSharedContent.Components.SduiAccordionItem)
				end,
			}
			else nil,

		[SduiComponentType.SubscriptionCell] = {
			getLazyComponent = function()
				return require(SduiSharedContent.Components.SduiSubscriptionCell)
			end,
		},
		[SduiComponentType.Tooltip] = if FFlagSduiTooltipComponentEnabled
			then {
				getLazyComponent = function()
					return require(SduiSharedContent.Components.SduiTooltip)
				end,
			}
			else nil,

		[SduiComponentType.FilterPillsCarousel] = {
			getLazyComponent = function()
				return require(SduiSharedContent.Components.SduiFilterPillsCarousel)
			end,
		},
		[SduiComponentType.Placeholder] = {
			getLazyComponent = function()
				return require(SduiSharedContent.Components.SduiPlaceholder)
			end,
		},
		[SduiComponentType.PlaceholderTile] = if FFlagSduiCollectionCarouselPlaceholderItem
			then {
				getLazyComponent = function()
					return require(SduiSharedContent.Components.SduiPlaceholderTile)
				end,
			}
			else nil,

		[SduiComponentType.PlaceholderWrapper] = {
			getLazyComponent = function()
				return require(SduiSharedContent.Components.SduiPlaceholderWrapper)
			end,
		},
		[SduiComponentType.Skeleton] = if FFlagMigrateSduiSkeleton
			then nil
			else {
				getLazyComponent = function()
					return require(parent.SduiFoundation).SduiSkeleton
				end,
			},
		[SduiComponentType.AiOverview] = if FFlagSduiAiOverviewEnabled
			then {
				getLazyComponent = function()
					return require(SduiSharedContent.Components.SduiAiOverview)
				end,
			}
			else nil,

		[SduiComponentType.VerticalListWithImpressions] = if FFlagSduiVerticalListWithImpressionsEnabled
			then {
				getLazyComponent = function()
					return require(SduiSharedContent.Components.SduiVerticalListWithImpressions)
				end,
			}
			else nil,

		[SduiComponentType.Reactions] = if FFlagSduiReactionsComponent
			then {
				getLazyComponent = function()
					return require(SduiSharedContent.Components.SduiReactions)
				end,
			}
			else nil,

		[SduiComponentType.MuralSection] = if FFlagSduiMuralSection
			then {
				getLazyComponent = function()
					return require(SduiSharedContent.Components.SduiMuralSection)
				end,
			}
			else nil,

		[SduiComponentType.SnappingFeed] = if FFlagSduiSnappingFeed
			then {
				getLazyComponent = function()
					return require(SduiSharedContent.Components.SduiSnappingFeed)
				end,
			}
			else nil,
	}

	getSduiComponentRegistry().registerComponentDefinitions(v)
end

return registerSharedUiComponents