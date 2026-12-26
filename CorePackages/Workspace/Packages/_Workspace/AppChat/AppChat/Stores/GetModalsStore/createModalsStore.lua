local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local Signals = require(parent.Signals)
local SignalsExperimental = require(parent.SignalsExperimental)
local createSessionScopedSignal = require(parent.SignalsUtils).createSessionScopedSignal

local Logger = require(AppChat.Logger)

local FFlagEnableAEGIS2AppChatConversationBanner = require(parent.SharedFlags).FFlagEnableAEGIS2AppChatConversationBanner

local ModalSequence = AppChatNetworking.Constants.ModalSequence

local function withEntry(p, key: string, p2) -- 4 equivalent calls inferred from this helper
	local clone = table.clone(p)
	clone[key] = p2
	return clone
end

local function withoutEntry(dict, key: string) -- 5 equivalent calls inferred from this helper
	if dict[key] == nil then
		return dict
	end
	local clone = table.clone(dict)
	clone[key] = nil
	return clone
end

local function withMovedEntry(dict, key: string, key2: string) -- 3 equivalent calls inferred from this helper
	local entry = dict[key]
	if entry == nil or key == key2 then
		return dict
	end
	local clone = table.clone(dict)
	clone[key2] = entry
	clone[key] = nil
	return clone
end

local function createModalsStore()
	local sessionScopedSignal, setChatLandingModal = createSessionScopedSignal(nil)

	local sessionScopedSignal2, fn = createSessionScopedSignal({})

	local sessionScopedSignal3, fn2 = createSessionScopedSignal({})

	local sessionScopedSignal4, fn3 = createSessionScopedSignal({})

	local sessionScopedSignal5, fn4 = createSessionScopedSignal({})

	local function setConversationTopModal(p: string, conversationTopModal)
		fn(withEntry(sessionScopedSignal2(false), p, conversationTopModal)) -- inferred equivalent call
	end

	local function setConversationOverlay(p: string, conversationOverlay)
		fn2(withEntry(sessionScopedSignal3(false), p, conversationOverlay)) -- inferred equivalent call
	end

	local function setPendingStateModal(p: string, pendingStateModal)
		fn3(withEntry(sessionScopedSignal4(false), p, pendingStateModal)) -- inferred equivalent call
	end

	local function setConversationBottomModal(p: string, conversationBottomModal)
		fn4(withEntry(sessionScopedSignal5(false), p, conversationBottomModal)) -- inferred equivalent call
	end

	local function dismissedChatModal(p, p2: string?)
		if not p2 then
			return
		end
		if p == ModalSequence.ConversationOverlay then
			fn2(withoutEntry(sessionScopedSignal3(false), p2)) -- inferred equivalent call
		elseif p == ModalSequence.ConversationTopModal then
			fn(withoutEntry(sessionScopedSignal2(false), p2)) -- inferred equivalent call
		end
	end

	local function dismissedAllConversationModalsForSequence(p)
		if FFlagEnableAEGIS2AppChatConversationBanner and p == ModalSequence.ConversationBottomModal then
			Logger:debug("Removing all modals of sequence:ConversationBottomModal from the store")
			fn4({})
			return
		end
		Logger:warning(
			`DismissedAllConversationModalsForSequence received unsupported modal sequence: {p} `
		)
	end

	local function removedConversation(p: string?)
		if not p then
			return
		end
		SignalsExperimental.batch(function()
			fn(withoutEntry(sessionScopedSignal2(false), p)) -- inferred equivalent call
			fn3(withoutEntry(sessionScopedSignal4(false), p)) -- inferred equivalent call
			fn4(withoutEntry(sessionScopedSignal5(false), p)) -- inferred equivalent call
		end)
	end

	local function friendConversationCreated(a: string?, b: string?)
		if not a or not b then
			return
		end
		SignalsExperimental.batch(function()
			fn(withMovedEntry(sessionScopedSignal2(false), a, b)) -- inferred equivalent call
			fn2(withMovedEntry(sessionScopedSignal3(false), a, b)) -- inferred equivalent call
			fn4(withMovedEntry(sessionScopedSignal5(false), a, b)) -- inferred equivalent call
		end)
	end

	local function reset()
		SignalsExperimental.batch(function()
			setChatLandingModal(nil)
			fn({})
			fn2({})
			fn3({})
			fn4({})
		end)
	end

	return {
		getChatLandingModal = sessionScopedSignal,
		getConversationTopModals = sessionScopedSignal2,
		getConversationOverlays = sessionScopedSignal3,
		getPendingStateModals = sessionScopedSignal4,
		getConversationBottomModals = sessionScopedSignal5,
		setChatLandingModal = setChatLandingModal,
		setConversationTopModal = setConversationTopModal,
		setConversationOverlay = setConversationOverlay,
		setPendingStateModal = setPendingStateModal,
		setConversationBottomModal = setConversationBottomModal,
		dismissedChatModal = dismissedChatModal,
		dismissedAllConversationModalsForSequence = dismissedAllConversationModalsForSequence,
		removedConversation = removedConversation,
		friendConversationCreated = friendConversationCreated,
		reset = reset,
	}
end

return createModalsStore