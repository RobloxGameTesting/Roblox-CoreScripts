local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)

local useLocalization = Localization.Hooks.useLocalization
local Constants = require(SocialCarousel.Common.Constants)
local useXSmallTileTypography = require(SocialCarousel.Hooks.useXSmallTileTypography)
local FFlagSocialCarouselXSmallTileText = require(SocialCarousel.Flags.FFlagSocialCarouselXSmallTileText)

local FFlagSocialCarouselFixFriendsHintClipping = require(SocialCarousel.Flags.FFlagSocialCarouselFixFriendsHintClipping)
local useTokens = Foundation.Hooks.useTokens
local useSocialCarouselContext = require(SocialCarousel.Contexts.useSocialCarouselContext)
local Text = Foundation.Text
local View = Foundation.View

local FFlagSocialCarouselShareQREnabled = require(parent.SharedFlags).FFlagSocialCarouselShareQREnabled

local function FriendsHintTile(props)
	local socialCarouselContext = useSocialCarouselContext()
	local tokens = if FFlagSocialCarouselXSmallTileText then useTokens() else nil
	local xSmallTileTypography = if FFlagSocialCarouselXSmallTileText then useXSmallTileTypography() else nil
	local fontStyle
	local fontStyle2
	if FFlagSocialCarouselXSmallTileText and xSmallTileTypography and tokens then
		fontStyle = {
			Font = tokens.Typography.BodySmall.Font,
			FontSize = tokens.FontSize.FontSize_200,
			LineHeight = tokens.Typography.BodySmall.LineHeight,
		}
		fontStyle2 = {
			Font = tokens.Typography.TitleMedium.Font,
			FontSize = tokens.FontSize.FontSize_200,
			LineHeight = tokens.Typography.TitleMedium.LineHeight,
		}
	end

	local v
	if FFlagSocialCarouselShareQREnabled then
		v = {
			friendsHintBold = Constants.LOCALIZATION.FRIENDS_HINT_BOLD,
			friendsHintPlain = Constants.LOCALIZATION.FRIENDS_HINT_PLAIN,
		}
	else
		v = {
			friendsHintTitle = Constants.LOCALIZATION.FRIENDS_HINT_TITLE,
			friendsHintBody = Constants.LOCALIZATION.FRIENDS_HINT_BODY,
		}
	end

	local localization = useLocalization(v)

	React.useEffect(function()
		socialCarouselContext.onSuccessfulRender(Constants.ANALYTICS.UI_LOADING_EVENTS.EMPTY_HINT)
	end, {})

	local createElement = React.createElement
	local props2 = {
		Size = UDim2.new(
			props.itemSize.X.Scale,
			if FFlagSocialCarouselShareQREnabled and FFlagSocialCarouselFixFriendsHintClipping then props.itemSize.X.Offset else props.itemSize.X.Offset + Constants.TILE_TEXT_WIDTH,
			props.itemSize.Y.Scale,
			if FFlagSocialCarouselXSmallTileText and xSmallTileTypography then props.itemSize.X.Offset else props.itemSize.Y.Offset - Constants.TILE_TEXT_HEIGHT
		),
		LayoutOrder = props.index,
		BackgroundTransparency = 1,
		tag = "col auto-none align-y-center",
	}
	local reactCreateElement = React.createElement

	local props3 = {
		BackgroundTransparency = 1,
		tag = {
			["size-full-0 auto-y"] = FFlagSocialCarouselShareQREnabled and FFlagSocialCarouselFixFriendsHintClipping,

			["auto-xy"] = FFlagSocialCarouselShareQREnabled and not FFlagSocialCarouselFixFriendsHintClipping,
			["col gap-xxsmall auto-xy"] = not FFlagSocialCarouselShareQREnabled,
		},
	}
	local children

	if FFlagSocialCarouselShareQREnabled then
		children = {
			HintText = React.createElement(Text, {
				Text = `<b>{localization.friendsHintBold}</b> {localization.friendsHintPlain}`,
				RichText = true,
				fontStyle = fontStyle,
				tag = FFlagSocialCarouselFixFriendsHintClipping
					and "size-full-0 auto-y text-body-small text-wrap text-align-x-left"
					or "text-body-small text-align-x-left auto-xy text-wrap",
			}),
		}
	else
		children = {
			Title = React.createElement(Text, {
				Text = localization.friendsHintTitle,
				fontStyle = fontStyle2,
				tag = "text-title-medium text-align-x-left auto-xy text-wrap",
				LayoutOrder = 1,
			}),
			Subtitle = React.createElement(Text, {
				Text = localization.friendsHintBody,
				fontStyle = fontStyle,
				tag = "text-body-small text-align-x-left auto-xy text-wrap",
				LayoutOrder = 2,
			}),
		}
	end

	local children2 = {
		Content = reactCreateElement(View, props3, children),
	}
	return createElement(View, props2, children2)
end

return FriendsHintTile