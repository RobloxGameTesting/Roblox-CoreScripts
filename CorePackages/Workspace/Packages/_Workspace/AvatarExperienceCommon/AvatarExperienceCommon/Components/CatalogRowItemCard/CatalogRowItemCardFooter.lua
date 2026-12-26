local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local Text = Foundation.Text
local VerifiedBadges = require(parent.VerifiedBadges)
local AvatarExperienceUIKit = require(parent.AvatarExperienceUIKit)
local ItemCardPriceLine = AvatarExperienceUIKit.ItemCardComponents.ItemCardPriceLine
local ItemCardTitle = AvatarExperienceUIKit.ItemCardComponents.ItemCardTitle
local Cryo = require(parent.Cryo)
local TimedOptionType = require(AvatarExperienceCommon.Types.TimedOptionType)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXEnableTimedOptionsForCatalogRowCard = AvatarExperienceFlags.FFlagAXEnableTimedOptionsForCatalogRowCard
local FFlagAXDurablesForMIS = AvatarExperienceFlags.FFlagAXDurablesForMIS
local FFlagAXMISSmallUIChanges = AvatarExperienceFlags.FFlagAXMISSmallUIChanges
local FFlagAXMISWithOffers = AvatarExperienceFlags.FFlagAXMISWithOffers
local FFlagAXDurables2Option = AvatarExperienceFlags.FFlagAXDurables2Option
local FFlagAXGifting = AvatarExperienceFlags.FFlagAXGifting
local FFlagAXIaBPlusExclusiveUpsell = AvatarExperienceFlags.FFlagAXIaBPlusExclusiveUpsell

local Icon = Foundation.Icon
local IconSize = Foundation.Enums.IconSize

