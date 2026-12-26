local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local Foundation = require(parent.Foundation)

local DictationAffordances = {}

function DictationAffordances.deriveMicSendButton(data, data2)
	local icon = data2.idleSendIcon
	local variant = data2.idleSendVariant
	local onActivated = data2.idleSendActivated
	local idleSendDisabled = data2.idleSendDisabled or false
	local flag = false

	if data.isRecording then
		onActivated = data.onMicTap
		idleSendDisabled = false
	elseif data.isTranscribing then
		idleSendDisabled = true
	elseif data.isListening then
		icon = Foundation.Enums.IconName.X
		variant = Foundation.Enums.ButtonVariant.Standard
		onActivated = data.dictation.cancel
		idleSendDisabled = false
	elseif data2.hasEmptyInputText and data.isDictationEligible then
		if data2.isTextBoxFocused then
			idleSendDisabled = true
		else
			icon = Foundation.Enums.IconName.Microphone
			variant = Foundation.Enums.ButtonVariant.Utility
			onActivated = data.onMicTap
			idleSendDisabled = false
			flag = true
		end
	end

	return {
		icon = icon,
		variant = variant,
		isDisabled = idleSendDisabled,
		onActivated = onActivated,
		useLongPressOverlay = flag and data.micGestureHandlers ~= nil,
	}
end

function DictationAffordances.deriveBackgroundColors(p, data)
	if p.isListening then
		return {
			color3 = data.listeningColor3,
			baseTransparency = data.listeningTransparency,
		}
	end
	return {
		color3 = data.defaultColor3,
		baseTransparency = data.defaultTransparency,
	}
end

function DictationAffordances.shouldPreventFade(data, flag: boolean)
	return data.isRecording or data.isTranscribing or data.isListening and not flag
end

return DictationAffordances