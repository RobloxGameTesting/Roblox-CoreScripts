local InterstitialAdPlayer = script:FindFirstAncestor("InterstitialAdPlayer")
local parent = InterstitialAdPlayer.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local FFlagLuaAppInterstitialAdShopLearnCtas = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdShopLearnCtas)
local FFlagLuaAppInterstitialAdPlayerR1 = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdPlayerR1)
local FFlagLuaAppInterstitialAdPlayerR5 = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdPlayerR5)

local Icon = Foundation.Icon
local Image = Foundation.Image
local Text = Foundation.Text
local View = Foundation.View
local IconSize = Foundation.Enums.IconSize
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local usePreferences = Foundation.Hooks.usePreferences
local useTokens = Foundation.Hooks.useTokens
local useLocalization = Localization.Hooks.useLocalization

local OverMediaControls = {}
local transparency = if FFlagLuaAppInterstitialAdPlayerR1 then 0.25 else nil
local list = {
	[2] = "Feature.Catalog.Action.Buy",
	[3] = "Feature.Catalog.Label.Get",
	[4] = "Feature.Subscription.Action.Subscribe",
	[5] = "CoreScripts.Ads.Action.Watch",
}

if FFlagLuaAppInterstitialAdShopLearnCtas then
	list[6] = "Feature.Avatar.Action.Shop"
	list[7] = "CommonUI.Features.Action.LearnMore"
end

function OverMediaControls.ctaLabelKey(key: number?)
	if key ~= nil and list[key] ~= nil then
		return list[key]
	end
	return "CommonUI.Messages.Action.View"
end

function OverMediaControls.ClickOutButton(props)
	local tokens = useTokens()
	local ctaButtonType = props.ctaButtonType
	local localization = useLocalization({
		Label = if ctaButtonType ~= nil and list[ctaButtonType] ~= nil
			then list[ctaButtonType]
			else "CommonUI.Messages.Action.View",
	})

	local state
	local setState
	local logo
	if not FFlagLuaAppInterstitialAdPlayerR1 or FFlagLuaAppInterstitialAdPlayerR5 then
		state, setState = React.useState(false)
		logo = props.logo
	end
	local v = if FFlagLuaAppInterstitialAdPlayerR5 then logo ~= nil and logo ~= "" and not state else nil
	return React.createElement(View, {
		LayoutOrder = 1,
		testId = "interstitial-ad-player--click-out",

		tag = if FFlagLuaAppInterstitialAdPlayerR1
			then v and "row align-y-center gap-small size-0-1000 auto-x padding-left-medium padding-right-large radius-medium" or "row align-y-center gap-small size-0-1000 auto-x padding-x-large radius-medium"
			else "row align-y-center gap-small size-0-800 auto-x padding-x-small radius-medium bg-over-media-0",

		backgroundStyle = if FFlagLuaAppInterstitialAdPlayerR1
			then { Color3 = tokens.Color.OverMedia.OverMedia_0.Color3, Transparency = transparency }
			else nil,

		onActivated = props.onActivated,
	}, {
		Logo = if FFlagLuaAppInterstitialAdPlayerR1 and not FFlagLuaAppInterstitialAdPlayerR5 then nil
			elseif logo ~= nil and logo ~= "" and not state then React.createElement(Image, {
				LayoutOrder = 0,
				tag = FFlagLuaAppInterstitialAdPlayerR5 and "size-500 radius-small clip" or "size-400 radius-small clip",

				Image = logo,
				onLoaded = function(assetFetchStatus)
					if assetFetchStatus ~= Enum.AssetFetchStatus.Success then
						setState(true)
					end
				end,
			})
			else nil,

		Label = React.createElement(Text, {
			LayoutOrder = 1,
			tag = FFlagLuaAppInterstitialAdPlayerR5 and "auto-xy text-label-medium content-emphasis"
				or "auto-xy text-label-small content-emphasis",

			Text = localization.Label,
		}),
		Chevron = if FFlagLuaAppInterstitialAdPlayerR1
			then nil
			else React.createElement(Icon, {
				LayoutOrder = 2,
				name = "chevron-large-right",
				size = IconSize.Small,
				style = tokens.Color.Content.Emphasis,
			}),
	})
end

function OverMediaControls.PlusUpsellChip(props)
	local tokens = useTokens()
	return React.createElement(View, {
		testId = "interstitial-ad-player--plus-upsell-chip",
		tag = FFlagLuaAppInterstitialAdPlayerR1
			and "row align-y-center gap-small size-0-1000 auto-x padding-left-medium padding-right-large radius-circle"
			or "row align-y-center gap-small size-0-800 auto-x padding-x-medium radius-circle bg-over-media-0",

		backgroundStyle = if FFlagLuaAppInterstitialAdPlayerR1
			then { Color3 = tokens.Color.OverMedia.OverMedia_0.Color3, Transparency = transparency }
			else nil,

		onActivated = props.onActivated,
	}, {
		Mark = React.createElement(Icon, {
			LayoutOrder = 1,
			name = "roblox-plus",
			size = if FFlagLuaAppInterstitialAdPlayerR1 then IconSize.Medium else IconSize.Small,
			style = tokens.Color.Content.Emphasis,
		}),
		Label = React.createElement(Text, {
			LayoutOrder = 2,
			tag = "auto-xy text-label-medium content-emphasis",
			Text = props.text,
		}),
	})
