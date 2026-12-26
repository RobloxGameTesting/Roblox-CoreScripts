local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local ReactionTelemetryConstants = require(AppChat.Components.ChatConversation.MessageReactions.ReactionTelemetryConstants)

local function createMessageReactionPickerStore()
	local signal, fn = Signals.createSignal(nil)

	local signal2, fn2 = Signals.createSignal(nil)

	local function setShown(shown) -- 3 equivalent calls inferred from this helper
		local result = signal2(false)
		fn2(shown)
		if result ~= nil and result ~= shown then
			result.onShownEnded()
		end
	end

	local function openPicker(shown)
		fn(shown)
		setShown(shown) -- inferred equivalent call
	end

	local function closePicker()
		fn(nil)
	end

	local function closePickerForMessage(messageId: string)
		local result = signal(false)
		if result ~= nil and result.messageId == messageId then
			fn(nil)
		end
		local result2 = signal2(false)
		if result2 ~= nil and result2.messageId == messageId then
			setShown(nil) -- inferred equivalent call
		end
	end

	local function onPickerClosed()
		if signal(false) == nil then
			setShown(nil) -- inferred equivalent call
		end
	end

	return {
		getOpenPicker = signal,
		getShownPicker = signal2,
		openPicker = openPicker,
		closePicker = closePicker,
		closePickerForMessage = closePickerForMessage,
		onPickerClosed = onPickerClosed,
	}
end

return createMessageReactionPickerStore