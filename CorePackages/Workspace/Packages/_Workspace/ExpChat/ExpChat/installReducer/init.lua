local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Rodux = require(parent.Rodux)
local ExpChatShared = require(parent.ExpChatShared)

local getEnableChatInputBarConfigurationAutocompleteEnabled = require(ExpChat.Flags.getEnableChatInputBarConfigurationAutocompleteEnabled)
local getFFlagUnreduxLastInputTypeChanged = require(ExpChat.Flags.getFFlagUnreduxLastInputTypeChanged)
local FFlagEnableVerifiedBadgeStore = require(parent.SharedFlags).FFlagEnableVerifiedBadgeStore
local FFlagExpChatUseChannelTabsStore = require(parent.SharedFlags).FFlagExpChatUseChannelTabsStore

return Rodux.combineReducers({
	ChatIntervention = require(script.ChatInterventionReducer),
	Messages = require(script.Messages),
	MutedUsers = ExpChatShared.Reducers.MutedUsers,
	VerifiedUsers = if FFlagEnableVerifiedBadgeStore then nil else require(script.VerifiedUsers),
	Players = ExpChatShared.Reducers.Players,
	LocalCharacter = ExpChatShared.Reducers.LocalCharacter,
	TextChannels = ExpChatShared.Reducers.TextChannels,
	ChatVisibility = require(script.ChatVisibility),
	CanLocalUserChat = require(script.CanLocalUserChat),
	LocalTeam = ExpChatShared.Reducers.LocalTeam,
	isUsingTouch = if not getFFlagUnreduxLastInputTypeChanged() then require(script.isUsingTouch) else nil,
	isUsingGamepad = if not getFFlagUnreduxLastInputTypeChanged() then require(script.isUsingGamepad) else nil,
	shouldFocusChatInputBar = require(script.shouldFocusChatInputBar),
	Voice = require(script.Voice),
	BubbleChatSettings = require(script.BubbleChat),
	LegacyBubbleChatSettings = require(script.BubbleChat.LegacyChatReducer),
	ChatLayout = require(script.ChatLayout),
	AutoCastCommands = ExpChatShared.Reducers.AutoCastCommands,
	Adornees = require(script.Adornees),
	ClientSettings = require(script.ClientSettings),
	AutocompleteDropdown = getEnableChatInputBarConfigurationAutocompleteEnabled() and require(
		script.AutocompleteDropdown
	) or nil,
	ChannelTabs = if FFlagExpChatUseChannelTabsStore then nil else require(script.ChannelTabs),
	ReverseNudgeToxicUsers = require(script.ReverseNudgeToxicUsers),
})