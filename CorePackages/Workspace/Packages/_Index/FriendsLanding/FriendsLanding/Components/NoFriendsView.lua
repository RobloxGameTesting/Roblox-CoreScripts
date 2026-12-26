local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local parent = FriendsLanding.Parent
local FFlagFontFaceSocialFriends = require(parent.SharedFlags).FFlagFontFaceSocialFriends

local dependencies = require(FriendsLanding.dependencies)

local React = dependencies.React
local Dash = dependencies.Dash

local UIBlox = dependencies.UIBlox
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local StandardButtonSize = UIBlox.App.Button.Enum.StandardButtonSize
local Colors = UIBlox.App.Style.Colors
local useStyle = UIBlox.Core.Style.useStyle
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel

local useLocalization = dependencies.Hooks.useLocalization

local TextKeys = require(FriendsLanding.Common.TextKeys)
local AppFonts = require(parent.Style).AppFonts
local Foundation = require(parent.Foundation)
local Image = Foundation.Image
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local FoundationCloudAssets = require(parent.FoundationCloudAssets)
local Assets, preloadAsset = FoundationCloudAssets.Assets, FoundationCloudAssets.preloadAsset

local defineFastFlag = game:DefineFastFlag("MigrateNoFriendsViewToFoundation", false)

local v = {
	layoutOrder = 0,
	pageLoadingTimeReport = nil,
	pageRenderReport = nil,
	openAddFriendsPage = Dash.noop,
	addFriendsBtnLabelKey = TextKeys.ADD_FRIENDS_BTN,
	noFriendsTextLabelKey = TextKeys.NO_FRIENDS_TEXT,
	addFriendsBtnEnabled = true,
}

local function loadFoundationCloudAsset(key: string) -- 1 equivalent call inferred from this helper
	preloadAsset(key)
	local asset = Assets[key]
	return asset.assetId, asset.size
end

local function NoFriendsView(options)
	local joined = Dash.join(v, options or {})
	local text = defineFastFlag and "pictograms/collaborators" or nil
	local image, size
	if defineFastFlag then
		image, size = loadFoundationCloudAsset(text) -- inferred equivalent call
	end

	local scaledSize = if defineFastFlag then size / 3 else nil

	React.useEffect(function()
		if joined.pageLoadingTimeReport then
			joined.pageLoadingTimeReport()
		end

		if joined.pageRenderReport then
			joined.pageRenderReport()
		end
	end, {})

	local localization = useLocalization({
		addFriendsBtn = joined.addFriendsBtnLabelKey,
		noFriendsText = joined.noFriendsTextLabelKey,
		noFriendsHeader = joined.noFriendsHeaderKey,
	})

	local style = useStyle()
	local tokens = useTokens()
	return React.createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		LayoutOrder = joined.layoutOrder,
		BackgroundTransparency = 1,
	}, {
		IndicatorInner = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, {
			SidePadding = React.createElement("UIPadding", {
				PaddingRight = UDim.new(0, 30),
				PaddingLeft = UDim.new(0, 30),
			}),
			UIList = React.createElement("UIListLayout", {
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 15),
			}),
			Imagelabel = if defineFastFlag
				then React.createElement(Image, {
					Image = image,
					imageStyle = tokens.Color.Content.Emphasis,
					Size = UDim2.fromOffset(scaledSize.X, scaledSize.Y),
					LayoutOrder = 1,
				})
				else React.createElement(ImageSetLabel, {
					BackgroundTransparency = 1,
					Image = Images["icons/graphic/findfriends_xlarge"],
					ImageColor3 = Colors.White,
					LayoutOrder = 1,
					Size = UDim2.fromOffset(96, 96),
				}),
			Headerlabel = if joined.noFriendsHeaderKey and localization.noFriendsHeader
				then React.createElement(StyledTextLabel, {
					text = localization.noFriendsHeader,
					fontStyle = style.Font.Header1,
					colorStyle = style.Theme.TextEmphasis,
					automaticSize = Enum.AutomaticSize.Y,
					size = UDim2.new(1, 0, 0, 0),
					textXAlignment = Enum.TextXAlignment.Center,
					textYAlignment = Enum.TextYAlignment.Center,
					layoutOrder = 2,
				})
				else nil,

			Textlabel = React.createElement("TextLabel", {
				AutomaticSize = Enum.AutomaticSize.Y,
				TextWrapped = true,
				BackgroundTransparency = 1,
				Font = if FFlagFontFaceSocialFriends then nil else AppFonts.default:getDefault(),
				FontFace = if FFlagFontFaceSocialFriends
					then normalizeFontFace(style.Tokens.Typography.BodySmall.Font)
					else nil,
				LayoutOrder = 3,

				Size = UDim2.new(1, 0, 0, 0),
				Text = localization.noFriendsText,
				TextColor3 = style.Theme.TextMuted.Color,
				TextSize = style.Font.Header2.RelativeSize * style.Font.BaseSize,
				TextTransparency = style.Theme.TextMuted.Transparency,
			}),
			Padding = React.createElement("Frame", {
				LayoutOrder = 4,
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 0, 0, 10),
			}),
			AddFriendsButton = joined.addFriendsBtnEnabled and React.createElement(Button, {
				buttonType = ButtonType.PrimarySystem,
				layoutOrder = 5,
				text = localization.addFriendsBtn,
				standardSize = StandardButtonSize.Regular,
				onActivated = joined.openAddFriendsPage,
			}),
		}),
	})
end

return NoFriendsView