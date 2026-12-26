local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local DataHydration = require(parent.DataHydration)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local FFlagAppChatUseProfileFrameThumbnail = require(AppChat.Flags.FFlagAppChatUseProfileFrameThumbnail)
local FFlagAppChatBindingFacePileUserTileParity = require(AppChat.Flags.FFlagAppChatBindingFacePileUserTileParity)
local GetConversationStore = require(AppChat.Stores.GetConversationStore)
local getStandardSizeAvatarHeadShotRbxthumb = require(parent.UserLib).Utils.getStandardSizeAvatarHeadShotRbxthumb

local Avatar = Foundation.Avatar
local AvatarSize = Foundation.Enums.AvatarSize
local Image = Foundation.Image
local View = Foundation.View
local useCumulativeBackground = Foundation.Hooks.useCumulativeBackground
local presenceStore = DataHydration.Presence.PresenceStore.get()
local PresenceType = DataHydration.Presence.PresenceEnums.PresenceType

local function getParticipantId(participant): string? -- 1 equivalent call inferred from this helper
	if type(participant) == "table" then
		local id = participant.id or participant.userId
		return if id ~= nil then tostring(id) else nil
	end
	return if participant ~= nil then tostring(participant) else nil
end

local function getParticipantIds(p, p2)
	local presentationSignal = p.presentationSignal(p2)
	local localUserId = if presentationSignal.localUserId ~= nil then tostring(presentationSignal.localUserId) else ""
	local conversation = GetConversationStore(false).getConversation(p.id, p2)
	local participants
	if conversation ~= nil and conversation.participants ~= nil then
		participants = conversation.participants
	else
		participants = {}
	end
	local participantIds = {}

	if #participants == 1 then
		table.insert(participantIds, localUserId)
	else
		for _, participant in participants do
			local participantId = getParticipantId(participant) -- inferred equivalent call
			if participantId ~= nil and participantId ~= localUserId then
				table.insert(participantIds, participantId)
			end
		end
	end

	return participantIds
end

local function getAvatarIds(a, b) -- 3 equivalent calls inferred from this helper
	local participantIds = getParticipantIds(a, b)
	return {
		primary = participantIds[1] or "",
		secondary = participantIds[2],
	}
end

local function getHeadshotImage(userId: number, flag: boolean, flag2: boolean?)
	if not flag or userId == 0 then
		return ""
	end
	return getStandardSizeAvatarHeadShotRbxthumb(tostring(userId), flag2)
end

