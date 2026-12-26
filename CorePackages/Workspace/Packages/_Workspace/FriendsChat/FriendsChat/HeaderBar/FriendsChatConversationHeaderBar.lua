local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local ExpChatShared = require(parent.ExpChatShared)
local SharedFlags = require(parent.SharedFlags)

local useInterpolatedClientSettings = require(parent.ExpChatIntegration.useInterpolatedClientSettings)
local useChatWindowSettings = require(parent.ExpChatIntegration.useChatWindowSettings)
local FFlagFriendsChatAddTopBarDivider = require(script.Parent.Parent.Flags.FFlagFriendsChatAddTopBarDivider)
local FriendsChatFacePile = require(script.Parent.FriendsChatFacePile)
local resolveFade = require(script.Parent.Parent.Utils.resolveFade)

local FFlagFriendsCallingClientGate_DEV = SharedFlags.FFlagFriendsCallingClientGate_DEV
local FFlagFriendsCallingAlwaysShowCallButton = SharedFlags.FFlagFriendsCallingAlwaysShowCallButton
local FFlagFriendsCallingDebugTraceLua = require(parent.FriendsCalling.FFlagFriendsCallingDebugTraceLua)
local FriendsCallingTelemetrySurface = require(parent.FriendsCalling.FriendsCallingTelemetrySurface)

local useIsCallButtonEligible =
	if FFlagFriendsCallingClientGate_DEV then require(parent.AppChat.useIsCallButtonEligible) else nil

local useIsCallButtonDisabled =
	if FFlagFriendsCallingClientGate_DEV then require(parent.FriendsCalling.useIsCallButtonDisabled) else nil

local startConversationCall =
	if FFlagFriendsCallingClientGate_DEV then require(parent.AppChat.startConversationCall) else nil

local FFlagFriendsCallingBugBashReportInChat = require(parent.FriendsCalling.FFlagFriendsCallingBugBashReportInChat)

local BugBashReportButton =
	if FFlagFriendsCallingBugBashReportInChat then require(parent.FriendsCalling.BugBashReportButton) else nil

local View = Foundation.View
local Divider = Foundation.Divider
local IconButton = Foundation.IconButton
local IconName = Foundation.Enums.IconName
local ButtonVariant = Foundation.Enums.ButtonVariant
local ButtonSize = Foundation.Enums.ButtonSize
local InputSize = Foundation.Enums.InputSize
local useTokens = Foundation.Hooks.useTokens

local result = ExpChatShared.Logger:new(script.Name)

