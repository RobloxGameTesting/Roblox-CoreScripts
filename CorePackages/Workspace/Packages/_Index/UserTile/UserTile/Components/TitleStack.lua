local UserTile = script:FindFirstAncestor("UserTile")
local parent = UserTile.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local llama = LuaSocialLibrariesDeps.llama
local useLocalization = require(parent.Localization).Hooks.useLocalization
local VerifiedBadge = require(parent.VerifiedBadges.VerifiedBadge)

local Constants = require(UserTile.Constants)
local LayoutMode = require(script.Parent.Parent.Enums.LayoutMode)

local TextKeys = require(UserTile.TextKeys)

local View = Foundation.View
local Text = Foundation.Text
local Image = Foundation.Image
local Icon = Foundation.Icon
local Skeleton = Foundation.Skeleton
local Enums = Foundation.Enums
local StateLayerAffordance = Enums.StateLayerAffordance
local Radius = Enums.Radius
local IconSize = Enums.IconSize
local IdentityIndicatorSize = Enums.IdentityIndicatorSize
local FFlagProfilePlatformNewProfileHeader = require(parent.SharedFlags).FFlagProfilePlatformNewProfileHeader
local FFlagUserTileShowShimmerWhenLoading = require(UserTile.Flags.FFlagUserTileShowShimmerWhenLoading)
local FFlagUserTileShowBadges = require(parent.SharedFlags).FFlagUserTileShowBadges
local FFlagEnableBlackbirdCheck = require(parent.SharedFlags).FFlagEnableBlackbirdCheck
local FFlagHidePremiumIconography = require(parent.SharedFlags).FFlagHidePremiumIconography
local FFlagUserTileTitleStackAddExtraInfo = require(parent.SharedFlags).FFlagUserTileTitleStackAddExtraInfo
local FFlagSocialCarouselInGameTitleMarquee = require(parent.SharedFlags).FFlagSocialCarouselInGameTitleMarquee

local FFlagProfilePlatformUniformIdentityBadgeSize = require(parent.SharedFlags).FFlagProfilePlatformUniformIdentityBadgeSize
local FFlagTrustedFriendStarEnabled = require(parent.SharedFlags).FFlagTrustedFriendStarEnabled

local v = { layoutOrder = 2 }

