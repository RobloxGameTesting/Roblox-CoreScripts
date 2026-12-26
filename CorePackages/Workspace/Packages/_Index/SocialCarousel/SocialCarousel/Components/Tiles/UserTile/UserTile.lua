local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent
local React = require(parent.React)
local SocialCommon = require(parent.SocialCommon)
local UserTile2 = require(parent.UserTile).UserTile
local LayoutMode = require(parent.UserTile).LayoutMode
local Foundation = require(parent.Foundation)

local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View
local IconButton = Foundation.IconButton
local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize
local convertToFoundationPresenceEnum = SocialCommon.Utils.convertToFoundationPresenceEnum
local PresenceTypes = SocialCommon.Enums.PresenceTypes
local Enums = require(SocialCarousel.Common.Enums)
local MarqueePlayStatus = Enums.MarqueePlayStatus

local FFlagFriendsCarouselProfileFrameEnabled = require(SocialCarousel.Flags.FFlagFriendsCarouselProfileFrameEnabled)
local FFlagSocialCarouselShowPlusBadge = require(SocialCarousel.Flags.FFlagSocialCarouselShowPlusBadge)
local FFlagSocialCarouselInGameTitleMarquee = require(parent.SharedFlags).FFlagSocialCarouselInGameTitleMarquee
local FFlagShowRequestsInCarouselForAllUsers = require(parent.SharedFlags).FFlagShowRequestsInCarouselForAllUsers
local FFlagSocialCarouselBuildPresence = require(parent.SharedFlags).FFlagSocialCarouselBuildPresence
local FFlagSocialCarouselXSmallTileText = require(SocialCarousel.Flags.FFlagSocialCarouselXSmallTileText)
local FFlagSocialCarouselInGamePlayIcon = require(parent.SharedFlags).FFlagSocialCarouselInGamePlayIcon
local defineFastFlag = game:DefineFastFlag("SocialCarouselPlayIconSmallGlyph", false)
local useXSmallTileTypography = require(SocialCarousel.Hooks.useXSmallTileTypography)
local MarqueeScrollContext = require(SocialCarousel.Stores.MarqueeSession.MarqueeScrollContext).MarqueeScrollContext

local MarqueeText
if FFlagSocialCarouselInGameTitleMarquee then
	MarqueeText = require(SocialCarousel.Components.MarqueeText.MarqueeText)
end

local function UserTileMarqueeListener(data)
	local tileRef = data.tileRef
	local buttonRef = data.buttonRef
	local onManualMarqueeStart = data.onManualMarqueeStart
	local onManualMarqueeEnd = data.onManualMarqueeEnd
	local friendId = data.friendId
	local marqueeOnFocusEnabled = data.marqueeOnFocusEnabled

	React.useEffect(function()
		local current = if tileRef ~= nil then tileRef.current else nil
		if current == nil or not current:IsA("GuiObject") then
			return
		end
		local currentCurrent = current

		current:SetAttribute(Enums.MarqueeFriendIdAttribute, friendId)
		local current2 = if FFlagSocialCarouselInGamePlayIcon and buttonRef ~= nil then buttonRef.current else nil
		if current2 ~= nil then
			currentCurrent = current2
		elseif not current:IsA("GuiButton") then
			for _, button in current:GetDescendants() do
				if button:IsA("GuiButton") then
					currentCurrent = button
					break
				end
			end
		end
		local mouseEnterConnection = currentCurrent.MouseEnter:Connect(function()
			onManualMarqueeStart(friendId)
		end)
		local mouseLeaveConnection = currentCurrent.MouseLeave:Connect(function()
			if onManualMarqueeEnd then
				onManualMarqueeEnd(friendId)
			end
		end)
		local selectionGainedConnection
		local selectionLostConnection
		if marqueeOnFocusEnabled then
			if game:GetService("GuiService").SelectedCoreObject == currentCurrent then
				onManualMarqueeStart(friendId)
			end
			selectionGainedConnection = currentCurrent.SelectionGained:Connect(function()
				onManualMarqueeStart(friendId)
			end)
			selectionLostConnection = currentCurrent.SelectionLost:Connect(function()
				if onManualMarqueeEnd then
					onManualMarqueeEnd(friendId)
				end
			end)
		end
		return function()
			current:SetAttribute(Enums.MarqueeFriendIdAttribute, nil)
			mouseEnterConnection:Disconnect()
			mouseLeaveConnection:Disconnect()
			if selectionGainedConnection then
				selectionGainedConnection:Disconnect()
			end
			if selectionLostConnection then
				selectionLostConnection:Disconnect()
			end

			if onManualMarqueeEnd then
				onManualMarqueeEnd(friendId)
			end
		end
	end, { tileRef, buttonRef, onManualMarqueeStart, onManualMarqueeEnd, friendId, marqueeOnFocusEnabled })
	return nil
end

