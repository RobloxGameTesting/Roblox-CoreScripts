local InterstitialAdPlayer = script:FindFirstAncestor("InterstitialAdPlayer")
local parent = InterstitialAdPlayer.Parent

local TweenService = game:GetService("TweenService")

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)

local AdMenu = require(InterstitialAdPlayer.Components.AdMenu)
local OverMediaControls = require(InterstitialAdPlayer.Components.OverMediaControls)
local types = require(InterstitialAdPlayer.types)

local FFlagLuaAppInterstitialAdCreativeFields = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdCreativeFields)
local FFlagLuaAppInterstitialAdEndCardImage = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdEndCardImage)
local FFlagLuaAppInterstitialAdPlayerR1 = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdPlayerR1)
local FFlagLuaAppInterstitialAdPlayerR5 = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdPlayerR5)
local FFlagLuaAppInterstitialAdPlusUpsell = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdPlusUpsell)

local Badge = Foundation.Badge
local Button = Foundation.Button
local Icon = Foundation.Icon
local Image = Foundation.Image
local Text = Foundation.Text
local usePreferences = Foundation.Hooks.usePreferences
local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View
local BadgeShape = Foundation.Enums.BadgeShape
local BadgeVariant = Foundation.Enums.BadgeVariant
local ButtonVariant = Foundation.Enums.ButtonVariant
local IconSize = Foundation.Enums.IconSize
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide
local InputSize = Foundation.Enums.InputSize
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local useFocusRoot = FocusNavigationUtils.useFocusRoot
local useLocalization = Localization.Hooks.useLocalization

