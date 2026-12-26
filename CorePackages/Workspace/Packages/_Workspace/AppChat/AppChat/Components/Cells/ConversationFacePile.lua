local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Logger = require(parent.Loggers).Logger
local React = require(parent.React)
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local Foundation = require(parent.Foundation)
local FFlagEnableBlackbirdCheck = require(parent.SharedFlags).FFlagEnableBlackbirdCheck
local escapeRichFormatting = require(parent.InlineRichText).escapeRichFormatting
local useIsRobloxSubscriber = require(parent.UserProfiles).Hooks.useIsRobloxSubscriber
local UserTile = require(parent.UserTile).UserTile
local LayoutMode = require(parent.UserTile).LayoutMode
local DataHydration = require(parent.DataHydration)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local result = Logger:new(script.Name)

local useFoundationPresence = require(AppChat.Hooks.useFoundationPresence)

local UserPresence = Foundation.Enums.UserPresence

local PresenceType = DataHydration.Presence.PresenceEnums.PresenceType
local presenceStore = DataHydration.Presence.PresenceStore.get()

local function groupPresenceAggregateEquals(a, b): boolean
	return a.hasInExperienceUser == b.hasInExperienceUser and a.hasOnlineUser == b.hasOnlineUser
end

local function getParticipantId(participant): string? -- 2 equivalent calls inferred from this helper
	if type(participant) == "table" then
		local id = participant.id or participant.userId
		return if id ~= nil then tostring(id) else nil
	end

	return if participant ~= nil then tostring(participant) else nil
end

local function getNonEmptyLocalUserId(localUserId): string? -- 2 equivalent calls inferred from this helper
	if localUserId == nil or localUserId == "" then
		return nil
	end

	return tostring(localUserId)
end

local function ConversationFacePileInner(props)
	local conversationId = props.conversationId
	local localUserId = useLocalUserId()
	local nonEmptyLocalUserId = getNonEmptyLocalUserId(props.localUserId) or getNonEmptyLocalUserId(localUserId) or "" -- inferred equivalent call

	local callback = React.useCallback(function(p)
		if p and p.ChatAppReducer and p.ChatAppReducer.Conversations then
			return p.ChatAppReducer.Conversations[conversationId]
		end

		return nil
	end, { conversationId })
	local result = useSelector(callback)
	local participants = props.participants or (if result and result.participants then result.participants else {})

	local userIds = {}
	if #participants == 1 then
		table.insert(userIds, nonEmptyLocalUserId)
	else
		for _, participant in participants do
			local participantId = getParticipantId(participant) -- inferred equivalent call
			if participantId and tostring(participantId) ~= tostring(nonEmptyLocalUserId) then
				table.insert(userIds, participantId)
			end
		end
	end

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local hasInExperienceUser = false
			local hasOnlineUser = false

			for _, userId in userIds do
				local data = presenceStore.GetPresenceByUserId(userId).data(p)
				if data then
					local userPresenceType = data.userPresenceType

					if userPresenceType == PresenceType.InGame or userPresenceType == PresenceType.InStudio then
						hasInExperienceUser = true
					elseif userPresenceType == PresenceType.Online then
						hasOnlineUser = true
					end
				end
			end

			return {
				hasInExperienceUser = hasInExperienceUser,
				hasOnlineUser = hasOnlineUser,
			}
		end, groupPresenceAggregateEquals)
	end, { table.concat(userIds, ",") })

	local signalState = SignalsReact.useSignalState(computed)

	local userId = userIds[1] or nonEmptyLocalUserId
	local foundationPresence = useFoundationPresence(userId)

	local userPresenceType = UserPresence.None
	if #userIds >= 2 then
		local hasInExperienceUser = if signalState then signalState.hasInExperienceUser else false
		local hasOnlineUser = if signalState then signalState.hasOnlineUser else false

		if hasInExperienceUser then
			userPresenceType = UserPresence.InExperience
		elseif hasOnlineUser then
			userPresenceType = UserPresence.Active
		end
	else
		userPresenceType = foundationPresence.presence
	end

	local foundParticipantId
	if FFlagEnableBlackbirdCheck and #participants == 2 then
		for _, participant in participants do
			local participantId = getParticipantId(participant) -- inferred equivalent call
			if participantId and tostring(participantId) ~= tostring(nonEmptyLocalUserId) then
				participantId = tostring(participantId)
				foundParticipantId = participantId
				break
			end
		end
	end
	local isRobloxSubscriber = useIsRobloxSubscriber(foundParticipantId)

	return React.createElement(UserTile, {
		userId = userId,
		facePileSecondUserId = userIds[2] or nil,
		layoutMode = LayoutMode.wide,
		title = if props.titleText then escapeRichFormatting(props.titleText) else props.titleText,
		subtitle = if props.subtitleText then escapeRichFormatting(props.subtitleText) else props.subtitleText,
		titleStyle = props.titleStyle,
		subtitleStyle = props.subtitleStyle,
		userPresenceType = userPresenceType,
		onActivated = props.onActivated,
		selectable = props.selectable,
		customTextTruncation = Enum.TextTruncate.SplitWord,
		trustedConnectionIndicatorEnabled = props.trustedConnectionIndicatorEnabled,
		isRobloxSubscriber = if FFlagEnableBlackbirdCheck then isRobloxSubscriber else nil,
		shouldShowUnfilteredChatIndicator = props.shouldShowUnfilteredChatIndicator,
	})
end

local function ConversationFacePile(props)
	local conversationId = props.conversationId
	if not conversationId or conversationId == "" then
		result:warning("conversationId cannot be nil nor an empty string")
		return nil
	end

	local clone = table.clone(props)
	clone.conversationId = conversationId
	return React.createElement(ConversationFacePileInner, clone)
end

return ConversationFacePile