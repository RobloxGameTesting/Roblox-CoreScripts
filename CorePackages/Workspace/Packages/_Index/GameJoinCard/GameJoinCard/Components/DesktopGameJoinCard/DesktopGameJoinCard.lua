local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent
local React = require(parent.React)
local useComposedRef = require(parent.ReactUtils).useComposedRef
local Foundation = require(parent.Foundation)

local useTokens = Foundation.Hooks.useTokens
local useScaledValue = Foundation.Hooks.useScaledValue
local useLocalization = require(parent.Localization).Hooks.useLocalization

local View = Foundation.View
local Text = Foundation.Text
local Image = Foundation.Image
local Icon = Foundation.Icon
local Button = Foundation.Button
local Skeleton = Foundation.Skeleton
local ButtonVariant = Foundation.Enums.ButtonVariant
local IconSize = Foundation.Enums.IconSize
local InputSize = Foundation.Enums.InputSize
local Radius = Foundation.Enums.Radius
local getBuilderIconForCurrentPlatform = Foundation.Utility.getBuilderIconForCurrentPlatform
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local ControlState = Foundation.Enums.ControlState

local AnalyticsConstants = require(script.Parent.Parent.Parent.Analytics.AnalyticsConstants)
local viewEDPsourceValues = AnalyticsConstants.viewEDPsourceValues
local viewProfileSourceValues = AnalyticsConstants.viewProfileSourceValues

local SharedFlags = require(parent.SharedFlags)
local FFlagBlockEDPClickthrough = SharedFlags.FFlagBlockEDPClickthrough
local FFlagJoinabilityCTARefactor = SharedFlags.FFlagJoinabilityCTARefactor
local FFlagCoplayHistoryGameJoinCard = SharedFlags.FFlagCoplayHistoryGameJoinCard
local FFlagJoinabilityCTAContextCopy = SharedFlags.FFlagJoinabilityCTAContextCopy
local FFlagDesktopGameJoinCardGamepadSupport = SharedFlags.FFlagDesktopGameJoinCardGamepadSupport
local FFlagConsoleOpenGameJoinCard = SharedFlags.FFlagConsoleOpenGameJoinCard
local FFlagGameJoinCardContent = SharedFlags.FFlagGameJoinCardContent
local FFlagLuaAppAddTestIdsForArrow = SharedFlags.FFlagLuaAppAddTestIdsForArrow
local FFlagSocialPlayIarcRatingLogo = SharedFlags.FFlagSocialPlayIarcRatingLogo

local FFlagExperienceGuidelinesRatingDisplayStore = require(parent.DataHydration.FFlagExperienceGuidelinesRatingDisplayStore)

local useGetFullRatingIcon = if FFlagSocialPlayIarcRatingLogo and FFlagExperienceGuidelinesRatingDisplayStore
	then require(parent.SocialCommon).Hooks.useGetFullRatingIcon
	else nil

local appendIarcRatingIcon = require(parent.SocialCommon).Components.appendIarcRatingIcon

local useGameJoinCardGamepadNavigation
local assignPrimaryFocusRef
if FFlagDesktopGameJoinCardGamepadSupport or FFlagConsoleOpenGameJoinCard then
	local useGameJoinCardGamepadNavigation2 = require(GameJoinCard.Hooks.useGameJoinCardGamepadNavigation)
	useGameJoinCardGamepadNavigation = useGameJoinCardGamepadNavigation2.useGameJoinCardGamepadNavigation
	assignPrimaryFocusRef = useGameJoinCardGamepadNavigation2.assignPrimaryFocusRef
end

local AgeCheckUpsellCTA = require(script.Parent.Parent.AgeCheckUpsellCTA)
local Types = require(GameJoinCard.Components.Actions.Types)
local buildJoinCardActionsComponent = require(GameJoinCard.Components.Actions.buildJoinCardActionsComponent)
local ContextCopyTextKeys = require(GameJoinCard.Components.Actions.ContextCopyTextKeys)

local v = if FFlagSocialPlayIarcRatingLogo and FFlagExperienceGuidelinesRatingDisplayStore then 300 else 260