local function fadeIn(time, reducedMotion: boolean, hi: number)
	local mapped = time:map(function(value: number)
		if reducedMotion then
			return 1
		end
		local clamped = math.clamp((value - hi) / 0.4, 0, 1)
		return TweenService:GetValue(clamped, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
	end)
	return {
		GroupTransparency = mapped:map(function(value: number)
			return 1 - value
		end),
		Visible = mapped:map(function(value: number)
			return value > 0
		end),
	}
end

local function BackgroundImage(props)
	local tokens = useTokens()
	local state, setState = React.useState(false)

	local ref = React.useRef(false)
	React.useEffect(function()
		if not ref.current and props.onEvent then
			ref.current = true
			props.onEvent("shown")
		end
	end, { props.onEvent })

	local ref2 = React.useRef(false)
	if state then
		return nil
	end
	return React.createElement(Image, {
		testId = "interstitial-ad-player--end-card-image",
		tag = "size-full",
		ZIndex = 0,
		Image = props.image,
		ScaleType = Enum.ScaleType.Fit,
		onLoaded = function(assetFetchStatus)
			local isSuccess = assetFetchStatus == Enum.AssetFetchStatus.Success
			if not ref2.current and props.onEvent then
				ref2.current = true
				props.onEvent(isSuccess and "loaded" or "failed")
			end
			if not isSuccess then
				setState(true)
			end
		end,
	}, {
		Tint = React.createElement(View, {
			tag = "size-full",
			backgroundStyle = { Color3 = tokens.Color.Common.Backdrop.Color3, Transparency = 0.25 },
		}),
	})
end

local function EndCard(props)
	local tokens = useTokens()
	local localization = useLocalization({
		Ad = "Feature.NativeAds.Label.Ad",
		Play = if FFlagLuaAppInterstitialAdPlayerR1 then nil else "Feature.ExperienceDetails.PlayButtonText.Play",
		Cta = OverMediaControls.ctaLabelKey(props.ctaButtonType),
		SkipAd = FFlagLuaAppInterstitialAdPlayerR1 and "CoreScripts.Ads.Label.SkipAd" or nil,
		GoAdFree = FFlagLuaAppInterstitialAdPlayerR1
			and FFlagLuaAppInterstitialAdPlusUpsell
			and "CoreScripts.Ads.Action.GoAdFree"
			or nil,

		AutoJoin = if not FFlagLuaAppInterstitialAdPlayerR1 and props.secondsLeft
			then { "CoreScripts.Ads.Label.InterstitialEndCardAutoJoin", RBX_NUMBER = props.secondsLeft }
			else nil,
	})

	local ref = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isAutoFocusRoot = true,
		isFocusable = if FFlagLuaAppInterstitialAdPlayerR1 then props.isCovered ~= true else nil,
	})
	local reducedMotion = usePreferences().reducedMotion
	local guiObject = fadeIn(props.time, reducedMotion, 0)

	local guiObject2 = if FFlagLuaAppInterstitialAdPlayerR1 then nil else fadeIn(props.time, reducedMotion, 0.4)
	local state, setState = React.useState(false)
	local flag = props.advertiserLogo ~= nil and props.advertiserLogo ~= "" and not state
	local autoJoin = if not FFlagLuaAppInterstitialAdPlayerR1 and props.secondsLeft then localization.AutoJoin else nil
	local onGoAdFree = if FFlagLuaAppInterstitialAdPlusUpsell then props.onGoAdFree else nil

	local element
	if FFlagLuaAppInterstitialAdCreativeFields and (props.title ~= nil or props.displayUrl ~= nil) then
		element = React.createElement(
			View,
			{
				LayoutOrder = 2,
				testId = "interstitial-ad-player--end-card-heading",
				tag = "col align-x-center size-full-0 auto-y",
			},
			{
				Title = if props.title
					then React.createElement(Text, {
						LayoutOrder = 1,
						tag = "size-full-0 auto-y text-heading-small text-truncate-end text-align-x-center content-emphasis",
						Text = props.title,
					})
					else nil,

				DisplayUrl = if props.displayUrl
					then React.createElement(Text, {
						LayoutOrder = 2,
						tag = "size-full-0 auto-y text-body-medium text-truncate-end text-align-x-center content-default",
						Text = props.displayUrl,
					})
					else nil,
			}
		)
	end

	return React.createElement(View, {
		testId = "interstitial-ad-player--end-card",
		tag = "size-full",
		backgroundStyle = { Color3 = tokens.Color.Common.Backdrop.Color3, Transparency = 0.25 },
		ZIndex = 3,

		ref = ref,
	}, {
		Image = if FFlagLuaAppInterstitialAdEndCardImage and props.image ~= nil and props.image ~= ""
			then React.createElement(BackgroundImage, { image = props.image, onEvent = props.onImage })
			else nil,

		Back = React.createElement(
			View,
			{ tag = "position-top-left anchor-top-left auto-xy padding-xlarge", ZIndex = 2 },
			{
				Back = React.createElement(OverMediaControls.BackButton, { onActivated = props.onBack }),
			}
		),
		Center = React.createElement(View, {
			tag = "position-center-center anchor-center-center auto-xy",
			GroupTransparency = guiObject.GroupTransparency,
			Visible = guiObject.Visible,
		}, {
			Column = React.createElement(View, {
				testId = "interstitial-ad-player--end-card-ad",
				tag = "col align-x-center gap-xlarge auto-y",
				Size = UDim2.fromOffset(288, 0),
			}, {
				Logo = if flag
					then React.createElement(Image, {
						LayoutOrder = 1,
						tag = "radius-medium",
						Size = UDim2.fromOffset(56, 56),
						Image = props.advertiserLogo,
						ScaleType = Enum.ScaleType.Fit,
						onLoaded = function(assetFetchStatus)
							if assetFetchStatus ~= Enum.AssetFetchStatus.Success then
								setState(true)
							end
						end,
					})
					else nil,

				Name = if FFlagLuaAppInterstitialAdCreativeFields
					then element
					else React.createElement(Text, {
						LayoutOrder = 2,
						tag = "size-full-0 auto-y text-heading-small text-truncate-end text-align-x-center content-emphasis",
						Text = props.advertiserName,
					}),
				Cta = if props.hasClickThrough
					then React.createElement(Button, {
						LayoutOrder = 3,
						text = localization.Cta,
						variant = ButtonVariant.Standard,
						size = InputSize.Medium,
						onActivated = props.onBuy,
					})
					else nil,
			}),
		}),

		Bottom = if FFlagLuaAppInterstitialAdPlayerR1
			then React.createElement(View, {
				testId = "interstitial-ad-player--end-card-bottom",
				tag = "position-bottom-left anchor-bottom-left row flex-x-between align-y-center size-full-0 auto-y",
				padding = {
					bottom = UDim.new(0, tokens.Padding.XLarge),
					left = UDim.new(0, tokens.Padding.XLarge),
					right = UDim.new(0, tokens.Padding.XLarge),
				},
			}, {
				Ad = React.createElement(
					AdMenu.Menu,
					{
						LayoutOrder = 1,
						isOpen = props.isMenuOpen == true,
						side = PopoverSide.Top,
						align = PopoverAlign.Start,
						onOpenOverlay = props.onOpenOverlay,
						onClose = props.onCloseOverlay,

						leadingItems = if FFlagLuaAppInterstitialAdPlusUpsell and onGoAdFree
							then {
								{ id = "GoAdFree", icon = "roblox-plus", text = localization.GoAdFree },
							}
							else nil,

						onLeadingItemActivated = if FFlagLuaAppInterstitialAdPlusUpsell and onGoAdFree
							then function(kind: string)
								if kind == "GoAdFree" then
									onGoAdFree()
								end
							end
							else nil,
					},
					{
						Badge = React.createElement(View, {
							testId = "interstitial-ad-player--end-card-ad-badge",

							tag = FFlagLuaAppInterstitialAdPlayerR5
								and "row align-y-center gap-xsmall auto-xy padding-x-small padding-y-xxsmall radius-small bg-shift-200"
								or "row align-y-center gap-xsmall auto-xy padding-x-small padding-y-xxsmall radius-small bg-over-media-0",

							onActivated = props.onToggleMenu,
						}, {
							Label = React.createElement(Text, {
								LayoutOrder = 1,
								tag = "auto-xy text-label-small content-emphasis",
								Text = localization.Ad,
							}),
							Info = React.createElement(Icon, {
								LayoutOrder = 2,
								name = "circle-i",
								size = IconSize.XSmall,
								style = tokens.Color.Content.Emphasis,
							}),
						}),
					}
				),
				Skip = React.createElement(Button, {
					LayoutOrder = 2,
					testId = "interstitial-ad-player--end-card-skip",
					text = localization.SkipAd,
					variant = ButtonVariant.Emphasis,
					size = InputSize.Medium,
					onActivated = props.onPlay,
				}),
			})
			else React.createElement(View, {
				tag = "position-bottom-left anchor-bottom-left size-full-0 auto-y",
				GroupTransparency = guiObject2.GroupTransparency,
				Visible = guiObject2.Visible,
			}, {
				Panel = React.createElement(View, {
					testId = "interstitial-ad-player--end-card-game",
					tag = "size-full-0 auto-y",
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
						Padding = UDim.new(0, tokens.Gap.XLarge),
					},
				}, {
					Scrim = React.createElement("UIGradient", {
						Rotation = 90,
						Transparency = NumberSequence.new(1, 0.2),
					}),
					Ad = React.createElement(
						View,
						{ LayoutOrder = 1, tag = "row size-full-0 auto-y" },
						{
							Badge = React.createElement(Badge, {
								text = localization.Ad,
								variant = BadgeVariant.Standard,
								shape = BadgeShape.Box,
							}),
						}
					),
					Game = React.createElement(
						View,
						{ LayoutOrder = 2, tag = "row align-y-center gap-medium size-full-0 auto-y" },
						{
							Icon = React.createElement(Image, {
								LayoutOrder = 1,
								tag = "radius-medium bg-surface-200",
								Size = UDim2.fromOffset(48, 48),
								Image = string.format("rbxthumb://type=GameIcon&id=%d&w=150&h=150", props.universeId),
							}),
							Info = React.createElement(
								View,
								{ LayoutOrder = 2, tag = "col grow gap-xxsmall auto-y" },
								{
									Name = if props.gameName and props.gameName ~= ""
										then React.createElement(Text, {
											LayoutOrder = 1,
											tag = "size-full-0 auto-y text-title-medium text-truncate-end text-align-x-left content-emphasis",
											Text = props.gameName,
										})
										else nil,

									AutoJoin = if autoJoin
										then React.createElement(Text, {
											LayoutOrder = 2,
											testId = "interstitial-ad-player--end-card-auto-join",
											tag = "size-full-0 auto-y text-body-medium text-truncate-end text-align-x-left content-default",
											Text = autoJoin,
										})
										else nil,
								}
							),

							Play = React.createElement(Button, {
								LayoutOrder = 3,
								text = localization.Play,
								variant = ButtonVariant.Emphasis,
								size = InputSize.Medium,
								onActivated = props.onPlay,
							}),
						}
					),
				}),
			}),

		MenuBackdrop = if FFlagLuaAppInterstitialAdPlayerR1 and props.isMenuOpen
			then React.createElement(AdMenu.Backdrop, {
				testId = "interstitial-ad-player--end-card-menu-backdrop",
				onClose = props.onCloseOverlay,
			})
			else nil,
	})
end

return EndCard