local function ConversationFacePileBinding(props)
	local tokens = Foundation.Hooks.useTokens()
	local shift_300 = tokens.Color.Shift.Shift_300

	local callback = React.useCallback(function(a, b)
		return tonumber(getAvatarIds(a, b).primary) or 0 -- inferred equivalent call
	end, {})
	local callback2 = React.useCallback(function(a, b)
		return tonumber(getAvatarIds(a, b).secondary) or 0 -- inferred equivalent call
	end, {})
	local callback3 = React.useCallback(function(a, b)
		return getAvatarIds(a, b).secondary ~= nil -- inferred equivalent call
	end, {})
	local callback4 = React.useCallback(function(p, p2): boolean
		for _, participantId in getParticipantIds(p, p2) do
			local data = presenceStore.GetPresenceByUserId(participantId).data(p2)
			if data ~= nil then
				local userPresenceType = data.userPresenceType

				if
					userPresenceType == PresenceType.InGame
					or userPresenceType == PresenceType.InStudio
					or userPresenceType == PresenceType.Online
				then
					return true
				end
			end
		end
		return false
	end, {})

	local userId = SignalsReact.useSignalBinding(function(p)
		return callback(props.itemSignal(p), p)
	end)
	local userId2 = SignalsReact.useSignalBinding(function(p)
		return callback2(props.itemSignal(p), p)
	end)
	local signalBinding = SignalsReact.useSignalBinding(function(p)
		return callback3(props.itemSignal(p), p)
	end)
	local visible = SignalsReact.useSignalBinding(function(p)
		return callback4(props.itemSignal(p), p)
	end)
	local signalBindingVisible = signalBinding:map(function(value)
		return not value
	end)

	local backgroundStyle
	if FFlagAppChatBindingFacePileUserTileParity then
		backgroundStyle = useCumulativeBackground(tokens.Color.Surface.Surface_0, shift_300)
	end

	local presence = React.createElement(Image, {
		Image = "component_assets/circle_16",
		Position = UDim2.new(0.8536, tokens.Stroke.Thicker, 0.8536, tokens.Stroke.Thicker),
		Size = UDim2.new(0.125, 4, 0.125, 4),
		Visible = visible,
		ZIndex = 3,
		imageStyle = tokens.Color.System.Success,
		stroke = {
			Thickness = tokens.Stroke.Thicker,
			Color = tokens.Color.Surface.Surface_100.Color3,
		},
		tag = "anchor-center-center radius-circle bg-surface-100",
		testId = "conversation-face-pile-presence",
	})

	if FFlagAppChatBindingFacePileUserTileParity then
		local joinedBindings = React.joinBindings({ userId = userId, hasSecondary = signalBinding })
		local image = joinedBindings:map(function(value)
			return getHeadshotImage(value.userId, not value.hasSecondary, FFlagAppChatUseProfileFrameThumbnail)
		end)
		local joinedBindingsImage = joinedBindings:map(function(value)
			return getHeadshotImage(value.userId, value.hasSecondary)
		end)
		local image2 = React.joinBindings({ userId = userId2, hasSecondary = signalBinding }):map(function(value)
			return getHeadshotImage(value.userId, value.hasSecondary)
		end)

		return React.createElement(
			View,
			{ tag = "position-center-center anchor-center-center size-full" },
			{
				Primary = React.createElement(View, {
					tag = "size-full",
					testId = "conversation-face-pile-primary",
					Visible = signalBindingVisible,
				}, {
					Image = React.createElement(Image, {
						backgroundStyle = shift_300,
						Image = image,
						tag = "position-center-center anchor-center-center size-full aspect-1-1 radius-circle",
						testId = "conversation-face-pile-primary--image",
					}),
				}),
				Group = React.createElement(View, {
					tag = "size-full",
					testId = "conversation-face-pile-group",
					Visible = signalBinding,
				}, {
					Primary = React.createElement(Image, {
						backgroundStyle = backgroundStyle,
						Image = joinedBindingsImage,
						Size = UDim2.fromScale(0.7, 0.7),
						tag = "position-bottom-left anchor-bottom-left aspect-1-1 radius-circle",
						testId = "conversation-face-pile-group-primary--image",
						ZIndex = 2,
					}),
					Secondary = React.createElement(Image, {
						backgroundStyle = backgroundStyle,
						Image = image2,
						Size = UDim2.fromScale(0.7, 0.7),
						tag = "position-top-right anchor-top-right aspect-1-1 radius-circle",
						testId = "conversation-face-pile-group-secondary--image",
						ZIndex = 1,
					}),
				}),
				Presence = presence,
			}
		)
	end

	return React.createElement(
		View,
		{ tag = "position-center-center anchor-center-center size-full" },
		{
			Primary = React.createElement(Avatar, {
				backgroundStyle = shift_300,
				includeProfileFrame = FFlagAppChatUseProfileFrameThumbnail,
				size = AvatarSize.Medium,
				testId = "conversation-face-pile-primary",
				userId = userId,
				Visible = signalBindingVisible,
			}),
			Group = React.createElement(View, {
				tag = "size-full",
				testId = "conversation-face-pile-group",
				Visible = signalBinding,
			}, {
				Primary = React.createElement(Avatar, {
					AnchorPoint = Vector2.new(0, 1),
					backplateStyle = tokens.Color.Surface.Surface_0,
					backgroundStyle = shift_300,
					Position = UDim2.fromScale(0, 1),
					size = AvatarSize.Small,
					testId = "conversation-face-pile-group-primary",
					userId = userId,
					ZIndex = 2,
				}),
				Secondary = React.createElement(Avatar, {
					AnchorPoint = Vector2.new(1, 0),
					backplateStyle = tokens.Color.Surface.Surface_0,
					backgroundStyle = shift_300,
					Position = UDim2.fromScale(1, 0),
					size = AvatarSize.Small,
					testId = "conversation-face-pile-group-secondary",
					userId = userId2,
					ZIndex = 1,
				}),
			}),
			Presence = presence,
		}
	)
end

return ConversationFacePileBinding