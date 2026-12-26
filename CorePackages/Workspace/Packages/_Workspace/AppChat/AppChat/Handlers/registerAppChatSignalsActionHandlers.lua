local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local ActionHandlers = require(parent.SignalsMiddleware).ActionHandlers

local FFlagAppChatUseSignalsForChatSettings = require(AppChat.Flags.FFlagAppChatUseSignalsForChatSettings)
local FFlagAppChatUseSignalsForModals = require(AppChat.Flags.FFlagAppChatUseSignalsForModals)

local function isAuthenticatedUserId(userId: string?): boolean -- 1 equivalent call inferred from this helper
	if typeof(userId) ~= "string" or userId == "" then
		return false
	end
	local number = tonumber(userId)
	if number ~= nil then
		return number > 0
	end
	return true
end

local function getModalsStore() -- 14 equivalent calls inferred from this helper
	return require(AppChat.Stores.GetModalsStore)(false)
end

local function registerModalsHandlers(name)
	ActionHandlers.register(name, "GetChatLandingModal_Succeeded", function(p): boolean
		if p.responseBody ~= nil then
			getModalsStore().setChatLandingModal(p.responseBody) -- inferred equivalent call
		end
		return false
	end)
	ActionHandlers.register(name, "GetModalSequence_Succeeded", function(p): boolean
		local postBody = p.postBody
		local id = postBody and postBody.conversation_id
		local friend_id = postBody and postBody.friend_id
		if friend_id and not id then
			local ConversationChannels = require(AppChat.Models.ConversationChannels)
			id = ConversationChannels.getFriendConversationId({ friend_id })
		end

		local modalSequence = require(parent.AppChatNetworking).Constants.ModalSequence
		local modal_sequence = postBody and postBody.modal_sequence
		if modal_sequence == modalSequence.ConversationOverlay then
			if id and p.responseBody ~= nil then
				getModalsStore().setConversationOverlay(id, p.responseBody) -- inferred equivalent call
			end
		elseif modal_sequence == modalSequence.ConversationTopModal then
			if id and p.responseBody ~= nil then
				getModalsStore().setConversationTopModal(id, p.responseBody) -- inferred equivalent call
			end
		elseif modal_sequence == modalSequence.ConversationBottomModal then
			if id and p.responseBody ~= nil then
				getModalsStore().setConversationBottomModal(id, p.responseBody) -- inferred equivalent call
			end
		else
			local Logger = require(AppChat.Logger)
			Logger:warning(`GetModalSequence.Succeeded with unsupported modal sequence: {modal_sequence}`)
		end
		return false
	end)
	ActionHandlers.register(name, "GetPendingStateModal_Succeeded", function(p): boolean
		local conversation_id = p.postBody and p.postBody.conversation_id
		if conversation_id and p.responseBody ~= nil then
			getModalsStore().setPendingStateModal(conversation_id, p.responseBody) -- inferred equivalent call
		end
		return false
	end)
	ActionHandlers.register(name, "DismissedChatModal", function(p): boolean
		getModalsStore().dismissedChatModal(p.modalSequence, p.key) -- inferred equivalent call
		return false
	end)
	ActionHandlers.register(name, "DismissedAllConversationModalsForSequence", function(p): boolean
		getModalsStore().dismissedAllConversationModalsForSequence(p.modalSequence) -- inferred equivalent call
		return false
	end)
	ActionHandlers.register(name, "RemovedConversation", function(p): boolean
		getModalsStore().removedConversation(p.conversationId) -- inferred equivalent call
		return false
	end)
	ActionHandlers.register(name, "FriendConversationCreated", function(p): boolean
		getModalsStore().friendConversationCreated(p.oldFriendConversationId, p.newConversationId) -- inferred equivalent call
		return false
	end)

	ActionHandlers.register(name, "DEBUG_ShowChatLandingAgeVerifiedTimedModal", function(): boolean
		local DebugModalConfigurations = require(AppChat.Models.DebugModalConfigurations)
		getModalsStore().setChatLandingModal(DebugModalConfigurations.chatLandingAgeVerifiedTimedModal()) -- inferred equivalent call
		return false
	end)
	ActionHandlers.register(name, "DEBUG_ShowAppChatFaeUpsell", function(): boolean
		local DebugModalConfigurations = require(AppChat.Models.DebugModalConfigurations)
		getModalsStore().setChatLandingModal(DebugModalConfigurations.faeUpsell()) -- inferred equivalent call
		return false
	end)
	ActionHandlers.register(name, "DEBUG_ShowNewTCOverlay", function(p): boolean
		local DebugModalConfigurations = require(AppChat.Models.DebugModalConfigurations)
		getModalsStore().setConversationOverlay( -- inferred equivalent call
			p.conversationId,
			DebugModalConfigurations.conversationOverlay(p.modalVariant)
		)
		return false
	end)
	ActionHandlers.register(name, "DEBUG_ShowNewTopModal", function(p): boolean
		local DebugModalConfigurations = require(AppChat.Models.DebugModalConfigurations)
		getModalsStore().setConversationTopModal( -- inferred equivalent call
			p.conversationId,
			DebugModalConfigurations.conversationTopModal(p.modalVariant)
		)
		return false
	end)
	ActionHandlers.register(name, "DEBUG_DismissChatLandingModal", function(): boolean
		getModalsStore().setChatLandingModal(nil) -- inferred equivalent call
		return false
	end)