local function DesktopGameJoinCard(props)
	local tokens = useTokens()
	local scaledValue = useScaledValue(v)
	local localization = useLocalization({
		isPlaying = "Feature.Friends.Text.IsPlaying",
		joinButton = "Feature.Profile.Action.JoinGame",
		chat = "Feature.Profile.Action.Chat",
		viewProfile = "Feature.Profile.Action.ViewProfile",
		playTogether = "Feature.GameJoin.Label.PlayTogether",
		playTogetherSoon = "Feature.GameJoin.Label.PlayTogetherSoon",
		differentServer = "Feature.GameJoin.Description.DifferentServer",
		played = "Feature.GameJoin.Label.Played",
	})
	local localization2 = if FFlagCoplayHistoryGameJoinCard then useLocalization(ContextCopyTextKeys) else nil

	local layoutOrder = props.layoutOrder
	local playerName = props.playerName
	local experienceName = props.experienceName
	local getFullRatingIcon
	local v2
	local size_ = 0
	if FFlagSocialPlayIarcRatingLogo then
		if useGetFullRatingIcon ~= nil then
			getFullRatingIcon, v2 = useGetFullRatingIcon(if props.isOpen then props.universeId else nil)
		end

		size_ = if props.isConsole then tokens.Size.Size_1500 else tokens.Size.Size_1300
	end
	local gameIconUrl = props.gameIconUrl
	local isLoading = props.isLoading
	local size_2 = if props.isConsole then tokens.Size.Size_1500 else tokens.Size.Size_1000
	local builderIcon = React.useMemo(function()
		return getBuilderIconForCurrentPlatform()
	end, {})

	local callback = React.useCallback(function()
		props.onViewExperienceDetails(viewEDPsourceValues.Thumbnail)
	end, { props })

	local callback2 = React.useCallback(function()
		props.onViewExperienceDetails(viewEDPsourceValues.Title)
	end, { props })

	local onActivated = React.useCallback(function()
		if props.onViewProfile then
			props.onViewProfile(viewProfileSourceValues.ViewProfileButton)
		end
	end, { props })

	local state, setState = React.useState(false)
	local onStateChanged = React.useCallback(function(p)
		setState(p == ControlState.Hover)
	end, {})
	local text = if state then `<u>{localization.viewProfile}</u>` else localization.viewProfile

	local isConsole = FFlagConsoleOpenGameJoinCard and props.isConsole
	local gameJoinCardGamepadNavigation
	if FFlagDesktopGameJoinCardGamepadSupport or FFlagConsoleOpenGameJoinCard then
		gameJoinCardGamepadNavigation = useGameJoinCardGamepadNavigation(props.onClose, props.isOpen ~= false)
	end
	local primaryButtonFocusRef
	if gameJoinCardGamepadNavigation ~= nil and FFlagDesktopGameJoinCardGamepadSupport and not props.isConsole then
		primaryButtonFocusRef = gameJoinCardGamepadNavigation.primaryButtonFocusRef
	end

	local rootRef
	if
		gameJoinCardGamepadNavigation ~= nil
		and (if props.isConsole then isConsole else FFlagDesktopGameJoinCardGamepadSupport)
	then
		rootRef = gameJoinCardGamepadNavigation.rootRef
	end

	local composedRef
	if FFlagDesktopGameJoinCardGamepadSupport or FFlagConsoleOpenGameJoinCard then
		composedRef = useComposedRef(rootRef, props.focusRootRef)
	end

	local ageCheckRequired = props.ageCheckRequired == true
	local joinCardActionsComponent = {}
	local v3
	if FFlagJoinabilityCTARefactor or FFlagGameJoinCardContent and props.content ~= nil then
		if props.areActionsLoading then
			joinCardActionsComponent.ActionsLoading = React.createElement(Skeleton, {
				Size = UDim2.new(1, 0, 0, tokens.Size.Size_600),
				radius = Radius.Medium,
				LayoutOrder = 1,
			})
		else
			local v4
			if primaryButtonFocusRef then
				v4 = assignPrimaryFocusRef(props.actions, primaryButtonFocusRef) or props.actions
			else
				v4 = props.actions
			end
			joinCardActionsComponent, v3 = buildJoinCardActionsComponent(
				v4,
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
						isLoading = props.isLoading,
						isDisabled = props.isDisabled,
						variant = props.variant,
						size = props.inputSize,
						width = props.width,
						tag = "align-x-center fill size-full-0",
						LayoutOrder = layoutOrder,
						testId = if FFlagLuaAppAddTestIdsForArrow then `--game-join-card-action-{props.id}` else nil,
					})
				end,
				if FFlagCoplayHistoryGameJoinCard then props.isCoplayInviteCard else nil
			)
		end
	end

	local v4 = (FFlagJoinabilityCTAContextCopy or FFlagCoplayHistoryGameJoinCard and props.isCoplayInviteCard == true)
		and not props.isConsole

	local createElement = React.createElement
	local props2 = {
		Size = UDim2.fromOffset(scaledValue, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = layoutOrder,
		backgroundStyle = if FFlagSocialPlayIarcRatingLogo
			then tokens.Color.OverMedia.OverMedia_100
			else tokens.Color.OverMedia.OverMedia_300,
		tag = "col gap-medium padding-large radius-medium stroke-thin stroke-muted",
		ref = if rootRef ~= nil then composedRef else props.focusRootRef,
		selectionGroup = if isConsole
			then {
				SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
				SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
				SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
				SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
			}
			else nil,
	}

	local gameInfoRow = React.createElement(
		View,
		{
			tag = "row gap-small items-center size-full-0 auto-y align-x-left",
			LayoutOrder = 1,
		},
		appendIarcRatingIcon(
			{
				GameIcon = if not isLoading
					then React.createElement(View, {
						Size = UDim2.fromOffset(size_2, size_2),
						LayoutOrder = 1,
						ClipsDescendants = true,
					}, {
						Media = if FFlagGameJoinCardContent and props.content then props.content.media else nil,
						Thumbnail = React.createElement(Image, {
							Image = gameIconUrl,
							Size = UDim2.fromScale(1, 1),
							ScaleType = Enum.ScaleType.Fit,
							tag = "radius-small",
							onActivated = if FFlagBlockEDPClickthrough or FFlagGameJoinCardContent and props.content ~= nil
								then nil
								else callback,

							stateLayer = if not FFlagBlockEDPClickthrough and (not FFlagGameJoinCardContent or props.content == nil) and props.onViewExperienceDetails
								then { affordance = StateLayerAffordance.None }
								else nil,
						}),
					})
					else React.createElement(Skeleton, {
						LayoutOrder = 1,
						Size = UDim2.fromOffset(size_2, size_2),
						radius = Radius.Small,
					}),
				TextContainer = React.createElement(View, {
					tag = "col size-full-0 auto-y gap-xxsmall shrink align-x-left items-start",
					LayoutOrder = 2,
					ZIndex = if FFlagSocialPlayIarcRatingLogo then 2 else nil,
					AutomaticSize = Enum.AutomaticSize.Y,
				}, {
					GameInfo = React.createElement(View, {
						tag = "col size-full-0 auto-y shrink align-x-left items-start",
						LayoutOrder = 1,
						AutomaticSize = Enum.AutomaticSize.Y,
					}, {
						GameTitle = if not isLoading
							then React.createElement(
								View,
								{
									tag = "row auto-y gap-xxsmall size-full-0 align-x-left align-y-center text-body-medium content-default text-align-x-left",
									LayoutOrder = 1,
								},
								{
									PlayerName = React.createElement(Text, {
										Text = playerName,
										tag = "shrink auto-xy text-body-medium content-default text-no-wrap text-truncate-end text-align-x-left",
										LayoutOrder = 1,
									}),
									IsPlaying = React.createElement(Text, {
										Text = if FFlagGameJoinCardContent and props.content
											then props.content.activityText
											elseif FFlagCoplayHistoryGameJoinCard and props.isCoplayInviteCard
											then localization.played
											else localization.isPlaying,
										tag = "shrink-0 auto-xy text-body-medium content-default text-align-x-left",
										LayoutOrder = 2,
									}),
								}
							)
							else React.createElement(Skeleton, {
								Size = UDim2.new(
									0.7,
									0,
									0,
									tokens.Typography.BodyMedium.FontSize
								),
								radius = Radius.Small,
								LayoutOrder = 1,
							}),
						GameName = if not isLoading
							then React.createElement(View, {
								tag = "size-full-0 auto-y",
								LayoutOrder = 2,
								onActivated = if FFlagBlockEDPClickthrough or FFlagGameJoinCardContent and props.content ~= nil
									then nil
									else callback2,

								stateLayer = if FFlagBlockEDPClickthrough or FFlagGameJoinCardContent and props.content ~= nil
									then nil
									else { affordance = StateLayerAffordance.None },
							}, {
								Label = React.createElement(Text, {
									Text = experienceName,
									tag = "size-full-0 auto-y text-title-medium text-no-wrap text-align-x-left text-truncate-split content-emphasis",
									LayoutOrder = if FFlagSocialPlayIarcRatingLogo then 1 else nil,
								}),
							})
							else React.createElement(Skeleton, {
								Size = UDim2.new(
									0.5,
									0,
									0,
									tokens.Typography.TitleMedium.FontSize
								),
								radius = Radius.Small,
								LayoutOrder = 2,
							}),
					}),
					PlatformName = if props.isConsole
						then (if not isLoading then React.createElement(
							View,
							{
								LayoutOrder = 2,
								tag = "row align-x-left items-center gap-small size-full-0 auto-y",
								onActivated = props.onPlatformProfilePressed,
								selection = if props.onPlatformProfilePressed then { Selectable = true } else nil,
								stateLayer = if props.onPlatformProfilePressed
									then { affordance = StateLayerAffordance.Background }
									else nil,
							},
							{
								PlatformLogo = React.createElement(
									View,
									{ tag = "auto-xy shrink", LayoutOrder = 1 },
									{
										LogoImage = React.createElement(Icon, {
											name = builderIcon,
											size = IconSize.XSmall,
										}),
									}
								),
								PlatformNameLabel = React.createElement(Text, {
									Text = props.consolePlatformLabel,
									tag = "fill shrink auto-y text-body-small content-default text-no-wrap text-truncate-end text-align-x-left",
									LayoutOrder = 2,
								}),
							}
						) else React.createElement(Skeleton, {
							Size = UDim2.new(
								0.6,
								0,
								0,
								tokens.Typography.BodySmall.FontSize
							),
							radius = Radius.Small,
							LayoutOrder = 2,
						}))
						else nil,
				}),
			},
			if isLoading then nil else getFullRatingIcon,
			v2,
			size_
		)
	)
	local ctaContext
	if v4 and v3 ~= nil then
		ctaContext = React.createElement(
			View,
			{ tag = "col align-x-left items-start gap-xxsmall size-full-0 auto-y", LayoutOrder = 2 },
			{
				CtaContextTitle = React.createElement(Text, {
					Text = v3.title,
					tag = "auto-xy text-body-medium text-align-x-left content-emphasis",
					LayoutOrder = 1,
				}),
				CtaContextSubtitle = if v3.subtitle ~= nil
					then React.createElement(Text, {
						Text = v3.subtitle,
						tag = "auto-xy text-label-small text-align-x-left content-muted",
						LayoutOrder = 2,
					})
					else nil,
			}
		)
	end

	local actions

	if props.isConsole then
		actions = nil
	else
		local reactCreateElement = React.createElement

		local props3 = { tag = "col gap-small size-full-0 auto-y", LayoutOrder = 3 }

		local children

		if FFlagJoinabilityCTARefactor or FFlagGameJoinCardContent and props.content ~= nil then
			children = joinCardActionsComponent
		else
			children = {
				JoinButton = if ageCheckRequired
					then React.createElement(AgeCheckUpsellCTA, {
						onUnlockPressed = props.onAgeCheckPressed or function() end,
						LayoutOrder = 1,
						focusRef = primaryButtonFocusRef,
					})
					else React.createElement(Button, {
						ref = primaryButtonFocusRef,
						text = localization.joinButton,
						onActivated = props.onJoin,
						isLoading = isLoading,
						variant = ButtonVariant.Emphasis,
						size = InputSize.Medium,
						tag = "align-x-center fill size-full-0",
						width = UDim.new(1, 0),
						LayoutOrder = 1,
						testId = FFlagLuaAppAddTestIdsForArrow and "--game-join-card-action-JoinExperience" or nil,
					}),

				ChatButton = if props.onChat ~= nil
					then React.createElement(Button, {
						text = localization.chat,
						onActivated = props.onChat,
						variant = ButtonVariant.Standard,
						size = InputSize.Medium,
						tag = "align-x-center fill size-full-0",
						width = UDim.new(1, 0),
						LayoutOrder = 2,
					})
					else nil,

				ViewProfileButton = if props.onViewProfile ~= nil
					then React.createElement(
						View,
						{
							Size = UDim2.new(1, 0, 0, tokens.Size.Size_600),
							tag = "row align-x-center align-y-center",
							onActivated = onActivated,
							onStateChanged = onStateChanged,
							stateLayer = { affordance = StateLayerAffordance.None },
							LayoutOrder = 3,
							testId = FFlagLuaAppAddTestIdsForArrow and "--game-join-card-action-ViewProfile" or nil,
						},
						{
							Label = React.createElement(Text, {
								Text = text,
								RichText = true,
								tag = "auto-xy text-title-medium text-align-x-center content-emphasis",
							}),
						}
					)
					else nil,
			}
		end

		actions = reactCreateElement(View, props3, children)
	end

	local children = {
		GameInfoRow = gameInfoRow,
		CtaContext = ctaContext,
		Actions = actions,
	}
	local gameJoinCard = createElement(View, props2, children)

	return React.createElement(Foundation.Popover.Root, { isOpen = props.isOpen }, {
		Anchor = React.createElement(Foundation.Popover.Anchor, { anchorRef = props.anchorRef }),
		Content = React.createElement(Foundation.Popover.Content, {
			align = Foundation.Enums.PopoverAlign.Center,
			side = if props.isConsole
				then {
					position = Foundation.Enums.PopoverSide.Bottom,
					offset = tokens.Padding.Small,
				}
				else Foundation.Enums.PopoverSide.Bottom,
			radius = Foundation.Enums.Radius.Medium,
			hasArrow = false,
			backgroundStyle = tokens.Color.None,
			onPressedOutside = props.onClose,
		}, { GameJoinCard = gameJoinCard }),
	})
end

return DesktopGameJoinCard