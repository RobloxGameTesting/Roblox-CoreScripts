local InterstitialAdPlayer = script:FindFirstAncestor("InterstitialAdPlayer")
local parent = InterstitialAdPlayer.Parent

local VideoPlayer = require(parent.VideoPlayer)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local Responsive = require(parent.Responsive)

local AdSession = require(InterstitialAdPlayer.AdSession)
local EndCard = require(InterstitialAdPlayer.Components.EndCard)
local AdMenu = require(InterstitialAdPlayer.Components.AdMenu)
local OverMediaControls = require(InterstitialAdPlayer.Components.OverMediaControls)
local PlaybackToggleIndicator = require(InterstitialAdPlayer.Components.PlaybackToggleIndicator)
local PlusUpsell = require(InterstitialAdPlayer.PlusUpsell)
local ReportAdDialog = require(InterstitialAdPlayer.Components.ReportAdDialog)
local ReportAdErrorBoundary = require(InterstitialAdPlayer.Components.ReportAdErrorBoundary)
local WhyThisAdDialog = require(InterstitialAdPlayer.Components.WhyThisAdDialog)
local types = require(InterstitialAdPlayer.types)

local FFlagLuaAppInterstitialAdPlusUpsell = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdPlusUpsell)

local Badge = Foundation.Badge
local IconButton = Foundation.IconButton
local Menu = Foundation.Menu
local Progress = Foundation.Progress
local View = Foundation.View
local BadgeShape = Foundation.Enums.BadgeShape
local BadgeVariant = Foundation.Enums.BadgeVariant
local InputSize = Foundation.Enums.InputSize
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide
local ProgressShape = Foundation.Enums.ProgressShape
local ProgressSize = Foundation.Enums.ProgressSize
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local useTokens = Foundation.Hooks.useTokens
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local useFocusRoot = FocusNavigationUtils.useFocusRoot
local useLocalization = Localization.Hooks.useLocalization
local useMostRecentOrDefaultFocusBehavior = ReactFocusNavigation.useMostRecentOrDefaultFocusBehavior

local FFlagLuaAppInterstitialAdBadgeAfterFonts = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdBadgeAfterFonts)
local FFlagLuaAppInterstitialAdEndCard = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdEndCard)
local FFlagLuaAppInterstitialAdPlayerR1 = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdPlayerR1)
local FFlagLuaAppInterstitialAdPlayerR5 = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdPlayerR5)
local FFlagLuaAppInterstitialAdVideoUsage = VideoPlayer.FFlagLuaAppInterstitialAdVideoUsage
local FFlagLuaAppStudioPrerollAdSimulation = require(InterstitialAdPlayer.Flags.FFlagLuaAppStudioPrerollAdSimulation)

local vector2 = Vector2.new(320, 320)

local backgroundStyle = { Color3 = Color3.new(0, 0, 0), Transparency = 0 }

local internalVideoUsage =
	if FFlagLuaAppInterstitialAdVideoUsage then Enum.InternalVideoUsage:FromName("InterstitialAd") else nil

local ease = { duration = 0.4, easingStyle = Enum.EasingStyle.Sine }
local ease2 = { duration = 0.18, easingStyle = Enum.EasingStyle.Sine }

local selectionGroup = {
	SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
	SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
	SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
	SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
}

local function usePlusUpsellReachable(): boolean -- 2 equivalent calls inferred from this helper
	return Responsive.usePreferredInput() ~= Responsive.Input.Directional
end

