local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local View = Foundation.View
local Text = Foundation.Text
local Image = Foundation.Image
local Badge = Foundation.Badge
local BadgeVariant = Foundation.Enums.BadgeVariant
local BadgeSize = Foundation.Enums.BadgeSize
local useTokens = Foundation.Hooks.useTokens

local GuiService = game:GetService("GuiService")
local FFlagClaimSheetWaitForCampaignStrings = require(RobloxSubscriptionPurchaseApp.Flags.FFlagClaimSheetWaitForCampaignStrings)
local FFlagClaimSheetNoPaymentRequiredPill = require(RobloxSubscriptionPurchaseApp.Flags.FFlagClaimSheetNoPaymentRequiredPill)
local FFlagTTOnboardingSheet = require(RobloxSubscriptionPurchaseApp.Flags.FFlagTTOnboardingSheet)
local FFlagOnboardingSheetLayout = require(parent.SharedFlags).FFlagOnboardingSheetLayout
local FFlagOnboardingSheetCompactHero = require(parent.SharedFlags).FFlagOnboardingSheetCompactHero

local udim = UDim2.fromScale(0.344, 0.574)

local udim_2 = UDim2.fromScale(0.626, 0.405)

local vector2 = Vector2.new(280, 158)

local function PlusHeroContent(props)
	local tokens = useTokens()
	local sizefull0autoytextheadingmediumtextwraptextalignxleftcontentemphasis = GuiService.ViewportDisplaySize ~= Enum.DisplaySize.Small

	local v = FFlagOnboardingSheetLayout or FFlagClaimSheetWaitForCampaignStrings and props.omitsMissingTitle == true
	local hasBadgeText = FFlagClaimSheetNoPaymentRequiredPill and props.badgeText ~= nil

	local v2
	if sizefull0autoytextheadingmediumtextwraptextalignxleftcontentemphasis then
		v2 = 160
	else
		v2 = 280
	end

	local v3
	if sizefull0autoytextheadingmediumtextwraptextalignxleftcontentemphasis then
		v3 = 90
	else
		v3 = 158
	end

	local udim_3 = UDim2.fromOffset(v2 * tokens.Config.UI.Scale, v3 * tokens.Config.UI.Scale)
	local accentPictogram = if FFlagTTOnboardingSheet then props.accentPictogram else nil
	local vector2_2 = Vector2.zero
	local v4 = 0
	local udim_4 = UDim2.fromOffset(0, 0)
	local udim_5 = UDim.new(0, 0)
	local v5 = 0
	if accentPictogram then
		vector2_2 = vector2 * tokens.Config.UI.Scale
		if FFlagOnboardingSheetLayout and props.twoCardPictogramSize then
			vector2_2 = props.twoCardPictogramSize * tokens.Config.UI.Scale
		end
		v4 = vector2_2.Y * 0.55
		udim_4 = UDim2.fromOffset(v4, v4)
		udim_5 = UDim.new(0, v4 * 0.044)
		v5 = 0.859375
	end
	local widensTitleGap = FFlagOnboardingSheetCompactHero and props.widensTitleGap == true
	local heroTitle
	if props.title or not v then
		heroTitle = React.createElement(Text, {
			LayoutOrder = 2,
			Text = props.title,
			tag = {
				["size-full-0 auto-y text-heading-medium text-wrap text-align-x-left content-emphasis"] = sizefull0autoytextheadingmediumtextwraptextalignxleftcontentemphasis,
				["size-full-0 auto-y text-heading-large text-wrap text-align-x-left content-emphasis"] = not sizefull0autoytextheadingmediumtextwraptextalignxleftcontentemphasis,
			},
			RichText = props.titleRichText,
		})
	end

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = {
			["col gap-small size-full-0 auto-y"] = widensTitleGap,
			["col gap-xsmall size-full-0 auto-y"] = not widensTitleGap,
		},
	}, {
		HeroPictogram = if props.pictogram
			then React.createElement(
				View,
				{ LayoutOrder = 1, tag = "align-x-center size-full-0 auto-y" },
				{
					PictogramImage = if accentPictogram
						then React.createElement(View, {
							Size = UDim2.fromOffset(vector2_2.X, vector2_2.Y),
						}, {
							AccentCard = React.createElement(View, {
								tag = "anchor-center-center",
								Position = udim_2,
								Size = udim_4,
								Rotation = 15,
								cornerRadius = udim_5,
								stroke = {
									Color = tokens.Color.Content.Emphasis.Color3,
									Transparency = 0.835,
									Thickness = v4 * 0.012,
								},
								ZIndex = 1,
							}, {
								Accent = React.createElement(Image, {
									Image = accentPictogram.assetId,
									imageStyle = tokens.Color.Content.Emphasis,
									ScaleType = Enum.ScaleType.Fit,
									tag = "position-center-center anchor-center-center",
									Size = UDim2.fromScale(0.8, 0.8),
								}),
							}),
							PrimaryFill = if FFlagOnboardingSheetLayout
								then nil
								else React.createElement(View, {
									tag = "anchor-center-center bg-surface-100",
									Position = udim,
									Size = udim_4,
									Rotation = -15,
									cornerRadius = udim_5,
									ZIndex = 2,
								}),
							Primary = if FFlagOnboardingSheetLayout
								then React.createElement(View, {
									tag = "anchor-center-center bg-surface-100",
									Position = udim,
									Size = udim_4,
									Rotation = -15,
									cornerRadius = udim_5,
									stroke = {
										Color = tokens.Color.Content.Emphasis.Color3,
										Transparency = 0.835,
										Thickness = v4 * 0.012,
									},
									ZIndex = 2,
								}, {
									BandFill = if FFlagOnboardingSheetCompactHero
										then React.createElement(View, {
											tag = "size-full bg-shift-100",
											cornerRadius = udim_5,
											ZIndex = 0,
										})
										else nil,

									Glyph = React.createElement(Image, {
										Image = props.pictogram.assetId,
										imageRect = {
											offset = Vector2.new(360, 150),
											size = Vector2.new(240, 240),
										},
										imageStyle = tokens.Color.Content.Emphasis,
										ScaleType = Enum.ScaleType.Fit,
										tag = "position-center-center anchor-center-center",
										Size = UDim2.fromScale(25 / 36, 25 / 36),
									}),
								})
								else React.createElement(Image, {
									Image = props.pictogram.assetId,
									imageStyle = tokens.Color.Content.Emphasis,
									ScaleType = Enum.ScaleType.Fit,
									tag = "anchor-center-center",
									Position = udim,
									Size = UDim2.fromScale(v5, v5),
									ZIndex = 3,
								}),
						})
						else React.createElement(Image, {
							Image = props.pictogram.assetId,
							imageStyle = tokens.Color.Content.Emphasis,
							ScaleType = Enum.ScaleType.Fit,
							Size = udim_3,
						}),
				}
			)
			else nil,

		HeroTitle = if hasBadgeText then nil else heroTitle,

		TitleWithPill = if hasBadgeText
			then React.createElement(
				View,
				{ LayoutOrder = 2, tag = "col gap-xsmall size-full-0 auto-y" },
				{
					NoPaymentPill = React.createElement(Badge, {
						LayoutOrder = 1,
						text = props.badgeText,
						variant = BadgeVariant.Standard,
						size = BadgeSize.Small,
						testId = "ClaimSheet--no-payment-required",
					}),
					HeroTitle = heroTitle,
				}
			)
			else nil,

		HeroSubtitle = if props.subtitle
			then React.createElement(Text, {
				LayoutOrder = 3,
				Text = props.subtitle,
				tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-default",
			})
			else nil,
	})
end

return PlusHeroContent