local function UserTile(props)
	local tokens = useTokens()
	local xSmallTileTypography = if FFlagSocialCarouselXSmallTileText then useXSmallTileTypography() else nil
	local ref = if FFlagSocialCarouselInGamePlayIcon then React.useRef(nil) else nil
	local userPresenceType
	if props.item.presence ~= nil then
		userPresenceType = Foundation.Enums.UserPresence[convertToFoundationPresenceEnum(props.item.presence.userPresenceType)]
	else
		userPresenceType = Foundation.Enums.UserPresence.None
	end

	local subtitle = props.contextualText
	if FFlagSocialCarouselInGameTitleMarquee then
		local marqueeScroll = React.useContext(MarqueeScrollContext)
		React.useEffect(function()
			if marqueeScroll ~= nil and props.playStatus == MarqueePlayStatus.Idle then
				marqueeScroll.clearCurrentScroll(props.item.id)
			end
		end, { marqueeScroll, props.playStatus, props.item.id })
		local presence = props.item.presence
		local lastLocation
		if presence and presence.userPresenceType == PresenceTypes.InGame then
			lastLocation = presence.lastLocation
		end

		if
			lastLocation ~= nil
			and lastLocation ~= ""
			and props.contextualText == lastLocation
			and props.playStatus ~= nil
			and MarqueeText
		then
			local onMarqueeFinished = props.onMarqueeFinished
			local playStatus
			if props.playStatus ~= nil then
				playStatus = props.playStatus
			else
				playStatus = MarqueePlayStatus.Idle
			end
			local id = props.item.id
			local flag = playStatus ~= MarqueePlayStatus.Idle
			subtitle = React.createElement(MarqueeText, {
				text = lastLocation,
				playStatus = playStatus,
				fontStyle = if xSmallTileTypography then xSmallTileTypography.label else tokens.Typography.LabelSmall,
				LayoutOrder = 2,
				maxLoops = if onMarqueeFinished ~= nil then 1 else nil,
				runId = props.marqueeRunId,
				holdForNextLoop = onMarqueeFinished ~= nil,
				marqueeShortTitlesEnabled = props.marqueeShortTitlesEnabled == true,
				initialOffset = if marqueeScroll ~= nil and flag then marqueeScroll.initialOffsetFor(id) else nil,
				saveOffset = if marqueeScroll ~= nil and flag
					then function(p: number)
						marqueeScroll.saveOffset(id, p)
					end
					else nil,

				onFinished = if marqueeScroll ~= nil or onMarqueeFinished ~= nil
					then function()
						if marqueeScroll ~= nil then
							marqueeScroll.clearCurrentScroll(id)
						end
						if onMarqueeFinished ~= nil then
							onMarqueeFinished(id)
						end
					end
					else nil,
			})
		end
	end

	return React.createElement(
		View,
		{
			tag = "auto-none",
			Size = props.itemSize,
			LayoutOrder = props.index,
			ref = props.tileRef,
			selection = if props.selectionOrder
				then {
					SelectionOrder = props.selectionOrder,
					Selectable = true,
				}
				else nil,
		},
		{
			MarqueeListener = if FFlagSocialCarouselInGameTitleMarquee and props.onManualMarqueeStart ~= nil
				then React.createElement(UserTileMarqueeListener, {
					tileRef = props.tileRef,
					buttonRef = ref,
					friendId = props.item.id,
					onManualMarqueeStart = props.onManualMarqueeStart,
					onManualMarqueeEnd = props.onManualMarqueeEnd,
					marqueeOnFocusEnabled = props.marqueeOnFocusEnabled,
				})
				else nil,

			Content = React.createElement(UserTile2, {
				layoutMode = LayoutMode.compact,
				userId = props.item.id,
				title = props.name,
				subtitle = subtitle,
				titleStyle = if xSmallTileTypography then xSmallTileTypography.title else tokens.Typography.TitleSmall,
				subtitleStyle =
					if xSmallTileTypography then xSmallTileTypography.label else tokens.Typography.LabelSmall,
				contextualInfo = if FFlagSocialCarouselBuildPresence then props.contextualInfo else nil,
				contextualInfoIcon = if FFlagSocialCarouselBuildPresence then props.contextualInfoIcon else nil,
				contextualInfoStyle = if FFlagSocialCarouselBuildPresence
					then (if xSmallTileTypography then xSmallTileTypography.label else tokens.Typography.LabelSmall)
					else nil,

				userPresenceType = userPresenceType,
				onActivated = props.onActivated,
				titleIcon = props.titleIcon,
				overlayIcon = if FFlagShowRequestsInCarouselForAllUsers then props.overlayIcon else nil,
				includeProfileFrame = FFlagFriendsCarouselProfileFrameEnabled,
				isRobloxSubscriber = if FFlagSocialCarouselShowPlusBadge then props.isRobloxSubscriber else nil,
				buttonRef = ref,
			}),
			TextTapTarget = if FFlagSocialCarouselInGamePlayIcon and props.onTextActivated
				then React.createElement(View, {
					tag = "size-full-full",
					ZIndex = 2,
					onActivated = props.onTextActivated,
					testId = `--social-social-carousel-view-tile-text-{props.item.id}`,
					stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
					selection = { Selectable = false },
				})
				else nil,
			AvatarTapTarget = if FFlagSocialCarouselInGamePlayIcon and props.onTextActivated
				then React.createElement(View, {
					tag = "size-full-full aspect-1-1",
					ZIndex = 3,
					onActivated = props.onActivated,
					testId = `--social-social-carousel-view-tile-avatar-{props.item.id}`,
					stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
					selection = { Selectable = false },
				})
				else nil,
			PlayIconOverlay = if FFlagSocialCarouselInGamePlayIcon and props.showPlayIcon
				then React.createElement(
					View,
					{ tag = "size-full-full aspect-1-1", ZIndex = 4 },
					{
						PlayIconBackplate = React.createElement(View, {
							tag = "anchor-center-center size-800-800 radius-circle bg-surface-0",
							Position = UDim2.new(0.5, 0, 1, -tokens.Gap.Small),
						}, {
							PlayIcon = React.createElement(IconButton, {
								icon = defineFastFlag and "play-small" or "play-large",
								variant = ButtonVariant.Standard,
								size = InputSize.XSmall,
								isCircular = true,
								onActivated = props.onPlayIconActivated or props.onActivated,
								testId = `--social-social-carousel-iconbutton-play-{props.item.id}`,
								AnchorPoint = Vector2.new(0.5, 0.5),
								Position = UDim2.fromScale(0.5, 0.5),
								Selectable = false,
							}),
						}),
					}
				)
				else nil,
		}
	)
end

return UserTile