local function InfoPanel(props)
	local tokens = useTokens()
	local view = props.view
	local localization = useLocalization({
		Ad = "Feature.NativeAds.Label.Ad",

		WhyThisAd = if FFlagLuaAppInterstitialAdPlayerR1 then nil else "CoreScripts.Ads.Label.WhyThisAd",
		ReportAd = if FFlagLuaAppInterstitialAdPlayerR1 then nil else "CoreScripts.Ads.Label.ReportAd",
		GoAdFree = FFlagLuaAppInterstitialAdPlusUpsell and "CoreScripts.Ads.Action.GoAdFree" or nil,
		SkipAd = "CoreScripts.Ads.Label.SkipAd",
		SkipIn = { "CoreScripts.Ads.Label.SkipIn", RBX_NUMBER = view.secondsUntilSkip },
		SkipToGameIn = if FFlagLuaAppInterstitialAdPlayerR1
			then { "CoreScripts.Ads.Label.SkipToGameIn", RBX_NUMBER = view.secondsUntilSkip }
			else nil,
	})

	local ref
	if FFlagLuaAppInterstitialAdPlayerR1 then
		ref = nil
	else
		ref = useFocusRoot({
			surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.ContextualMenu,
			isAutoFocusRoot = true,

			isFocusable = view.overlay == "Menu",
		})
	end

	local items
	if FFlagLuaAppInterstitialAdPlayerR1 then
		items = nil
	else
		items = {
			{ id = "WhyThisAd", icon = "circle-i", text = localization.WhyThisAd },
			{ id = "ReportAd", icon = "flag", text = localization.ReportAd },
		}
	end

	local plusUpsellReachable
	if FFlagLuaAppInterstitialAdPlusUpsell then
		plusUpsellReachable = usePlusUpsellReachable() -- inferred equivalent call
	end

	local v
	if FFlagLuaAppInterstitialAdPlayerR1 then
		if FFlagLuaAppInterstitialAdPlusUpsell and view.offersPlusUpsell and plusUpsellReachable then
			v = { id = "GoAdFree", icon = "roblox-plus", text = localization.GoAdFree }
		else
			v = nil
		end
	elseif items and FFlagLuaAppInterstitialAdPlusUpsell and view.offersPlusUpsell and plusUpsellReachable then
		table.insert(items, 1, { id = "GoAdFree", icon = "roblox-plus", text = localization.GoAdFree })
	end

	return React.createElement(View, {
		tag = "position-bottom-left anchor-bottom-left size-full-0 auto-y",
		backgroundStyle = tokens.Color.Surface.Surface_0,
		padding = {
			top = UDim.new(0, 48),
			bottom = UDim.new(0, tokens.Padding.XLarge),
			left = UDim.new(0, tokens.Padding.XLarge),
			right = UDim.new(0, tokens.Padding.XLarge),
		},
		layout = {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, tokens.Gap.Small),
		},
		ZIndex = 2,
	}, {
		Scrim = React.createElement("UIGradient", {
			Rotation = 90,
			Transparency =
				if FFlagLuaAppInterstitialAdPlayerR5 then NumberSequence.new(1, 0.2) else NumberSequence.new(1, 0.1),
		}),
		Top = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "row align-y-bottom gap-large size-full-0 auto-y" },
			{
				Information = React.createElement(
					View,
					{ LayoutOrder = 1, tag = "row align-y-center grow gap-small auto-y" },
					{
						Ad = if FFlagLuaAppInterstitialAdBadgeAfterFonts and not props.controlsVisible
							then nil
							else React.createElement(Badge, {
								text = localization.Ad,
								variant = BadgeVariant.Standard,
								shape = BadgeShape.Box,
							}),
					}
				),
				ActionRail = React.createElement(
					View,
					{ LayoutOrder = 2, tag = "col auto-xy" },
					{
						Mute = React.createElement(IconButton, {
							LayoutOrder = 1,
							testId = "interstitial-ad-player--mute",
							icon = view.muted and "speaker-slash" or "speaker",
							size = InputSize.Large,
							onActivated = props.onToggleMute,
						}),
						More = if FFlagLuaAppInterstitialAdPlayerR1
							then React.createElement(
								AdMenu.Menu,
								{
									LayoutOrder = 2,
									isOpen = view.overlay == "Menu",
									side = PopoverSide.Left,
									align = PopoverAlign.End,
									onOpenOverlay = props.onOpenOverlay,
									onClose = props.onCloseOverlay,
									leadingItems = if v then { v } else nil,
									onLeadingItemActivated = if FFlagLuaAppInterstitialAdPlusUpsell
										then function(kind: string)
											if kind == "GoAdFree" and props.onOpenPlusUpsell then
												props.onOpenPlusUpsell("menu")
											end
										end
										else nil,
								},
								{
									Button = React.createElement(IconButton, {
										testId = "interstitial-ad-player--more",
										icon = "three-dots-vertical",
										size = InputSize.Large,
										onActivated = props.onToggleMenu,
									}),
								}
							)
							else React.createElement(Menu, {
								LayoutOrder = 2,
								ref = ref,
								selectionGroup = selectionGroup,
								isOpen = view.overlay == "Menu",
								items = items,
								size = InputSize.Large,
								side = PopoverSide.Left,
								align = PopoverAlign.End,
								onPressedOutside = props.onCloseOverlay,
								onActivated = function(kind: string)
									if kind == "WhyThisAd" or kind == "ReportAd" then
										props.onOpenOverlay(kind)
									elseif
										FFlagLuaAppInterstitialAdPlusUpsell
										and kind == "GoAdFree"
										and props.onOpenPlusUpsell
									then
										props.onOpenPlusUpsell("menu")
									end
								end,
							}, {
								Button = React.createElement(IconButton, {
									testId = "interstitial-ad-player--more",
									icon = "three-dots-vertical",
									size = InputSize.Large,
									onActivated = props.onToggleMenu,
								}),
							}),
					}
				),
			}
		),

		ProgressRow = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "row align-y-center size-full-400" },
			{
				Progress = React.createElement(Progress, {
					shape = ProgressShape.Bar,
					size = ProgressSize.Small,
					width = UDim.new(1, 0),
					value = props.progress:map(function(value: number)
						return value * 100
					end),
				}),
			}
		),
		Actions = React.createElement(View, {
			LayoutOrder = 3,
			tag = {
				["row flex-x-between align-y-center size-full-0 auto-y"] = view.hasClickThrough,
				["row align-x-right align-y-center size-full-0 auto-y"] = not view.hasClickThrough,
			},
		}, {
			ClickOut = if view.hasClickThrough
				then React.createElement(OverMediaControls.ClickOutButton, {
					logo = props.advertiserLogo,
					ctaButtonType = props.ctaButtonType,
					onActivated = props.onClickOut,
				})
				else nil,

			Skip = if view.isSkippable
				then React.createElement(OverMediaControls.SkipButton, {
					text = if FFlagLuaAppInterstitialAdPlayerR1
						then (if view.canSkip then localization.SkipAd else localization.SkipToGameIn)
						elseif view.canSkip then localization.SkipAd
						else localization.SkipIn,
					isDisabled = not view.canSkip,
					onActivated = props.onSkip,
				})
				else nil,
		}),
	})
