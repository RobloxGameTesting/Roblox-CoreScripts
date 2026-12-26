local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local UserProfiles = require(parent.UserProfiles)

local FriendsChatTextMessage = require(script.Parent.Parent.Message.FriendsChatTextMessage)
local buildRowDisplay = require(script.Parent.Parent.Message.MessageDisplayStore.buildRowDisplay)
local FriendsChatOsaAcknowledgement = require(script.Parent.FriendsChatOsaAcknowledgement)

local FFlagFriendsChatDiscloseUpdateSecondVersion = SharedFlags.FFlagFriendsChatDiscloseUpdateSecondVersion

local UserProfileStore = UserProfiles.Stores.UserProfileStore

local function getProfileDisplayName(p, p2)
	if p == nil then
		return nil, false
	end
	if p.status == "failed" then
		return nil, true
	end

	local v = if p.data then p.data[1] else nil
	local names = if v then v.names else nil
	if names == nil then
		return nil, false
	end

	local combinedName = if names.getCombinedName then names.getCombinedName(p2) else nil
	if combinedName ~= nil and combinedName ~= "" then
		return combinedName, false
	end
	local displayName = if names.getDisplayName then names.getDisplayName(p2) else nil
	if displayName ~= nil and displayName ~= "" then
		return displayName, false
	end
	local username = if names.getUsername then names.getUsername(p2) else nil
	return username, false
end

local function buildDisplay(displayName: string?, flag: boolean, localize, systemTextSize: number?)
	local canSeeChatTerminology = UniversalAppPolicy.getAppFeaturePolicies().getCanSeeChatTerminology()
	local v = flag or displayName == nil

	local v2
	if canSeeChatTerminology then
		v2 = if v
			then FFlagFriendsChatDiscloseUpdateSecondVersion and "Feature.Chat.Heading.FirstConversationWithThisUser" or "Feature.Chat.Heading.SafeChattingWithThisUser"
			elseif FFlagFriendsChatDiscloseUpdateSecondVersion then {
				"Feature.Chat.Heading.FirstConversationWith",
				displayName = displayName,
			}
			else { "Feature.Chat.Heading.SafeChattingWithUsername", displayName = displayName }
	else
		v2 = v and "Feature.Chat.Heading.FirstInteractionWithThisPerson" or {
			"Feature.Chat.Heading.FirstInteractionWith",
			displayName = displayName,
		}
	end

	local text = canSeeChatTerminology and "Feature.Chat.Description.InlineContextCardDescription"
		or "Feature.Chat.Description.OSAContextCardDescription"
	return buildRowDisplay({
		kind = "systemMessage",
		body = `{localize(v2)}\n{localize(text)}`,
		variant = "default",
	}, {}, { systemTextSize = systemTextSize })
end

local function FriendsChatOsaSystemMessage(props)
	local ref = React.useRef(nil)
	FriendsChatOsaAcknowledgement.useAcknowledgement({
		conversationId = props.conversationId,
		userId = props.userId,
		guiObjectRef = ref,
	})

	local namesByUserIds = React.useMemo(function()
		return UserProfileStore.get().fetchNamesByUserIds({ props.userId })
	end, { props.userId })
	local getDisplayId = React.useCallback(function()
		return `osa-system-message-{props.conversationId}`
	end, { props.conversationId })
	local getLayoutOrder = React.useCallback(function()
		return 0
	end, {})
	local getDisplayFromId = React.useCallback(function(_: string?, p, p2)
		local profileDisplayName, v = getProfileDisplayName(namesByUserIds(p), p)
		return buildDisplay(
			profileDisplayName,
			v,
			if p2 and p2.localize then p2.localize else props.localize,
			if p2 then p2.systemTextSize else nil
		)
	end, { namesByUserIds, props.localize })

	return React.createElement(FriendsChatTextMessage, {
		getDisplayId = getDisplayId,
		getDisplayFromId = getDisplayFromId,
		getLayoutOrder = getLayoutOrder,
		chatWindowSettings = props.chatWindowSettings,
		textTransparency = props.textTransparency,
		isSpatialUIEnabled = props.isSpatialUIEnabled,
		localize = props.localize,
		guiObjectRef = ref,
	})
end

return FriendsChatOsaSystemMessage