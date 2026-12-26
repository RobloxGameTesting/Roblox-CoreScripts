local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local ConversationOverlay = AppChatNetworking.Constants.ConversationOverlay
local Logger = require(AppChat.Logger)
local getDeepValue2 = require(AppChat.Utils.getDeepValue2)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local FFlagAppChatUseSignalsForModals = require(AppChat.Flags.FFlagAppChatUseSignalsForModals)
local GetModalsStore = if FFlagAppChatUseSignalsForModals then require(AppChat.Stores.GetModalsStore) else nil

local useConversationModal =
	if FFlagAppChatUseSignalsForModals then require(AppChat.Hooks.useConversationModal) else nil

local kindSet = {
	[ConversationOverlay.TrustedConnectionCreated] = true,
	[ConversationOverlay.AddTrustedConnectionU18] = true,
	[ConversationOverlay.TrustedConnectionRequestU18] = true,
}

local function useShouldShowConversationOverlay(p: string): boolean
	local kind

	if FFlagAppChatUseSignalsForModals then
		local conversationModal = useConversationModal(GetModalsStore(false).getConversationOverlays, p)
		kind = conversationModal and conversationModal.modal_variant or ConversationOverlay.None
	else
		kind = useSelector(function(p2)
			return getDeepValue2(p2, `ChatAppReducer.Modals.conversationOverlays.{p}.modal_variant`) or ""
		end)
	end

	local v = kind ~= "" and kindSet[kind]
	if not v and kind ~= ConversationOverlay.None and kind ~= "" then
		Logger:warning(
			`Unsupported ConversationOverlay modal variant: {kind} for conversationId: {p}`
		)
	end

	return not not v
end

return useShouldShowConversationOverlay