end

local function ReportAdFocusRoot(props)
	local tokens = useTokens()
	local ref = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isAutoFocusRoot = true,
	})
	return React.createElement(View, {
		testId = "interstitial-ad-player--report-ad",
		tag = "size-full",
		ZIndex = 5,
		backgroundStyle = tokens.Color.Common.Backdrop,
		onActivated = function() end,
		stateLayer = { affordance = StateLayerAffordance.None },
		selection = { Selectable = false },
		ref = ref,
	}, props.children)
end

local function InterstitialAdPlayerView(props)
	local view = props.view
	local video = props.video

	local focusRoot = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
		isAutoFocusRoot = true,

		isFocusable = if FFlagLuaAppInterstitialAdEndCard
			then (view.overlay == nil or view.overlay == "Browser") and not view.showsEndCard
			else view.overlay == nil or view.overlay == "Browser",
		shouldRestoreFocus = false,
	})
	local ref, ref2 = useMostRecentOrDefaultFocusBehavior(focusRoot)

	local plusUpsellReachable
	if FFlagLuaAppInterstitialAdPlusUpsell then
		plusUpsellReachable = usePlusUpsellReachable() -- inferred equivalent call
	end

	local goAdFree
	if FFlagLuaAppInterstitialAdPlusUpsell then
		goAdFree = useLocalization({ GoAdFree = "CoreScripts.Ads.Action.GoAdFree" }).GoAdFree
	end
	local v = if FFlagLuaAppInterstitialAdPlusUpsell
		then view.showsPlusUpsellChip == true and plusUpsellReachable == true
		else nil

	if FFlagLuaAppInterstitialAdPlusUpsell then
		React.useEffect(function()
			if v and props.onPlusUpsellChipShown then
				props.onPlusUpsellChipShown()
			end
		end, { v, props.onPlusUpsellChipShown })
	end

	local controls = React.createElement(View, {
		tag = "size-full",
		ZIndex = 2,
		Visible = props.controlsVisible,
		ref = ref2,
		selectionGroup = selectionGroup,
	}, {
		TapToPause = React.createElement(View, {
			ref = ref,
			testId = "interstitial-ad-player--tap",
			tag = "size-full",
			ZIndex = 1,
			onActivated = props.onTogglePause,
			stateLayer = { affordance = StateLayerAffordance.None },
		}),
		PlaybackToggle = React.createElement(PlaybackToggleIndicator, {
			isPlaying = not view.userPaused,
			toggleCount = view.toggleCount,
			startPauseButtonShows = if FFlagLuaAppInterstitialAdPlayerR5 then view.showsPauseButton == true else nil,
		}),

		PauseButton = if FFlagLuaAppInterstitialAdPlayerR5
			then React.createElement(View, {
				tag = "position-center-center anchor-center-center auto-xy",
				ZIndex = 2,
				Visible = view.showsPauseButton == true,
			}, {
				Pause = React.createElement(OverMediaControls.PauseButton, { fade = props.pauseButtonFade }),
			})
			else nil,

		JoiningServer = if FFlagLuaAppInterstitialAdPlayerR1
			then nil
			else React.createElement(OverMediaControls.Fade, {
				tag = "position-top-center anchor-top-center size-full-0 auto-y",
				visible = view.showsJoiningServer,
				ease = ease,
			}, {
				JoiningServer = React.createElement(OverMediaControls.JoiningServer),
			}),
		TopLeft = if FFlagLuaAppInterstitialAdPlayerR1
			then React.createElement(OverMediaControls.Fade, {
				tag = "position-top-left anchor-top-left auto-xy padding-xlarge",
				visible = view.showsBackButton == true,
				ease = ease2,
			}, {
				Back = React.createElement(OverMediaControls.BackButton, { onActivated = props.onBack }),
			})
			else React.createElement(OverMediaControls.Fade, {
				tag = "position-top-left anchor-top-left auto-xy padding-xlarge",
				visible = view.userPaused and view.isActive,
				ease = ease2,
			}, {
				Back = React.createElement(OverMediaControls.BackButton, { onActivated = props.onBack }),
			}),

		TopRight = if FFlagLuaAppInterstitialAdPlusUpsell and props.onOpenPlusUpsell
			then React.createElement(OverMediaControls.Fade, {
				tag = "position-top-right anchor-top-right auto-xy padding-xlarge",
				visible = v == true,
				ease = ease,
			}, {
				Chip = React.createElement(OverMediaControls.PlusUpsellChip, {
					text = goAdFree,
					onActivated = function()
						props.onOpenPlusUpsell("chip")
					end,
				}),
			})
			else nil,

		Info = if view.isActive then React.createElement(InfoPanel, props) else nil,

		MenuBackdrop = if FFlagLuaAppInterstitialAdPlayerR1
			then (if view.overlay == "Menu" then React.createElement(AdMenu.Backdrop, {
				testId = "interstitial-ad-player--menu-backdrop",
				onClose = props.onCloseOverlay,
			}) else nil)
			elseif view.overlay == "Menu"
			then React.createElement(View, {
				testId = "interstitial-ad-player--menu-backdrop",
				tag = "size-full",
				ZIndex = 4,
				onActivated = props.onCloseOverlay,
				stateLayer = { affordance = StateLayerAffordance.None },
				selection = { Selectable = false },
			})
			else nil,
	})

	local videoSize = props.videoSize
	local flag = videoSize ~= nil and videoSize.X >= vector2.X and videoSize.Y >= vector2.Y
	return React.createElement(View, {
		tag = "size-full",
		onAbsoluteSizeChanged = props.onScreenSize,
	}, {
		Screen = React.createElement(View, {
			tag = "size-full",
			backgroundStyle = backgroundStyle,
		}, {
			VideoBounds = React.createElement(View, {
				tag = "position-center-center anchor-center-center size-full",
				aspectRatio = { AspectRatio = props.videoAspect, AspectType = Enum.AspectType.FitWithinMaxSize },
				onAbsoluteSizeChanged = props.onVideoSize,
			}, {
				Video = React.createElement(video.Component, {
					video = video.content,
					shouldStartPlayback = video.shouldPlay,
					loadImmediately = true,
					preservePlaybackPosition = true,
					showVideoWhenPaused = true,

					muted = video.muted,
					looped = false,
					internalVideoUsage = internalVideoUsage,
					videoPlaybackStateRef = video.playbackStateRef,
					Size = UDim2.fromScale(1, 1),

					ScaleType = Enum.ScaleType.Fit,
					onLoadingStateChanged = video.onLoadingStateChanged,
					onVideoEnded = video.onVideoEnded,
					onAspectRatioChanged = video.onAspectRatioChanged,
				}),
			}),

			Controls = React.createElement(View, {
				tag = "position-center-center anchor-center-center",
				Size = if flag and videoSize then UDim2.fromOffset(videoSize.X, videoSize.Y) else UDim2.fromScale(1, 1),
				ZIndex = 2,
			}, { Controls = controls }),
		}),

		EndCard = if FFlagLuaAppInterstitialAdEndCard and view.showsEndCard
			then React.createElement(
				View,
				{
					tag = "position-center-center anchor-center-center",
					Size =
						if flag and videoSize then UDim2.fromOffset(videoSize.X, videoSize.Y) else UDim2.fromScale(1, 1),
					ZIndex = 3,
				},
				{
					Card = React.createElement(EndCard, {
						advertiserName = props.advertiserName,
						title = props.endCardTitle,
						displayUrl = props.displayUrl,
						advertiserLogo = props.advertiserLogo,
						image = props.endCardImage,
						onImage = props.onEndCardImage,
						ctaButtonType = props.ctaButtonType,
						hasClickThrough = view.hasClickThrough,

						universeId = if FFlagLuaAppInterstitialAdPlayerR1 then nil else props.universeId,
						gameName = if FFlagLuaAppInterstitialAdPlayerR1 then nil else props.gameName,
						secondsLeft = if FFlagLuaAppInterstitialAdPlayerR1 then nil else view.endCardSecondsLeft,
						time = props.endCardTime,
						onBuy = props.onClickOut,
						onPlay = props.onEndCardPlay,
						onBack = props.onBack,
						isMenuOpen = if FFlagLuaAppInterstitialAdPlayerR1 then view.overlay == "Menu" else nil,
						isCovered = if FFlagLuaAppInterstitialAdPlayerR1
							then view.overlay ~= nil and view.overlay ~= "Browser"
							else nil,

						onToggleMenu = if FFlagLuaAppInterstitialAdPlayerR1 then props.onToggleMenu else nil,
						onOpenOverlay = if FFlagLuaAppInterstitialAdPlayerR1 then props.onOpenOverlay else nil,
						onCloseOverlay = if FFlagLuaAppInterstitialAdPlayerR1 then props.onCloseOverlay else nil,
						onGoAdFree = if FFlagLuaAppInterstitialAdPlayerR1 and FFlagLuaAppInterstitialAdPlusUpsell and view.offersPlusUpsell and plusUpsellReachable and props.onOpenPlusUpsell
							then function()
								props.onOpenPlusUpsell("end_card")
							end
							else nil,
					}),
				}
			)
			else nil,

		WhyThisAd = if view.overlay == "WhyThisAd"
			then React.createElement(WhyThisAdDialog, {
				advertiserName = props.advertiserName,
				payerName = props.payerName,
				learnMoreUrl = props.learnMoreUrl,
				onLearnMore = props.onOpenExternally,
				onClose = props.onCloseOverlay,
			})
			else nil,

		ReportAd = if view.overlay == "ReportAd"
			then React.createElement(ReportAdErrorBoundary, { onError = props.onCloseOverlay }, {
				Root = React.createElement(ReportAdFocusRoot, nil, {
					Dialog = React.createElement(ReportAdDialog, {
						illegalContentReportingUrl = props.illegalContentReportingUrl,
						reportAbuse = props.reportAbuse,
						reportAnalytics = if FFlagLuaAppStudioPrerollAdSimulation then props.reportAnalytics else nil,
						onOpenExternally = props.onOpenExternally,
						onClose = props.onCloseOverlay,
					}),
				}),
			})
			else nil,

		EnterFade = React.createElement(View, {
			tag = "size-full",
			backgroundStyle = props.enterFade:map(function(value: number)
				return { Color3 = backgroundStyle.Color3, Transparency = 1 - value }
			end),
			ZIndex = 10,
		}),
	})
end

return InterstitialAdPlayerView