end

local function ignoreTap() end

function OverMediaControls.SkipButton(props)
	local tokens = if FFlagLuaAppInterstitialAdPlayerR1 then useTokens() else nil
	local pill = React.createElement(View, {
		LayoutOrder = if FFlagLuaAppInterstitialAdPlayerR5 then nil else 2,
		testId = FFlagLuaAppInterstitialAdPlayerR1
			and not FFlagLuaAppInterstitialAdPlayerR5
			and "interstitial-ad-player--skip"
			or nil,

		tag = FFlagLuaAppInterstitialAdPlayerR1
			and "row align-y-center size-0-1000 auto-x padding-x-large radius-medium"
			or "row align-y-center size-0-800 auto-x padding-x-medium radius-medium bg-over-media-0",

		backgroundStyle = if FFlagLuaAppInterstitialAdPlayerR1 and tokens
			then { Color3 = tokens.Color.OverMedia.OverMedia_0.Color3, Transparency = transparency }
			else nil,

		GroupTransparency = if FFlagLuaAppInterstitialAdPlayerR1 and not FFlagLuaAppInterstitialAdPlayerR5 then 0
			elseif props.isDisabled then 0.5
			else 0,
		onActivated = if FFlagLuaAppInterstitialAdPlayerR5 or props.isDisabled then nil else props.onActivated,
	}, {
		Label = React.createElement(Text, {
			tag = FFlagLuaAppInterstitialAdPlayerR5 and "auto-xy text-label-medium content-emphasis"
				or "auto-xy text-label-small content-emphasis",

			Text = props.text,
		}),
	})
	if not FFlagLuaAppInterstitialAdPlayerR5 then
		return pill
	end

	return React.createElement(View, {
		LayoutOrder = 2,
		testId = "interstitial-ad-player--skip",
		tag = "auto-xy radius-medium",
		onActivated = if props.isDisabled then ignoreTap else props.onActivated,
		stateLayer = if props.isDisabled then { affordance = StateLayerAffordance.None } else nil,
		selection = { Selectable = not props.isDisabled },
	}, { Pill = pill })
end

function OverMediaControls.PauseButton(props)
	local tokens = useTokens()
	local reducedMotion = usePreferences().reducedMotion
	return React.createElement(View, {
		testId = "interstitial-ad-player--pause",
		tag = "row align-x-center align-y-center size-1200 radius-circle",
		GroupTransparency = if props.fade and not reducedMotion then props.fade else nil,
		backgroundStyle = {
			Color3 = tokens.Color.OverMedia.OverMedia_0.Color3,
			Transparency = transparency,
		},
	}, {
		Glyph = React.createElement(Icon, {
			name = "pause-large",

			size = IconSize.XLarge,
			style = tokens.Color.Content.Emphasis,
		}),
	})
end

function OverMediaControls.JoiningServer()
	local tokens = useTokens()
	local localization = useLocalization({ JoiningServer = "InGame.ConnectionError.Joining" })
	return React.createElement(View, {
		tag = "row align-x-center padding-top-xlarge",
		Size = UDim2.new(1, 0, 0, 80),
		backgroundStyle = tokens.Color.Surface.Surface_0,
	}, {
		Scrim = React.createElement("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new(0.2, 1),
		}),
		Label = React.createElement(Text, {
			tag = "auto-xy text-label-small content-emphasis",
			Text = localization.JoiningServer,
		}),
	})
end

function OverMediaControls.BackButton(props)
	local tokens = useTokens()
	return React.createElement(View, {
		tag = FFlagLuaAppInterstitialAdPlayerR1 and "row align-x-center align-y-center size-1000 radius-circle"
			or "row align-x-center align-y-center size-1000 radius-circle bg-over-media-0",

		backgroundStyle = if FFlagLuaAppInterstitialAdPlayerR1
			then { Color3 = tokens.Color.OverMedia.OverMedia_0.Color3, Transparency = transparency }
			else nil,

		onActivated = props.onActivated,
	}, {
		Chevron = React.createElement(Icon, {
			name = "chevron-large-left",
			size = IconSize.Large,
			style = tokens.Color.Content.Emphasis,
		}),
	})
end

function OverMediaControls.Fade(props)
	local reducedMotion = usePreferences().reducedMotion
	local animatedBinding, fn = ReactOtter.useAnimatedBinding(if props.visible then 1 else 0)
	React.useEffect(function()
		local v = if props.visible then 1 else 0

		local v2 = if reducedMotion then ReactOtter.instant(v) else ReactOtter.ease(v, props.ease)
		fn(v2)
	end, { props.visible, props.ease, reducedMotion })
	return React.createElement(View, {
		tag = props.tag,
		ZIndex = 2,
		GroupTransparency = animatedBinding:map(function(value: number)
			return 1 - value
		end),
		Visible = animatedBinding:map(function(value: number)
			return value > 0
		end),
	}, props.children)
end

return OverMediaControls