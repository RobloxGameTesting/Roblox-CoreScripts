local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local UIBlox = require(parent.UIBlox)
local SocialLibraries = require(AppChat.SocialLibraries)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local FFlagDebugAppChatEnableDomLocators = require(AppChat.Flags.FFlagDebugAppChatEnableDomLocators)
local FFlagAppChatRemoveConversationListDivider = require(AppChat.Flags.FFlagAppChatRemoveConversationListDivider)

local PresenceBubbleCell = require(script.Parent.PresenceBubbleCell)
local TestStyle = SocialLibraries.Components.TestStyle

local v = {
	Size = UDim2.new(1, 0, 1, 0),
	avatarCirclePresenceImage = nil,
	subTitleText = nil,
	subTitleIcon = nil,
	titleText = "TestUser",
	secondaryTitleText = nil,
	thumbnails = {},
	conversationId = nil,
	childWidth = 0,
	style = Cryo.Dictionary.join(TestStyle, {
		Tokens = {
			Color = { None = {} },
		},
	}),
	showDivider = not FFlagAppChatRemoveConversationListDivider,
	boldTitle = true,
	isLoading = false,
	hideLeftAvatarPadding = false,
	paddingLeft = 0,
	paddingRight = 0,
}

local function StyledCell(p)
	local tokens = useTokens()
	local joined = Cryo.Dictionary.join(v, p)
	local style = joined.style
	local theme = style.Theme
	local font = style.Font

	local isTable = type(joined.avatarCirclePresenceImage) == "table"

	return React.createElement(PresenceBubbleCell, {
		childWidth = joined.childWidth,
		titleText = joined.titleText,
		secondaryTitleText = joined.secondaryTitleText,
		subTitleText = joined.subTitleText,
		subTitleTimestamp = joined.subTitleTimestamp,
		subTitleIcon = joined.subTitleIcon,
		testId = if FFlagDebugAppChatEnableDomLocators then joined.testId else nil,
		avatarCirclePresenceImage = joined.avatarCirclePresenceImage,
		thumbnails = joined.thumbnails,
		onActivated = joined.onActivated,
		onCircleActivated = joined.onCircleActivated,
		Size = joined.Size,
		isLoading = joined.isLoading,
		showNewPresenceImage = isTable,
		conversationId = joined.conversationId,
		participants = joined.participants,

		BackgroundColor3 = theme.BackgroundDefault.Color,
		BackgroundTransparency = style.Tokens.Color.None.Transparency,
		onPressedBackgroundColor3 = theme.BackgroundOnPress.Color,
		onPressedBackgroundTransparency = theme.BackgroundOnPress.Transparency,

		avatarCircleBackgroundColor3 = theme.PlaceHolder.Color,
		avatarCircleDividerColor3 = theme.PlaceHolder.Color,

		avatarCirclePresenceImageColor3 = if isTable then theme.OnlineStatus.Color else nil,
		avatarCirclePresenceImageTransparency = if isTable then theme.OnlineStatus.Transparency else nil,

		subTitleTextFont = tokens.Typography.BodySmall.Font,
		subTitleTextTransparency = theme.TextDefault.Transparency,
		subTitleTextColor3 = theme.TextDefault.Color,
		subTitleTextSize = font.CaptionBody.RelativeSize * font.BaseSize,

		subTitleIconColor3 = style.Theme.IconDefault.Color,
		subTitleIconTransparency = style.Theme.IconDefault.Transparency,

		titleFont = tokens.Typography.TitleLarge.Font,
		titleTextTransparency =
			if not joined.boldTitle then theme.TextDefault.Transparency else theme.TextEmphasis.Transparency,
		titleTextColor3 = if not joined.boldTitle then theme.TextDefault.Color else theme.TextEmphasis.Color,
		titleTextSize = font.Header2.RelativeSize * font.BaseSize,

		secondaryTitleFont = tokens.Typography.TitleLarge.Font,
		secondaryTitleTextTransparency = theme.TextMuted.Transparency,
		secondaryTitleTextColor3 = theme.TextMuted.Color,
		secondaryTitleTextSize = font.Header2.RelativeSize * font.BaseSize,

		showDivider = joined.showDivider,
		dividerTransparency = theme.Divider.Transparency,
		dividerColor3 = theme.Divider.Color,

		avatarCircleSize = tokens.Size.Size_1000,
		avatarCircleCellWidth = tokens.Size.Size_1200,
		hideLeftAvatarPadding = joined.hideLeftAvatarPadding,
		paddingLeft = joined.paddingLeft,
		paddingRight = joined.paddingRight,
		isRobloxSubscriber = joined.isRobloxSubscriber,
	}, joined.children or {})
end

return React.memo(StyledCell)