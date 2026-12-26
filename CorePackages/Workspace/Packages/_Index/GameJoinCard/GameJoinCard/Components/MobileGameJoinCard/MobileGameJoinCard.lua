local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local UserTile = require(parent.UserTile)
local userTile = UserTile.UserTile
local LayoutMode = UserTile.LayoutMode

local OverlayProvider = Foundation.OverlayProvider
local Sheet = Foundation.Sheet
local View = Foundation.View
local Text = Foundation.Text
local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize

local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local Image = Foundation.Image
local Skeleton = Foundation.Skeleton
local useTokens = Foundation.Hooks.useTokens
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance

local GuiService = game:GetService("GuiService")

local AnalyticsConstants = require(script.Parent.Parent.Parent.Analytics.AnalyticsConstants)
local viewEDPsourceValues = AnalyticsConstants.viewEDPsourceValues
local viewProfileSourceValues = AnalyticsConstants.viewProfileSourceValues
local CtaType = AnalyticsConstants.CtaType
local useJoinCardCtaLoadTime = require(script.Parent.Parent.Parent.Analytics.useJoinCardCtaLoadTime)

local VideoUtils = require(parent.VideoUtils)

local SharedFlags = require(parent.SharedFlags)
local FFlagMobileGameJoinCardGamepadSupport = SharedFlags.FFlagMobileGameJoinCardGamepadSupport
local FFlagGameJoinCardOptionalActions = SharedFlags.FFlagGameJoinCardOptionalActions
local FFlagGameJoinCardContent = SharedFlags.FFlagGameJoinCardContent
local FFlagLuaAppAddTestIdsForArrow = SharedFlags.FFlagLuaAppAddTestIdsForArrow
local FFlagSocialPlayIarcRatingLogo = SharedFlags.FFlagSocialPlayIarcRatingLogo

local FFlagExperienceGuidelinesRatingDisplayStore = require(parent.DataHydration.FFlagExperienceGuidelinesRatingDisplayStore)

local useGetFullRatingIcon = if FFlagSocialPlayIarcRatingLogo and FFlagExperienceGuidelinesRatingDisplayStore
	then require(parent.SocialCommon).Hooks.useGetFullRatingIcon
	else nil

local SocialCommon = require(parent.SocialCommon)
local appendIarcRatingIcon = SocialCommon.Components.appendIarcRatingIcon

local function readMinimizedRatingIcon(universeId: string?) -- 1 equivalent call inferred from this helper
	if useGetFullRatingIcon == nil then
		return nil, nil
	end
	return useGetFullRatingIcon(universeId)
end

local useGameJoinCardGamepadNavigation
local assignPrimaryFocusRef
if FFlagMobileGameJoinCardGamepadSupport then
	local useGameJoinCardGamepadNavigation2 = require(GameJoinCard.Hooks.useGameJoinCardGamepadNavigation)
	useGameJoinCardGamepadNavigation = useGameJoinCardGamepadNavigation2.useGameJoinCardGamepadNavigation
	assignPrimaryFocusRef = useGameJoinCardGamepadNavigation2.assignPrimaryFocusRef
end

local AgeCheckUpsellCTA = require(script.Parent.Parent.AgeCheckUpsellCTA)
local JoinCardBannerVideoContainer = require(script.Parent.JoinCardBannerVideo.JoinCardBannerVideoContainer)
local GameJoinCardTTI = require(script.Parent.Parent.Parent.Telemetry.GameJoinCardTTI)
local FFlagMobileGameJoinCardThumbnail = require(script.Parent.Parent.Parent.Flags.FFlagMobileGameJoinCardThumbnail)
local defineFastFlag = game:DefineFastFlag("MobileGameJoinCardHideUserAvatar", false)

local defineFastFlag2 = game:DefineFastFlag("MobileGameJoinCardShowExperienceNameOnly", false)
local FFlagMobileGameJoinCardEDPFromTitle = require(GameJoinCard.Flags.FFlagMobileGameJoinCardEDPFromTitle)
local FFlagMobileGameJoinCardTrapGamepadFocus = require(GameJoinCard.Flags.FFlagMobileGameJoinCardTrapGamepadFocus)