local function FriendsChatConversationHeaderBar(props)
	local tokens = useTokens()
	local chatWindowSettings = useChatWindowSettings()
	local result2 = React.useMemo(function()
		return {
			BackgroundColor3 = chatWindowSettings.ChatWindowBackgroundColor3,
			BackgroundTransparency = chatWindowSettings.ChatWindowBackgroundTransparency,
		}
	end, { chatWindowSettings })

	local propsChatWindowSettings = props.chatWindowSettings
	local interpolatedClientSettings = useInterpolatedClientSettings(propsChatWindowSettings or result2)

	local fontFace = if propsChatWindowSettings then propsChatWindowSettings.FontFace else nil
	local result3 = React.useMemo(function()
		if fontFace == nil then
			return nil
		end
		local clone = table.clone(tokens.Typography.TitleMedium)

		if typeof(fontFace) == "Font" then
			clone.Font = Font.new(fontFace.Family, Enum.FontWeight.Bold, fontFace.Style)
		else
			clone.Font = fontFace
		end

		return { title = clone }
	end, { tokens, fontFace })

	local onBack = props.onBack

	local onActivated = React.useCallback(function()
		result:info("Back button activated")
		if onBack then
			onBack()
		end
	end, { onBack })

	local ref = React.useRef(nil)
	React.useEffect(function()
		local current = ref.current
		if current and props.onAbsoluteSizeChanged then
			props.onAbsoluteSizeChanged(current)
		end
	end, { props.onAbsoluteSizeChanged })

	local conversationId = props.conversationId

	local isCallButtonEligible
	if FFlagFriendsCallingClientGate_DEV and useIsCallButtonEligible then
		isCallButtonEligible = useIsCallButtonEligible(conversationId)
	else
		isCallButtonEligible = false
	end

	local isDisabled = if FFlagFriendsCallingClientGate_DEV then useIsCallButtonDisabled() else false

	local onActivated2 = if startConversationCall ~= nil
		then React.useCallback(function()
			if conversationId == nil then
				return
			end
			startConversationCall(
				conversationId,
				if FFlagFriendsCallingDebugTraceLua then FriendsCallingTelemetrySurface.FriendsChatConversationHeaderBar else nil
			)
		end, { conversationId })
		else nil

	local v = FFlagFriendsCallingClientGate_DEV
		and conversationId ~= nil
		and (isCallButtonEligible or FFlagFriendsCallingAlwaysShowCallButton)
		and onActivated2 ~= nil

	return React.createElement("Frame", {
		Name = "FriendsChatConversationHeaderBar",

		BackgroundColor3 = interpolatedClientSettings.BackgroundColor3 or tokens.Color.Surface.Surface_0.Color3,
		BackgroundTransparency = if props.suppressBackground
			then 1
			else resolveFade(interpolatedClientSettings.BackgroundTransparency, props.transparencyValue),
		Active = props.interactable == nil or props.interactable,
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
		LayoutOrder = props.layoutOrder,
		ZIndex = props.zIndex,
		[React.Change.AbsoluteSize] = props.onAbsoluteSizeChanged,
		[React.Event.MouseEnter] = props.onHovered,
		[React.Event.MouseLeave] = props.onUnhovered,
		ref = ref,
	}, {
		Content = React.createElement("CanvasGroup", {
			Name = "FriendsChatConversationHeaderContent",
			BackgroundTransparency = 1,
			GroupTransparency = resolveFade(0, props.transparencyValue),
			BorderSizePixel = 0,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, 0),
			Interactable = props.interactable,
			ZIndex = props.zIndex,
		}, {
			Row = React.createElement(
				View,
				{ tag = "row align-y-center gap-small size-full-0 auto-y padding-x-small padding-y-small" },
				{
					BackButton = React.createElement(IconButton, {
						icon = IconName.ChevronLargeLeft,
						variant = ButtonVariant.Utility,
						size = ButtonSize.XSmall,
						onActivated = onActivated,
						testId = "friends-chat-back-button",
						LayoutOrder = 1,
						ref = props.backButtonRef,
					}),
					FacePileContainer = React.createElement(
						View,
						{ tag = "fill size-0-800", LayoutOrder = 2 },
						{
							FacePile = React.createElement(FriendsChatFacePile, {
								participantUserIds = props.participantUserIds,
								localUserId = props.localUserId,
								titleText = props.titleText,
								titleStyle = if result3 then result3.title else nil,
								onActivated = props.onActivated,
								selectable = if props.onActivated ~= nil then true else nil,
							}),
						}
					),
					CallButton = if FFlagFriendsCallingClientGate_DEV and conversationId and (isCallButtonEligible or FFlagFriendsCallingAlwaysShowCallButton) and onActivated2
						then React.createElement(IconButton, {
							icon = IconName.Phone,
							isCircular = true,
							size = InputSize.Small,
							onActivated = onActivated2,
							isDisabled = isDisabled
								or FFlagFriendsCallingAlwaysShowCallButton and not isCallButtonEligible,
							testId = "friends-chat-call-button",
							LayoutOrder = 3,
						})
						else nil,

					BugBashReport = if FFlagFriendsCallingBugBashReportInChat and BugBashReportButton and v
						then React.createElement(BugBashReportButton, {
							size = InputSize.Small,
							testId = "friends-chat-bug-bash-button",
							LayoutOrder = 4,
						})
						else nil,
				}
			),

			BottomDivider = if FFlagFriendsChatAddTopBarDivider
				then React.createElement(Divider, {
					Position = UDim2.new(0, 0, 1, -1),
					Size = UDim2.new(1, 0, 0, 1),
					ZIndex = props.zIndex,
				})
				else nil,
		}),
	})
end

return FriendsChatConversationHeaderBar