end

return function(name)
	ActionHandlers.register(name, "EnteredChatFromEntryPoint", function(p): boolean
		local GetLastEntryPointStore = require(AppChat.Stores.GetLastEntryPointStore)
		GetLastEntryPointStore(false).enteredChatFromEntryPoint(p.entryPoint)
		return false
	end)

	ActionHandlers.register(name, "NavigateIntoChat", function(p): boolean
		local GetExternalNavigationRequestStore = require(AppChat.Stores.GetExternalNavigationRequestStore)
		GetExternalNavigationRequestStore(false).navigateIntoChat(p.screen, p.params)
		return false
	end)

	if FFlagAppChatUseSignalsForChatSettings then
		local lastUserId
		local flag = false

		local function clearUserChatState()
			local GetFriendsChatMetadataStore = require(AppChat.Stores.GetFriendsChatMetadataStore)
			local GetFriendsChatSettingsStore = require(AppChat.Stores.GetFriendsChatSettingsStore)
			local friendsChatSettingsStore = GetFriendsChatSettingsStore(false)
			GetFriendsChatMetadataStore(false).clear()
			friendsChatSettingsStore.clearDebugGroupChatToggle()
			friendsChatSettingsStore.setThirdPartyChatRestrictionStatus(friendsChatSettingsStore.getThirdPartyChatRestrictionStatus(false))
		end

		ActionHandlers.register(name, "GetMetadata_Succeeded", function(p): boolean
			local GetFriendsChatMetadataStore = require(AppChat.Stores.GetFriendsChatMetadataStore)
			local GetFriendsChatSettingsStore = require(AppChat.Stores.GetFriendsChatSettingsStore)
			GetFriendsChatMetadataStore(false).updateFriendsChatMetadata(p.responseBody)
			GetFriendsChatSettingsStore(false).clearDebugGroupChatToggle()
			return false
		end)
		ActionHandlers.register(name, "ThirdPartyChatSettingsLoaded", function(p): boolean
			local GetFriendsChatSettingsStore = require(AppChat.Stores.GetFriendsChatSettingsStore)
			GetFriendsChatSettingsStore(false).setThirdPartyChatRestrictionStatus(p.status)
			return false
		end)
		ActionHandlers.register(name, "Debug_GroupChatEnabledToggled", function(_): boolean
			local GetFriendsChatSettingsStore = require(AppChat.Stores.GetFriendsChatSettingsStore)
			GetFriendsChatSettingsStore(false).toggleDebugGroupChatEnabled()
			return false
		end)
		ActionHandlers.register(name, "ClearUserSpecificData", function(_): boolean
			flag = true
			lastUserId = nil
			clearUserChatState()
			return false
		end)
		ActionHandlers.register(name, "SetLocalUserId", function(p): boolean
			local userId = p.userId
			local flag2 = lastUserId ~= nil and userId ~= lastUserId
			if flag or flag2 then
				clearUserChatState()
			end

			if isAuthenticatedUserId(userId) then -- inferred equivalent call
				lastUserId = userId
				flag = false
			elseif lastUserId ~= nil then
				lastUserId = nil
				flag = true
			end
			return false
		end)
	end

	if FFlagAppChatUseSignalsForModals then
		registerModalsHandlers(name)
	end
end