local function TitleStack(props)
	props = llama.Dictionary.join(v, props or {})
	local tokens = useTokens()
	local text = props.layoutMode == LayoutMode.compact and "align-x-center" or "align-x-left"

	local titleIcon
	if props.titleIcon then
		titleIcon = React.createElement(Image, {
			Image = props.titleIcon,
			tag = "size-300-300 radius-circle",
			LayoutOrder = 1,
		})
	end

	local subtitle = if typeof(props.subtitle) == "string" then props.subtitle else nil
	local subtitle2
	if FFlagSocialCarouselInGameTitleMarquee and typeof(props.subtitle) == "table" then
		subtitle2 = props.subtitle
	end

	local flag = not (props.contextualInfo and not subtitle)
		and (props.layoutMode == LayoutMode.compact or subtitle ~= nil)

	local yOffset = (props.titleStyle or tokens.Typography.TitleMedium).FontSize - tokens.Padding.XSmall * 2
	local yOffset2 = (props.subtitleStyle or tokens.Typography.BodyMedium).FontSize - tokens.Padding.XSmall * 2
	local yOffset3 = (props.contextualInfoStyle or tokens.Typography.BodySmall).FontSize - tokens.Padding.XSmall * 2

	local yOffset4
	if FFlagUserTileTitleStackAddExtraInfo then
		yOffset4 = (props.extraInfoStyle or tokens.Typography.BodySmall).FontSize - tokens.Padding.XSmall * 2
	else
		yOffset4 = 0
	end

	local v2 = if FFlagUserTileShowShimmerWhenLoading then props.layoutMode == LayoutMode.compact else nil

	local xScale
	local xScale2
	local xScale3
	local xScale4

	if FFlagUserTileShowShimmerWhenLoading then
		if v2 then
			xScale = Constants.TITLE_SHIMMER_WIDTH_SCALE_COMPACT
			xScale2 = Constants.SUBTITLE_SHIMMER_WIDTH_SCALE_COMPACT
			xScale3 = Constants.CONTEXTUAL_INFO_SHIMMER_WIDTH_SCALE_COMPACT
			xScale4 = Constants.EXTRA_INFO_SHIMMER_WIDTH_SCALE_COMPACT
		else
			xScale = Constants.TITLE_SHIMMER_WIDTH_SCALE_WIDE
			xScale2 = Constants.SUBTITLE_SHIMMER_WIDTH_SCALE_WIDE
			xScale3 = Constants.CONTEXTUAL_INFO_SHIMMER_WIDTH_SCALE_WIDE
			xScale4 = Constants.EXTRA_INFO_SHIMMER_WIDTH_SCALE_WIDE
		end
	end

	local text2 = FFlagUserTileShowShimmerWhenLoading and props.layoutMode == LayoutMode.compact and "align-x-center"
		or "align-x-left"

	local text3 = props.layoutMode == LayoutMode.compact and "size-full-0" or "grow"

	local customTextTruncation = props.customTextTruncation or Enum.TextTruncate.AtEnd
	local isRobloxSubscriber = if FFlagEnableBlackbirdCheck then props.isRobloxSubscriber == true else nil

	local v3 = not FFlagHidePremiumIconography and props.isPremium and not isRobloxSubscriber

	local localization = useLocalization({
		trustedLabel = TextKeys.trustedLabel,
		unfilteredChatLabel = TextKeys.unfilteredChatLabel,
	})

	local shouldShowUnfilteredChatIndicator = props.shouldShowUnfilteredChatIndicator == true
	local isTrusted = (props.trustedConnectionIndicatorEnabled and props.isTrustedConnection) == true
	local showInsignia = FFlagTrustedFriendStarEnabled and props.showInsignia == true
	local flag2 = not FFlagTrustedFriendStarEnabled or props.showTrustedLabel ~= false
	local v4 = isTrusted and flag2

	local size
	if not showInsignia then
		size = nil
	elseif props.badgeSize == IconSize.XSmall then
		size = IdentityIndicatorSize.Small
	elseif props.badgeSize == nil or props.badgeSize == IconSize.Small then
		size = IdentityIndicatorSize.Medium
	else
		size = IdentityIndicatorSize.Large
	end
	local flag3 = subtitle ~= nil and subtitle ~= ""
	local onTitleStackActivated = if FFlagTrustedFriendStarEnabled then props.onTitleStackActivated else nil

	local onSubtitleClicked =
		if FFlagTrustedFriendStarEnabled and onTitleStackActivated then nil else props.onSubtitleClicked

	local children = {
		Title = if FFlagUserTileShowShimmerWhenLoading and props.isTitleLoading
			then React.createElement(View, {
				tag = `size-full-0 auto-y padding-xsmall {text2}`,
				LayoutOrder = 1,
			}, {
				TitleSkeleton = React.createElement(Skeleton, {
					Size = UDim2.new(xScale, 0, 0, yOffset),
					radius = Radius.Small,
				}),
			})
			else React.createElement(View, {
				tag = `size-full-0 row auto-y gap-xxsmall align-y-center {text}`,
				LayoutOrder = 1,
			}, {
				TitleIcon = titleIcon,
				TitleText = if FFlagProfilePlatformNewProfileHeader
					then props.title and React.createElement(View, {
						tag = {
							["row align-y-center content-emphasis"] = true,
							["gap-xsmall"] = not showInsignia,
							["auto-xy text-align-x-center"] = props.layoutMode == LayoutMode.compact,
							["auto-y size-full-0 text-align-x-left"] = props.layoutMode == LayoutMode.wide,
						},
						LayoutOrder = 2,
					}, {
						Title = React.createElement(Text, {
							tag = {
								["shrink content-default auto-xy"] = true,
								["text-align-x-left"] = props.layoutMode == LayoutMode.wide,
								["text-align-x-center"] = props.layoutMode == LayoutMode.compact,
							},
							fontStyle = props.titleStyle or tokens.Typography.TitleMedium,
							Text = props.title,
							LayoutOrder = 1,
							RichText = true,
							TextTruncate = customTextTruncation,
							testId = "--title-stack-title",
						}),
						BadgesRow = if FFlagUserTileShowBadges and not showInsignia
							then React.createElement(View, {
								tag = "row align-y-center auto-xy content-default gap-xxsmall",
								["text-align-x-left"] = props.layoutMode == LayoutMode.wide,
								["text-align-x-center"] = props.layoutMode == LayoutMode.compact,
								LayoutOrder = 2,
							}, {
								VerifiedBadge = props.isVerified and React.createElement(VerifiedBadge, {
									size = if FFlagProfilePlatformUniformIdentityBadgeSize
										then props.badgeSize or IconSize.Large
										else IconSize.Large,
									LayoutOrder = 2,
								}),
								SubscriptionBadge = if isRobloxSubscriber
									then React.createElement(Foundation.Icon, {
										name = Foundation.Enums.IconName.RobloxPlus,
										size = if FFlagProfilePlatformUniformIdentityBadgeSize
											then props.badgeSize or Foundation.Enums.IconSize.Small
											else Foundation.Enums.IconSize.Small,
										style = tokens.Color.Content.Emphasis,
										LayoutOrder = 3,
									})
									else nil,

								PremiumBadge = if v3
									then React.createElement(Foundation.Icon, {
										name = Foundation.Enums.IconName.Premium,
										size = if FFlagProfilePlatformUniformIdentityBadgeSize
											then props.badgeSize or Foundation.Enums.IconSize.Large
											else Foundation.Enums.IconSize.Large,
										LayoutOrder = 4,
									})
									else nil,

								AdminBadge = props.isRobloxAdmin and React.createElement(Foundation.Icon, {
									name = Foundation.Enums.IconName.Tilt,
									size = if FFlagProfilePlatformUniformIdentityBadgeSize
										then props.badgeSize or Foundation.Enums.IconSize.Large
										else Foundation.Enums.IconSize.Large,
									LayoutOrder = 5,
								}),
							})
							else nil,

						InsigniaGroup = if showInsignia
							then React.createElement(Foundation.IdentityIndicator, {
								size = size,
								isTrusted = isTrusted,
								isVerified = props.isVerified,
								isPlus = isRobloxSubscriber,
								isBuilder = props.isRobloxAdmin,
								LayoutOrder = 2,
							})
							else nil,
					})
					else props.title and React.createElement(Text, {
						tag = {
							["content-emphasis"] = true,
							["auto-xy text-align-x-center"] = props.layoutMode == LayoutMode.compact,
							["auto-y size-full-0 text-align-x-left"] = props.layoutMode == LayoutMode.wide,
						},
						fontStyle = props.titleStyle or tokens.Typography.TitleMedium,
						Text = props.title,
						LayoutOrder = 2,
						RichText = true,
						TextTruncate = customTextTruncation,
						testId = "--title-stack-title",
					}) or nil,
			}),

		Subtitle = if subtitle2 then subtitle2
			elseif FFlagUserTileShowShimmerWhenLoading and props.isSubtitleLoading then React.createElement(View, {
				tag = `size-full-0 auto-y padding-xsmall {text2}`,
				LayoutOrder = 2,
			}, {
				SubtitleSkeleton = React.createElement(Skeleton, {
					Size = UDim2.new(xScale2, 0, 0, yOffset2),
					radius = Radius.Small,
				}),
			})
			elseif flag or shouldShowUnfilteredChatIndicator then React.createElement(
				View,
				{
					tag = {
						["row auto-y size-full-0 align-y-center"] = true,
						["align-x-center"] = props.layoutMode == LayoutMode.compact,
						["align-x-left"] = props.layoutMode == LayoutMode.wide,
					},
					LayoutOrder = 2,
					onActivated = if onSubtitleClicked
						then function()
							onSubtitleClicked()
						end
						else nil,

					stateLayer = if onSubtitleClicked then {
						affordance = StateLayerAffordance.None,
					} else nil,
				},
				{
					SubtitleText = React.createElement(Text, {
						tag = {
							["auto-xy shrink content-default"] = true,
							["text-align-x-center"] = props.layoutMode == LayoutMode.compact,
							["text-align-x-left"] = props.layoutMode == LayoutMode.wide,
						},
						fontStyle = props.subtitleStyle or tokens.Typography.BodyMedium,
						Text = subtitle or "",
						LayoutOrder = 1,
						RichText = true,
						TextTruncate = customTextTruncation,
						testId = "--title-stack-subtitle",
					}),
					TCTextLabel = if v4
						then React.createElement(Text, {
							tag = {
								["auto-xy content-default"] = true,
								["text-align-x-center"] = props.layoutMode == LayoutMode.compact,
								["text-align-x-left"] = props.layoutMode == LayoutMode.wide,
							},
							fontStyle = props.subtitleStyle or tokens.Typography.BodyMedium,
							Text = (flag3 and " • " or "") .. localization.trustedLabel,
							LayoutOrder = 2,
							RichText = true,
							TextTruncate = customTextTruncation,
						})
						else nil,

					UnfilteredChatLabel = if shouldShowUnfilteredChatIndicator
						then React.createElement(Text, {
							tag = {
								["auto-xy content-default"] = true,
								["text-align-x-center"] = props.layoutMode == LayoutMode.compact,
								["text-align-x-left"] = props.layoutMode == LayoutMode.wide,
							},
							fontStyle = props.subtitleStyle or tokens.Typography.BodyMedium,
							Text = ((flag3 or v4) and " • " or "") .. localization.unfilteredChatLabel,
							LayoutOrder = 3,
							RichText = true,
							TextTruncate = customTextTruncation,
						})
						else nil,
				}
			)
			else nil,

		ContextualInfo = if FFlagUserTileShowShimmerWhenLoading and props.isContextualInfoLoading
			then React.createElement(View, {
				tag = `size-full-0 auto-y padding-xsmall {text2}`,
				LayoutOrder = 3,
			}, {
				ContextualInfoSkeleton = React.createElement(Skeleton, {
					Size = UDim2.new(xScale3, 0, 0, yOffset3),
					radius = Radius.Small,
				}),
			})
			else props.contextualInfo and (if props.contextualInfoIcon then React.createElement(View, {
				tag = {
					["row align-y-center gap-xsmall size-full-0 auto-y"] = true,
					["align-x-center"] = props.layoutMode == LayoutMode.compact,
					["align-x-left"] = props.layoutMode == LayoutMode.wide,
				},
				LayoutOrder = 3,
			}, {
				ContextualInfoIcon = React.createElement(Icon, {
					name = props.contextualInfoIcon,
					size = IconSize.XSmall,
					LayoutOrder = 1,
				}),
				ContextualInfoText = React.createElement(Text, {
					tag = { ["shrink auto-xy"] = true },
					fontStyle = props.contextualInfoStyle or tokens.Typography.BodySmall,
					TextTruncate = customTextTruncation,
					Text = props.contextualInfo,
					LayoutOrder = 2,
					RichText = true,
				}),
			}) else React.createElement(Text, {
				tag = {
					["size-full-0 auto-y"] = true,
					["text-align-x-center"] = props.layoutMode == LayoutMode.compact,
					["text-align-x-left"] = props.layoutMode == LayoutMode.wide,
				},
				fontStyle = props.contextualInfoStyle or tokens.Typography.BodySmall,
				TextTruncate = customTextTruncation,
				Text = props.contextualInfo,
				LayoutOrder = 3,
				RichText = true,
			})) or nil,

		ExtraInfo = if FFlagUserTileTitleStackAddExtraInfo and props.isExtraInfoLoading
			then React.createElement(View, {
				tag = `size-full-0 auto-y padding-xsmall {text2}`,
				LayoutOrder = 4,
			}, {
				ExtraInfoSkeleton = React.createElement(Skeleton, {
					Size = UDim2.new(xScale4, 0, 0, yOffset4),
					radius = Radius.Small,
				}),
			})
			elseif FFlagUserTileTitleStackAddExtraInfo and props.extraInfo
			then React.createElement(Text, {
				tag = {
					["size-full-0 auto-y"] = true,
					["text-align-x-center"] = props.layoutMode == LayoutMode.compact,
					["text-align-x-left"] = props.layoutMode == LayoutMode.wide,
				},
				fontStyle = props.extraInfoStyle or tokens.Typography.BodySmall,
				TextTruncate = customTextTruncation,
				Text = props.extraInfo,
				LayoutOrder = 4,
				RichText = true,
				onActivated = props.onExtraInfoClicked,
				stateLayer = if props.onExtraInfoClicked then {
					affordance = StateLayerAffordance.None,
				} else nil,
			})
			else nil,
	}

	if FFlagTrustedFriendStarEnabled and onTitleStackActivated then
		children.TitleStackButton = React.createElement(View, {
			tag = "size-full-0 auto-y col",
			LayoutOrder = 1,
			onActivated = onTitleStackActivated,
			selection = { Selectable = true },
			stateLayer = { affordance = StateLayerAffordance.None },
			testId = "--title-stack-button",
		}, {
			Title = children.Title,
			Subtitle = children.Subtitle,
		})
		children.Title = nil
		children.Subtitle = nil
	end

	return React.createElement(View, {
		tag = `{text3} auto-y col`,
		LayoutOrder = props.layoutOrder,
	}, children)
end

return TitleStack