local function CatalogRowItemCardFooter(props)
	local tokens = useTokens()

	local selectedTimedOptionPrice
	local setSelectedTimedOptionPrice
	if FFlagAXDurablesForMIS or FFlagAXEnableTimedOptionsForCatalogRowCard then
		selectedTimedOptionPrice = props.selectedTimedOptionPrice
		setSelectedTimedOptionPrice = props.setSelectedTimedOptionPrice
	end

	local children = React.useMemo(
		function()
			local children = {}
			if props.priceLineContent and #props.priceLineContent > 0 then
				for layoutOrder, v in props.priceLineContent do
					local content = Cryo.Dictionary.omit(v, { "strikethrough" })

					if
						(FFlagAXDurablesForMIS or FFlagAXEnableTimedOptionsForCatalogRowCard)
						and selectedTimedOptionPrice
						and v.type == "price"
					then
						if v.isOriginalPrice and props.timedOptions then
							local price = selectedTimedOptionPrice
							for _, timedOption in props.timedOptions do
								if
									timedOption.price == selectedTimedOptionPrice
									and timedOption.discountInformation
								then
									price = timedOption.discountInformation.originalPrice
									break
								end
							end
							content = Cryo.Dictionary.join(content, { price = price })

							if price == selectedTimedOptionPrice then
								if not FFlagAXMISWithOffers then
									continue
								end
								if FFlagAXMISWithOffers and not v.shouldShowOriginalPrice then
									continue
								end
							end
						else
							content = Cryo.Dictionary.join(content, {
								price = selectedTimedOptionPrice,
							})
						end
					end

					if FFlagAXMISWithOffers and v.priceInRobuxDiscountedByOffers then
						content = Cryo.Dictionary.join(content, {
							price = v.priceInRobuxDiscountedByOffers,
						})
					end

					if (FFlagAXDurablesForMIS or FFlagAXEnableTimedOptionsForCatalogRowCard) and v.strikethrough then
						content = Cryo.Dictionary.join(content, {
							colorStyle = tokens.Color.Content.Muted,
							iconSize = IconSize.XSmall,
							fontStyle = tokens.Typography.BodySmall,
						})
					end

					children[`PriceLine{layoutOrder}`] = React.createElement(Foundation.View, {
						tag = "auto-xy",
						LayoutOrder = layoutOrder,
					}, {
						ItemCardPriceLine = React.createElement(ItemCardPriceLine, {
							content = content,
						}),
						Strikethrough = if v.strikethrough
							then React.createElement(Foundation.View, {
								tag = "bg-system-neutral anchor-center-center position-center-center size-full-50",
								Size = if FFlagAXMISSmallUIChanges then UDim2.new(1, 0, 0, 1) else nil,
							})
							else nil,
					})
				end
			end

			return children
		end,
		{
			props.priceLineContent,
			if FFlagAXDurablesForMIS or FFlagAXEnableTimedOptionsForCatalogRowCard
				then selectedTimedOptionPrice
				else nil,

			if FFlagAXDurablesForMIS or FFlagAXEnableTimedOptionsForCatalogRowCard then props.timedOptions else nil,
			if FFlagAXDurablesForMIS or FFlagAXEnableTimedOptionsForCatalogRowCard then tokens else nil,
		}
	)

	local v
	if FFlagAXDurablesForMIS or FFlagAXEnableTimedOptionsForCatalogRowCard then
		v = props.priceLineContent and #props.priceLineContent > 0 or props.timedOptions
	end

	local actionButton = if FFlagAXIaBPlusExclusiveUpsell then props.actionButton else nil

	local createElement = React.createElement
	local view = Foundation.View
	local props2 = {
		Size = props.Size,
		AutomaticSize = props.AutomaticSize,
		LayoutOrder = props.LayoutOrder,
		tag = "fill self-stretch",
	}
	local topSection

	if
		(if FFlagAXGifting then props.onRemove or props.giftButton else FFlagAXDurables2Option and props.onRemove)
		or actionButton
	then
		local reactCreateElement = React.createElement
		local foundationView = Foundation.View
		local props3 = {
			tag = actionButton and "row size-full-0 auto-y gap-small" or "row size-full-0 auto-y",
		}
		local left = React.createElement(
			Foundation.View,
			{ tag = "col align-x-left fill gap-xsmall size-full-0 auto-y", LayoutOrder = 1 },
			{
				ItemCardFooterTitle = React.createElement(ItemCardTitle, {
					title = props.title or "",
					LayoutOrder = 1,
				}),
				ItemCardFooterInfo = if props.itemSubType or props.creatorName
					then React.createElement(
						Foundation.View,
						{ tag = "row align-x-left gap-xxsmall size-full-0 auto-y", LayoutOrder = 2 },
						{
							ItemSubType = if props.itemSubType
								then React.createElement(Text, {
									textStyle = tokens.Color.Content.Default,
									fontStyle = tokens.Typography.BodyMedium,
									LayoutOrder = 1,
									Text = props.itemSubType,
									TextXAlignment = Enum.TextXAlignment.Left,
									AutomaticSize = Enum.AutomaticSize.XY,
									TextTruncate = Enum.TextTruncate.SplitWord,
								})
								else nil,

							Spacer = if props.itemSubType and not FFlagAXMISSmallUIChanges
								then React.createElement(Icon, {
									name = "icons/controls/keys/period",
									size = IconSize.Small,
									LayoutOrder = 2,
								})
								else nil,

							Divider = if props.creatorName and FFlagAXMISSmallUIChanges
								then React.createElement(Icon, {
									name = "icons/controls/keys/period",
									size = IconSize.Small,
									LayoutOrder = 2,
								})
								else nil,

							CreatorName = if props.creatorName
								then React.createElement(Text, {
									tag = "fill self-stretch",
									textStyle = tokens.Color.Content.Default,
									fontStyle = tokens.Typography.BodyMedium,
									LayoutOrder = 3,
									Text = if props.creatorHasVerifiedBadge
										then `{props.creatorName}{VerifiedBadges.emoji.verified}`
										else props.creatorName,
									TextXAlignment = Enum.TextXAlignment.Left,
									AutomaticSize = Enum.AutomaticSize.XY,
									TextTruncate = Enum.TextTruncate.SplitWord,
								})
								else nil,
						}
					)
					else nil,

				BundleParts = if props.bundlePartsText and not props.timedOptions
					then React.createElement(
						Foundation.View,
						{ tag = "auto-xy padding-xsmall radius-small bg-surface-100", LayoutOrder = 3 },
						{
							Text = React.createElement(Text, {
								textStyle = tokens.Color.Content.Default,
								fontStyle = tokens.Typography.BodySmall,
								Text = props.bundlePartsText,
								TextXAlignment = Enum.TextXAlignment.Left,
								AutomaticSize = Enum.AutomaticSize.XY,
								TextTruncate = Enum.TextTruncate.SplitWord,
							}),
						}
					)
					else nil,
			}
		)

		local actionButton2
		if actionButton then
			actionButton2 = React.createElement(
				Foundation.View,
				{ tag = "auto-xy", LayoutOrder = 3, testId = "catalogRowItemCardActionButton" },
				actionButton
			)
		end
		local right

		if props.onRemove or FFlagAXGifting and props.giftButton then
			local createElement2 = React.createElement
			local view2 = Foundation.View
			local props4 = {
				tag = if FFlagAXGifting
					then {
						["auto-xy"] = true,
						["row gap-small"] = props.giftButton ~= nil,
					}
					else "auto-xy",
				LayoutOrder = 2,
			}
			local children2

			if FFlagAXGifting then
				children2 = {
					GiftButton = if props.giftButton ~= nil
						then React.createElement(
							Foundation.View,
							{ tag = "auto-xy", LayoutOrder = 1, testId = "catalogRowItemCardGiftButton" },
							props.giftButton
						)
						else nil,

					RemoveButton = if props.onRemove
						then React.createElement(Foundation.IconButton, {
							icon = "x",
							isCircular = true,
							variant = Foundation.Enums.ButtonVariant.Standard,
							onActivated = props.onRemove,
							testId = "catalogRowItemCardRemoveButton",
							LayoutOrder = 2,
						})
						else nil,
				}
			elseif props.onRemove then
				children2 = React.createElement(Foundation.IconButton, {
					icon = "x",
					isCircular = true,
					variant = Foundation.Enums.ButtonVariant.Standard,
					onActivated = props.onRemove,
					testId = "catalogRowItemCardRemoveButton",
				})
			else
				children2 = nil
			end

			right = createElement2(view2, props4, children2)
		else
			right = nil
		end

		local children2 = {
			Left = left,
			ActionButton = actionButton2,
			Right = right,
		}
		topSection = reactCreateElement(foundationView, props3, children2)
	else
		topSection = React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, {
			TopLayout = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				Padding = UDim.new(0, tokens.Gap.XSmall),
			}),
			ItemCardFooterTitle = React.createElement(ItemCardTitle, {
				title = props.title or "",
				LayoutOrder = 1,
			}),
			ItemCardFooterInfo = if props.itemSubType or props.creatorName
				then React.createElement("Frame", {
					Size = UDim2.fromScale(1, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					LayoutOrder = 2,
				}, {
					ItemCardFooterInfoLayout = React.createElement("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
						Padding = UDim.new(0, tokens.Gap.XXSmall),
					}),
					ItemSubType = if props.itemSubType
						then React.createElement(Text, {
							textStyle = tokens.Color.Content.Default,
							fontStyle = tokens.Typography.BodyMedium,
							LayoutOrder = 1,
							Text = props.itemSubType,
							TextXAlignment = Enum.TextXAlignment.Left,
							AutomaticSize = Enum.AutomaticSize.XY,
							TextTruncate = Enum.TextTruncate.SplitWord,
						})
						else nil,

					Spacer = if props.itemSubType and not FFlagAXMISSmallUIChanges
						then React.createElement(Icon, {
							name = "icons/controls/keys/period",
							size = IconSize.Small,
							LayoutOrder = 2,
						})
						else nil,

					Divider = if props.creatorName and FFlagAXMISSmallUIChanges
						then React.createElement(Icon, {
							name = "icons/controls/keys/period",
							size = IconSize.Small,
							LayoutOrder = 2,
						})
						else nil,

					CreatorName = if props.creatorName
						then React.createElement(Text, {
							tag = "fill self-stretch",
							textStyle = tokens.Color.Content.Default,
							fontStyle = tokens.Typography.BodyMedium,
							LayoutOrder = 3,
							Text = if props.creatorHasVerifiedBadge
								then `{props.creatorName}{VerifiedBadges.emoji.verified}`
								else props.creatorName,
							TextXAlignment = Enum.TextXAlignment.Left,
							AutomaticSize = Enum.AutomaticSize.XY,
							TextTruncate = Enum.TextTruncate.SplitWord,
						})
						else nil,
				})
				else nil,

			BundleParts = if props.bundlePartsText
				then React.createElement("Frame", {
					LayoutOrder = 3,
					BackgroundColor3 = tokens.Color.Surface.Surface_100.Color3,
					BackgroundTransparency = tokens.Color.Surface.Surface_100.Transparency,
					AutomaticSize = Enum.AutomaticSize.XY,
				}, {
					UICorner = React.createElement("UICorner", {
						CornerRadius = UDim.new(0, tokens.Radius.Small),
					}),
					UIPadding = React.createElement("UIPadding", {
						PaddingTop = UDim.new(0, tokens.Padding.XSmall),
						PaddingLeft = UDim.new(0, tokens.Padding.XSmall),
						PaddingRight = UDim.new(0, tokens.Padding.XSmall),
						PaddingBottom = UDim.new(0, tokens.Padding.XSmall),
					}),
					Text = React.createElement(Text, {
						textStyle = tokens.Color.Content.Default,
						fontStyle = tokens.Typography.BodySmall,
						Text = props.bundlePartsText,
						TextXAlignment = Enum.TextXAlignment.Left,
						AutomaticSize = Enum.AutomaticSize.XY,
						TextTruncate = Enum.TextTruncate.SplitWord,
					}),
				})
				else nil,
		})
	end

	local children2 = {
		TopSection = topSection,
		BottomPrice = if not FFlagAXDurablesForMIS and not FFlagAXEnableTimedOptionsForCatalogRowCard and props.priceLineContent and #props.priceLineContent > 0
			then React.createElement(
				Foundation.View,
				{ tag = "auto-xy row gap-xsmall position-bottom-left anchor-bottom-left" },
				children
			)
			else nil,

		BottomContent = if (FFlagAXDurablesForMIS or FFlagAXEnableTimedOptionsForCatalogRowCard) and v
			then React.createElement(
				Foundation.View,
				{
					tag = FFlagAXDurables2Option
						and props.hideTimedOptionSelections
						and "auto-x row gap-xsmall align-y-center position-bottom-left anchor-bottom-left"
						or "auto-xy row gap-xsmall align-y-center position-bottom-left anchor-bottom-left",

					Size = UDim2.fromOffset(0, tokens.Size.Size_800),
				},
				Cryo.Dictionary.join(
					if FFlagAXDurables2Option and props.hideTimedOptionSelections and props.timedOptions and (not props.isOwned or props.expirationTime) and props.itemStatusInCheckout == nil then {} else children,
					{
						WearTimeOptions = if (not FFlagAXDurables2Option or not props.hideTimedOptionSelections) and props.timedOptions and (not props.isOwned or props.expirationTime)
							then React.createElement(
								Foundation.View,
								{ tag = "auto-xy padding-left-small", LayoutOrder = 100 },
								{
									WearTimeSelectedOptionInList = if props.wearTimeSelectedOptionInList
										then React.createElement(props.wearTimeSelectedOptionInList, {
											options = props.timedOptions,
											selectedTimedOptionIndexInReducer = if FFlagAXDurablesForMIS
												then props.selectedTimedOptionIndexInReducer
												else nil,

											onOptionActivated = function(key)
												local timedOption = props.timedOptions[key]
												if timedOption then
													if setSelectedTimedOptionPrice then
														setSelectedTimedOptionPrice(timedOption.price)
													end
													if props.onTimedOptionPriceChanged then
														local days
														if timedOption.days ~= 0 then
															days = timedOption.days
														end
														props.onTimedOptionPriceChanged(timedOption.price, days)
													end
												end
											end,
										})
										else nil,
								}
							)
							else nil,

						Badge = if FFlagAXDurables2Option and props.offerApplied
							then React.createElement(Foundation.Popover.Root, {
								isOpen = props.showOfferPillTooltip or false,
							}, {
								Anchor = React.createElement(
									Foundation.Popover.Anchor,
									{ LayoutOrder = 101 },
									{
										Badge = React.createElement(Foundation.Badge, {
											icon = {
												name = Foundation.Enums.IconName.TagSparkle,
												position = Foundation.Enums.IconPosition.Left,
											},
											text = props.offersLocalized and props.offersLocalized.OfferApplied,
											variant = Foundation.Enums.BadgeVariant.Neutral,
											shape = Foundation.Enums.BadgeShape.Pill,
											size = Foundation.Enums.BadgeSize.XSmall,
										}),
									}
								),
								Content = React.createElement(Foundation.Popover.Content, {
									align = Foundation.Enums.PopoverAlign.Center,
									side = Foundation.Enums.PopoverSide.Top,
									radius = Foundation.Enums.Radius.Medium,
									backgroundStyle = tokens.Color.System.Contrast,
								}, {
									TooltipContent = React.createElement(
										Foundation.View,
										{ tag = "col gap-xsmall auto-xy padding-x-medium padding-y-small" },
										{
											TooltipText = React.createElement(Text, {
												Text = props.offersLocalized
													and props.offersLocalized.OfferAppliedTooltip,
												tag = "auto-xy text-title-medium text-truncate-end content-inverse-emphasis",
											}),
										}
									),
								}),
							})
							else nil,

						OfferAppliedBadge = if not FFlagAXDurables2Option and props.offerApplied and (not props.timedOptions or props.isOwned and not props.expirationTime)
							then React.createElement(Foundation.Badge, {
								icon = {
									name = Foundation.Enums.IconName.TagSparkle,
									position = Foundation.Enums.IconPosition.Left,
								},
								text = props.offersLocalized and props.offersLocalized.OfferApplied,
								variant = Foundation.Enums.BadgeVariant.Neutral,
								shape = Foundation.Enums.BadgeShape.Pill,
								size = Foundation.Enums.BadgeSize.XSmall,
								LayoutOrder = 101,
							})
							else nil,
					}
				)
			)
			else nil,
	}
	return createElement(view, props2, children2)
end

return CatalogRowItemCardFooter