local selectionGroup = if FFlagMobileGameJoinCardTrapGamepadFocus
	then {
		SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
		SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
		SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
		SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
	}
	else nil
local testId = FFlagMobileGameJoinCardTrapGamepadFocus and "mobile-game-join-card-selection" or nil
local FFlagMobileGameJoinCardEDPFromThumbnail = require(GameJoinCard.Flags.FFlagMobileGameJoinCardEDPFromThumbnail)
local FFlagMobileGameJoinCardVideo = require(parent.SharedFlags).FFlagMobileGameJoinCardVideo
local defineFastFlag3 = game:DefineFastFlag("MobileGameCardDontShowChatWith", false)
local FFlagJoinabilityCTARefactor = require(parent.SharedFlags).FFlagJoinabilityCTARefactor
local FFlagCoplayHistoryGameJoinCard = SharedFlags.FFlagCoplayHistoryGameJoinCard
local FFlagJoinabilityCTAContextCopy = require(parent.SharedFlags).FFlagJoinabilityCTAContextCopy
local Types = require(GameJoinCard.Components.Actions.Types)
local buildJoinCardActionsComponent = require(GameJoinCard.Components.Actions.buildJoinCardActionsComponent)
local ContextCopyTextKeys = require(GameJoinCard.Components.Actions.ContextCopyTextKeys)
local userCtaAction = require(parent.UserCtaCommon).Enums.UserCtaAction

