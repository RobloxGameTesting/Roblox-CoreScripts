local Package = script.Parent.Parent
local React = require(Package.React)
local Responsive = require(Package.Responsive)
local Autocomplete = require(Package.ChatUIPrimitives.Autocomplete)
local MessageComposer = require(Package.ChatUIPrimitives.MessageComposer)
local Logger = require(script.Parent.Logger)
local sendMessageDraft = require(script.Parent.TextChannelWindowExpressionTray.sendMessageDraft)

local FFlagExpChatTextChannelWindowDictationHandsFree = require(script.Parent.Flags.FFlagExpChatTextChannelWindowDictationHandsFree)

local function useTextChannelWindowComposerViewModel(data)
	local canChat = data.canChat
	local canChatFreely = data.canChatFreely
	local targetChannel = data.targetChannel
	local disabledOverlay = data.disabledOverlay
	local onSend = data.onSend
	local windowName = data.windowName

	local chatAvailability = React.useMemo(function()
		return {
			canSend = canChat,
			upsell = if canChat then nil else disabledOverlay,
		}
	end, { canChat, disabledOverlay })

	local messageDelivery = React.useMemo(function()
		return {
			sendMessageDraft = function(p)
				sendMessageDraft(p, targetChannel, canChatFreely, onSend)
			end,
		}
	end, { onSend, targetChannel, canChatFreely })

	local autocomplete = React.useMemo(function()
		return { sources = { Autocomplete.BuiltIn.Emoji({ id = "textChannelWindowEmoji" }) } }
	end, {})

	local isDirectional = false
	if FFlagExpChatTextChannelWindowDictationHandsFree then
		isDirectional = Responsive.usePreferredInput() == Responsive.Input.Directional
	end
	local handsFreeEnabled = FFlagExpChatTextChannelWindowDictationHandsFree and not isDirectional

	local dictation = React.useMemo(function()
		return { surfaceName = windowName, logger = Logger, handsFreeEnabled = handsFreeEnabled }
	end, { windowName, handsFreeEnabled })

	return {
		chatAvailability = chatAvailability,
		messageDelivery = messageDelivery,
		autocomplete = autocomplete,
		expressionTray = data.expressionTray,
		dictation = dictation,
		placeholderText = data.placeholderText,
		maximumCharacterLimit = 200,
		textBoxRef = data.textBoxRef,
		fontFace = data.fontFace,
	}
end

return useTextChannelWindowComposerViewModel