local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState

local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local ExpChatShared = require(parent.ExpChatShared)

local getFFlagUseCharacterStore = ExpChatShared.Flags.getFFlagUseCharacterStore
local GetFFlagExpChatUseVoiceParticipantsStore = SharedFlags.GetFFlagExpChatUseVoiceParticipantsStore

local GetCharacterStore = require(ExpChat.Stores.GetCharacterStore)
local createCharacterStore = require(ExpChat.Stores.GetCharacterStore.createCharacterStore)
local GetVoiceStore = require(ExpChat.Stores.GetVoiceStore)
local createVoiceStore = require(ExpChat.Stores.GetVoiceStore.createVoiceStore)

local characterStore = if getFFlagUseCharacterStore() then GetCharacterStore(false) else nil
local voiceStore = if GetFFlagExpChatUseVoiceParticipantsStore() then GetVoiceStore(false) else nil

local function withSignalsData(p)
	return function(p2)
		local characters
		if getFFlagUseCharacterStore() and characterStore then
			local getCharacters = characterStore.getCharacters
			characters = useSignalState(getCharacters)
		end

		local voiceParticipants
		if GetFFlagExpChatUseVoiceParticipantsStore() and voiceStore then
			local getVoiceParticipants = voiceStore.getVoiceParticipants
			voiceParticipants = useSignalState(getVoiceParticipants)
		end

		local mockUserIdToPartOrModel
		local context = ExpChatShared.context
		local messagesStore = context and context.messagesStore
		if messagesStore then
			local getMockUserIdToPartOrModel = messagesStore.getMockUserIdToPartOrModel
			mockUserIdToPartOrModel = useSignalState(getMockUserIdToPartOrModel)
		end

		local clone = table.clone(p2)
		if getFFlagUseCharacterStore() then
			clone.characters = characters
		end
		if GetFFlagExpChatUseVoiceParticipantsStore() then
			clone.voiceParticipants = voiceParticipants
		end
		if mockUserIdToPartOrModel then
			clone.mockUserIdToPartOrModel = mockUserIdToPartOrModel
		end

		return React.createElement(p, clone)
	end
end

return withSignalsData