local function MobileGameJoinCard(props)
	local tokens = useTokens()
	local minimizedRatingIcon
	local v
	if FFlagSocialPlayIarcRatingLogo then
		minimizedRatingIcon, v = readMinimizedRatingIcon(props.universeId) -- inferred equivalent call
	end
	local state, setState = React.useState(false)
	local state2, setState2
	if FFlagMobileGameJoinCardThumbnail then
		state2, setState2 = React.useState(false)
	end
	local gui, setGui = React.useState(nil)

	local overlay = Foundation.Hooks.useOverlay()
	local flag = not overlay or overlay.AbsoluteSize.X > overlay.AbsoluteSize.Y
	local flag2 = not (GuiService.ViewportDisplaySize == Enum.DisplaySize.Small and not flag)
	local thumbnailImageUrl = props.thumbnailImageUrl
	local content = if FFlagGameJoinCardContent then props.content else nil

	local gameJoinCardGamepadNavigation
	if FFlagMobileGameJoinCardGamepadSupport then
		gameJoinCardGamepadNavigation = useGameJoinCardGamepadNavigation(
			props.onClose,
			props.isNavigationFocused ~= false
		)
	end

	local rootRef = if gameJoinCardGamepadNavigation then gameJoinCardGamepadNavigation.rootRef else nil
	local primaryButtonFocusRef
	if gameJoinCardGamepadNavigation then
		primaryButtonFocusRef = gameJoinCardGamepadNavigation.primaryButtonFocusRef
	end

	local onLoaded = React.useCallback(
		function(assetFetchStatus)
			if assetFetchStatus == Enum.AssetFetchStatus.Success then
				setState(true)
				if content ~= nil or FFlagGameJoinCardOptionalActions and props.disableAppTelemetry then
					return
				end
				GameJoinCardTTI.trackBannerLoaded()
			end
		end,
		{
			content ~= nil,
			if FFlagGameJoinCardOptionalActions then props.disableAppTelemetry else nil,
		}
	)
	local onLoaded2
	if FFlagMobileGameJoinCardThumbnail then
		onLoaded2 = React.useCallback(function(assetFetchStatus)
			if assetFetchStatus == Enum.AssetFetchStatus.Success then
				setState2(true)
			end
		end, {})
	end
	local v2 = FFlagMobileGameJoinCardThumbnail and thumbnailImageUrl ~= nil and not state
	local v3
	if content ~= nil then
		v3 = false
	elseif FFlagMobileGameJoinCardThumbnail then
		v3 = not state and not state2
	else
		v3 = not state
	end
	local minimizedRatingIcon2 = if content ~= nil or v3 then nil else minimizedRatingIcon

	React.useEffect(
		function()
			if content ~= nil or FFlagGameJoinCardOptionalActions and props.disableAppTelemetry then
				return
			end
			GameJoinCardTTI.trackCardMounted()
		end,
		{
			content ~= nil,
			if FFlagGameJoinCardOptionalActions then props.disableAppTelemetry else nil,
		}
	)

	local callback = React.useCallback(function()
		if FFlagGameJoinCardOptionalActions and props.onViewProfile == nil then
			return
		end
		props.onViewProfile(viewProfileSourceValues.UserTile)
	end, { props })

	local onActivated = React.useCallback(function()
		if FFlagGameJoinCardOptionalActions and props.onViewProfile == nil then
			return
		end
		props.onViewProfile(viewProfileSourceValues.ViewProfileButton)
	end, { props })

	local v4 = if FFlagMobileGameJoinCardEDPFromThumbnail
		then React.useCallback(function()
			if FFlagGameJoinCardOptionalActions and props.onViewExperienceDetails == nil then
				return
			end
			props.onViewExperienceDetails(viewEDPsourceValues.Thumbnail)
		end, { props.onViewExperienceDetails })
		else nil

	local v5 = if FFlagMobileGameJoinCardEDPFromTitle
		then React.useCallback(function()
			if FFlagGameJoinCardOptionalActions and props.onViewExperienceDetails == nil then
				return
			end
			props.onViewExperienceDetails(viewEDPsourceValues.Title)
		end, { props.onViewExperienceDetails })
		else nil

	local product = tokens.Typography.TitleMedium.FontSize * tokens.Typography.TitleMedium.LineHeight

	local yOffset = product
		+ tokens.Typography.BodyMedium.FontSize * tokens.Typography.BodyMedium.LineHeight
		+ tokens.Padding.Small
	local yOffset2 = 88 + yOffset

	local found = false
	if FFlagJoinabilityCTARefactor then
		for _, action in props.actions do
			if action.id == userCtaAction.UnlockExperience then
				found = true
				break
			end
		end
	end

	local v6 = if FFlagJoinabilityCTARefactor then found else props.ageCheckRequired == true
	useJoinCardCtaLoadTime({
		isLoading = props.isLoading or FFlagJoinabilityCTARefactor and props.areActionsLoading == true,
		ctaType = if v6 then CtaType.AgeCheckUnlock else CtaType.Join,
		wasCached = props.wasPlayabilityCached,
		isDisabled = if content ~= nil then true
			elseif FFlagGameJoinCardOptionalActions then props.disableAppTelemetry
			else nil,
	})

	local localization = useLocalization({
		playingExperience = {
			"Feature.Profile.Label.PlayingExperience",
			experienceName = props.experienceName,
		},
		userIsPlayingExperience = {
			"Feature.Profile.Label.UserIsPlayingExperience",
			userName = props.playerName,
			experienceName = props.experienceName,
		},
		playedExperience = if FFlagCoplayHistoryGameJoinCard
			then {
				"Feature.GameJoin.Label.PlayedExperience",
				experienceName = props.experienceName,
			}
			else nil,

		userPlayedExperience = if FFlagCoplayHistoryGameJoinCard
			then {
				"Feature.GameJoin.Label.UserPlayedExperience",
				userName = props.playerName,
				experienceName = props.experienceName,
			}
			else nil,
		join = "Feature.Profile.Action.JoinGame",
		viewProfile = "Feature.Profile.Action.ViewProfile",
		chat = "Feature.Profile.Action.Chat",

		chatWithName = {
			"Feature.Home.PeopleList.ChatWith",
			username = props.playerName,
		},
		playTogether = "Feature.GameJoin.Label.PlayTogether",
		playTogetherSoon = "Feature.GameJoin.Label.PlayTogetherSoon",
		differentServer = "Feature.GameJoin.Description.DifferentServer",
	})
	local localization2 = if FFlagCoplayHistoryGameJoinCard then useLocalization(ContextCopyTextKeys) else nil

	local joinCardActionsComponent = {}
	local v7
	if FFlagJoinabilityCTARefactor or content ~= nil then
		if props.areActionsLoading then
			joinCardActionsComponent.ActionsLoading = React.createElement(Skeleton, {
				Size = UDim2.new(1, 0, 0, tokens.Size.Size_600),
				LayoutOrder = 1,
			})
		else
			local v8
			if primaryButtonFocusRef then
				v8 = assignPrimaryFocusRef(props.actions, primaryButtonFocusRef) or props.actions
			else
				v8 = props.actions
			end
			joinCardActionsComponent, v7 = buildJoinCardActionsComponent(
				v8,
				if FFlagCoplayHistoryGameJoinCard then localization2 else {
					playTogether = localization.playTogether,
					playTogetherSoon = localization.playTogetherSoon,
					differentServer = localization.differentServer,
				},
				props.onClose,
				function(props, layoutOrder)
					return React.createElement(Button, {
						ref = props.focusRef,
						text = props.text,
						onActivated = function()
							props.onActivated()
						end,
						variant = props.variant,
						size = props.inputSize,
						isLoading = props.isLoading,
						isDisabled = props.isDisabled,
						width = props.width,
						LayoutOrder = layoutOrder,
						testId = if FFlagLuaAppAddTestIdsForArrow then `--game-join-card-action-{props.id}` else nil,
					})
				end,
				if FFlagCoplayHistoryGameJoinCard then props.isCoplayInviteCard else nil
			)
		end
	end

	local v8 = FFlagJoinabilityCTAContextCopy or FFlagCoplayHistoryGameJoinCard and props.isCoplayInviteCard == true

	local createElement = React.createElement
	local props2 = {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ref = setGui,
	}
	local sheetProvider = gui
	if sheetProvider then
		local reactCreateElement = React.createElement
		local props3 = { gui = gui }
		local createElement2 = React.createElement
		local root = Sheet.Root
		local props4 = {
			preferCenterSheet = true,
			onClose = props.onClose,
			ref = if FFlagMobileGameJoinCardGamepadSupport then rootRef else nil,
		}
		local createElement3 = React.createElement
		local sheetContent = Sheet.Content

		local bottomPadding
		if flag2 then
			bottomPadding = React.createElement("UIPadding", {
				PaddingBottom = UDim.new(0, tokens.Padding.Medium),
			})
		end

		local createElement4 = React.createElement
		local props5 = {
			tag = "col gap-medium size-full-0 auto-y",
			testId = testId,
			selectionGroup = selectionGroup,
		}
		local bannerImageContainer = React.createElement(View, {
			tag = "size-full-0",
			Size = if defineFastFlag then UDim2.new(1, 0, 0, 187 - tokens.Padding.XLarge) else UDim2.new(1, 0, 0, 111),
			LayoutOrder = 1,
		}, {
			BannerImageClipper = React.createElement(
				View,
				{
					tag = "clip",
					Position = UDim2.new(0, -tokens.Padding.XLarge, 0, -tokens.Padding.XLarge),

					Size = UDim2.new(1, tokens.Padding.XLarge * 2, 0, 187),
				},
				appendIarcRatingIcon(
					{
						BannerImageCanvas = React.createElement("CanvasGroup", {
							Size = UDim2.new(1, 0, 0, 202),
							BackgroundTransparency = 1,
							GroupTransparency = 0,
						}, {
							Corner = React.createElement("UICorner", {
								CornerRadius = UDim.new(0, 15),
							}),
							BannerImage = React.createElement(Image, {
								BackgroundTransparency = 1,
								Image = props.bannerImageUrl,
								Size = UDim2.fromScale(1, 1),
								ScaleType = Enum.ScaleType.Crop,
								ZIndex = if FFlagMobileGameJoinCardThumbnail then 3 else 2,
								onLoaded = onLoaded,
								onActivated = if content ~= nil or FFlagGameJoinCardOptionalActions and props.onViewExperienceDetails == nil
									then nil
									elseif FFlagMobileGameJoinCardEDPFromThumbnail and state then v4
									else nil,

								stateLayer = if content ~= nil or FFlagGameJoinCardOptionalActions and props.onViewExperienceDetails == nil
									then nil
									elseif FFlagMobileGameJoinCardEDPFromThumbnail and state
									then { affordance = StateLayerAffordance.None }
									else nil,
							}),

							BannerThumbnail = if v2
								then React.createElement(Image, {
									BackgroundTransparency = 1,
									Image = thumbnailImageUrl,
									Size = UDim2.fromScale(1, 1),
									ScaleType = Enum.ScaleType.Crop,
									ZIndex = 2,
									onLoaded = onLoaded2,
								})
								else nil,

							Media = if content
								then React.createElement(
									View,
									{ tag = "size-full", ZIndex = 4 },
									{ Content = content.media }
								)
								else nil,
							BannerSkeleton = if v3
								then React.createElement(Skeleton, {
									Size = UDim2.fromScale(1, 1),
									ZIndex = 1,
								})
								else nil,
						}),

						BannerVideo = if FFlagMobileGameJoinCardVideo and props.bannerVideoId
							then React.createElement(JoinCardBannerVideoContainer, {
								videoId = props.bannerVideoId,
								videoPlaybackContext = props.bannerVideoPlaybackContext,
								universeId = props.universeId,
								Size = UDim2.new(1, 0, 0, 202),
								cornerRadius = 15,
								ZIndex = 2,
								onActivated = if FFlagMobileGameJoinCardEDPFromThumbnail then v4 else nil,
							})
							else nil,
					},
					minimizedRatingIcon2,
					v,
					tokens.Size.Size_1300,
					if minimizedRatingIcon2 ~= nil then {
						AnchorPoint = Vector2.new(1, 1),
						Position = UDim2.new(1, -tokens.Padding.Medium, 1, -tokens.Padding.Medium),
						ZIndex = 5,
					} else nil
				)
			),
		})

		local userTileWrapper
		if props.userId then
			userTileWrapper = React.createElement(View, {
				Size = if defineFastFlag2 or content ~= nil
					then UDim2.new(
						1,
						0,
						0,
						if content ~= nil then yOffset else product
					)
					elseif defineFastFlag then UDim2.new(1, 0, 0, yOffset)
					else UDim2.new(1, 0, 0, yOffset2),
				ZIndex = 2,
				LayoutOrder = 2,
			}, {
				Tile = if defineFastFlag2 or content ~= nil
					then React.createElement(
						View,
						{
							tag = content ~= nil and "col align-x-center align-y-center gap-small size-full"
								or "row align-x-center align-y-center size-full",

							onActivated = if content ~= nil or FFlagGameJoinCardOptionalActions and props.onViewExperienceDetails == nil
								then nil
								elseif FFlagMobileGameJoinCardEDPFromTitle then v5
								else nil,

							stateLayer = if content ~= nil or FFlagGameJoinCardOptionalActions and props.onViewExperienceDetails == nil
								then nil
								elseif FFlagMobileGameJoinCardEDPFromTitle
								then { affordance = StateLayerAffordance.None }
								else nil,
						},
						{
							ExperienceText = React.createElement(Text, {
								tag = "shrink auto-xy text-align-x-center content-emphasis",
								fontStyle = tokens.Typography.TitleMedium,
								Text = if content then content.title else props.experienceName,
								LayoutOrder = 1,
								RichText = true,
								TextTruncate = Enum.TextTruncate.AtEnd,
							}),
							Subtitle = if content
								then React.createElement(Text, {
									tag = "shrink auto-xy text-align-x-center content-default",
									fontStyle = tokens.Typography.BodyMedium,
									Text = content.subtitle,
									LayoutOrder = 2,
									TextTruncate = Enum.TextTruncate.AtEnd,
								})
								else nil,
						}
					)
					elseif defineFastFlag then React.createElement(
						View,
						{ tag = "col align-x-center align-y-center size-full" },
						{
							CombinedText = React.createElement(Text, {
								tag = "shrink auto-xy text-wrap text-align-x-center content-default",
								fontStyle = tokens.Typography.BodyMedium,
								Text = if FFlagCoplayHistoryGameJoinCard and props.isCoplayInviteCard
									then localization.userPlayedExperience
									else localization.userIsPlayingExperience,
								LayoutOrder = 1,
								RichText = true,
							}),
						}
					)
					else React.createElement(userTile, {
						userId = props.userId,
						title = props.playerName,
						subtitle = if FFlagCoplayHistoryGameJoinCard and props.isCoplayInviteCard
							then localization.playedExperience
							else localization.playingExperience,
						layoutMode = LayoutMode.compact,
						avatarSize = UDim2.fromOffset(88, 88),
						backplateStyle = tokens.Color.Surface.Surface_100,
						onActivated =
							if FFlagGameJoinCardOptionalActions and props.onViewProfile == nil then nil else callback,

						selectable =
							if FFlagGameJoinCardOptionalActions and props.onViewProfile == nil then false else nil,
					}),
			})
		end

		local ctaContext
		if v8 and v7 ~= nil then
			ctaContext = React.createElement(
				View,
				{ tag = "col align-x-center items-center gap-xxsmall size-full-0 auto-y", LayoutOrder = 3 },
				{
					CtaContextTitle = React.createElement(Text, {
						Text = v7.title,
						tag = "auto-xy text-body-medium text-align-x-center content-emphasis",
						LayoutOrder = 1,
					}),
					CtaContextSubtitle = if v7.subtitle ~= nil
						then React.createElement(Text, {
							Text = v7.subtitle,
							tag = "auto-xy text-label-small text-align-x-center content-muted",
							LayoutOrder = 2,
						})
						else nil,
				}
			)
		end

		local createElement5 = React.createElement

		local props6 = {
			tag = "col gap-small size-full-0 auto-y",
			LayoutOrder = if v8 and v7 ~= nil then 4 else 3,
		}
		local children

		if FFlagJoinabilityCTARefactor or content ~= nil then
			children = joinCardActionsComponent
		else
			children = {
				PrimaryButton = if v6
					then React.createElement(AgeCheckUpsellCTA, {
						onUnlockPressed = props.onAgeCheckPressed or function() end,
						LayoutOrder = 1,
						focusRef = if FFlagMobileGameJoinCardGamepadSupport then primaryButtonFocusRef else nil,
					})
					else React.createElement(Button, {
						ref = if FFlagMobileGameJoinCardGamepadSupport then primaryButtonFocusRef else nil,

						text = localization.join,
						onActivated = props.onJoin,
						variant = ButtonVariant.Emphasis,
						inputSize = InputSize.Medium,
						isLoading = props.isLoading,
						isDisabled = not props.isInExperience,
						width = UDim.new(1, 0),
						LayoutOrder = 1,
						testId = FFlagLuaAppAddTestIdsForArrow and "--game-join-card-action-JoinExperience" or nil,
					}),

				ChatButton = if props.canUsePlatformChat
					then React.createElement(Button, {
						text = if defineFastFlag2 and not defineFastFlag3
							then localization.chatWithName
							else localization.chat,
						onActivated = props.onChat,
						variant = ButtonVariant.Standard,
						inputSize = InputSize.Medium,
						width = UDim.new(1, 0),
						LayoutOrder = 2,
					})
					else nil,

				SecondaryButton = if FFlagGameJoinCardOptionalActions and props.onViewProfile == nil
					then nil
					else React.createElement(Button, {
						text = localization.viewProfile,
						onActivated = onActivated,
						variant = ButtonVariant.Utility,
						inputSize = InputSize.Medium,
						width = UDim.new(1, 0),
						LayoutOrder = 3,
						testId = FFlagLuaAppAddTestIdsForArrow and "--game-join-card-action-ViewProfile" or nil,
					}),
			}
		end

		local children2 = {
			BannerImageContainer = bannerImageContainer,
			UserTileWrapper = userTileWrapper,
			CtaContext = ctaContext,
			Buttons = createElement5(View, props6, children),
		}
		local children3 = {
			BottomPadding = bottomPadding,
			Layout = createElement4(View, props5, children2),
		}
		local children4 = {
			Content = createElement3(sheetContent, nil, children3),
		}
		local children5 = {
			SheetRoot = createElement2(root, props4, children4),
		}
		sheetProvider = reactCreateElement(OverlayProvider, props3, children5)
	end

	local children = { SheetProvider = sheetProvider }
	return createElement("Frame", props2, children)
end

return MobileGameJoinCard