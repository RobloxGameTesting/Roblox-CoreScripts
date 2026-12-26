local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local ModelPickerTypes = require(BuildExperience.Components.ModelPicker.ModelPickerTypes)
local FFlagBuildExperienceModelPicker = require(BuildExperience.Flags.FFlagBuildExperienceModelPicker)
local FFlagBuildExperiencePromptQueue = require(BuildExperience.Flags.FFlagBuildExperiencePromptQueue)

local FFlagBuildExperienceModelPickerChipShrink = require(BuildExperience.Flags.FFlagBuildExperienceModelPickerChipShrink)
local FFlagBuildExperienceSingleLineComposer = require(BuildExperience.Flags.FFlagBuildExperienceSingleLineComposer)
local FFlagBuildExperienceLibrary = require(parent.SharedFlags).FFlagBuildExperienceLibrary
local FFlagBuildExperienceInGameShellComposer = require(parent.SharedFlags).FFlagBuildExperienceInGameShellComposer
local FFlagBuildExperienceFTUXChipSendGuidance = require(BuildExperience.Flags.FFlagBuildExperienceFTUXChipSendGuidance)
local FFlagBuildChatPasteAsAttachment = require(BuildExperience.Flags.FFlagBuildChatPasteAsAttachment)
local FFlagBuildChatAttachmentMenu = require(BuildExperience.Flags.FFlagBuildChatAttachmentMenu)
local FFlagBuildExperienceComposerDictation = require(BuildExperience.Flags.FFlagBuildExperienceComposerDictation)
local FFlagBuildChatAttachmentsInComposer = require(BuildExperience.Flags.FFlagBuildChatAttachmentsInComposer)

local FFlagBuildExperienceComposerDictationRecordingRow = require(BuildExperience.Flags.FFlagBuildExperienceComposerDictationRecordingRow)
local FFlagBuildChatAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatAttachmentTelemetry)

local FFlagBuildExperienceComposerFtuxDictationLayout = require(BuildExperience.Flags.FFlagBuildExperienceComposerFtuxDictationLayout)

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Signals = require(parent.Signals)

local chatTypes = require(BuildExperience.Chat.chatTypes)

local ModelPickerContainer = if FFlagBuildExperienceModelPicker
	then require(BuildExperience.Components.ModelPicker.ModelPickerContainer)
	else nil

local ChatActionsRow = require(script.Parent.ChatActionsRow)
local ChatAttachmentMenuContainer = require(script.Parent.ChatAttachmentMenuContainer)

local ChatComposerDictationButton =
	if FFlagBuildExperienceComposerDictation then require(script.Parent.ChatComposerDictationButton) else nil

local isDictationSupported = require(BuildExperience.utils.isDictationSupported)
local createComposerDictationTelemetry = require(script.Parent.createComposerDictationTelemetry)
local createComposerAttachmentTelemetry = require(script.Parent.createComposerAttachmentTelemetry)
local useComposerDictationState = require(script.Parent.useComposerDictationState)
local FFlagBuildExperienceUseCommonTextArea = require(BuildExperience.Flags.FFlagBuildExperienceUseCommonTextArea)

local v = if FFlagBuildExperienceUseCommonTextArea
	then require(parent.AppBlox).Composer
	else require(BuildExperience.FoundationFork.TextArea)
local useReleaseFocusOnDownSwipe = require(script.Parent.useReleaseFocusOnDownSwipe)
local splitPastedText = require(script.Parent.splitPastedText)

local IconButton = Foundation.IconButton
local EducationalTooltip = Foundation.EducationalTooltip
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local IconName = Foundation.Enums.IconName
local InputSize = Foundation.Enums.InputSize
local useTokens = Foundation.Hooks.useTokens

local function trimMessage(text: string) -- 8 equivalent calls inferred from this helper
	return string.gsub(text, "^%s*(.-)%s*$", "%1")
end

local function releaseFocusThen(textBoxRef, activated) -- 2 equivalent calls inferred from this helper
	return function()
		if textBoxRef ~= nil and textBoxRef.current ~= nil then
			textBoxRef.current.releaseFocus()
		end
		activated()
	end
end

local function followsBindingText(props) -- 1 equivalent call inferred from this helper
	return props.tracksExternalText == true or FFlagBuildExperiencePromptQueue and props.queuesWhileResponding ~= nil
end

local function queuesWhileRespondingOf(props) -- 1 equivalent call inferred from this helper
	return FFlagBuildExperiencePromptQueue and props.queuesWhileResponding == true
end

local function typingStateOf(props, flag: boolean) -- 1 equivalent call inferred from this helper
	local v = props.isAssistantResponding and props.canSendWhileResponding ~= true
	local v2 = false
	if FFlagBuildExperienceLibrary and props.allowsTypingWhileResponding == true then
		v2 = v
		v = false
	end
	if flag then
		v2 = false
		v = false
	end
	return v, v2
end

local function isAttachDisabledOf(props, flag: boolean) -- 1 equivalent call inferred from this helper
	return props.isReadOnly == true or props.isAssistantResponding and not flag
end

local function showsResponseStopButton(props) -- 1 equivalent call inferred from this helper
	local flag = props.canStopAssistantResponse ~= false and props.canSendWhileResponding ~= true
	return (props.isAssistantResponding or FFlagBuildExperienceModelPicker and props.canStopAssistantResponse == true)
		and flag
end

local function blocksSend(flag: boolean, hasError: boolean, isSendBlocked: boolean?, isReadOnly: boolean): boolean -- 2 equivalent calls inferred from this helper
	return flag or not FFlagBuildExperienceModelPicker and hasError or isSendBlocked == true or isReadOnly
end

local function attachFtuxTooltip(anchor, data)
	local trailingRef
	if FFlagBuildExperienceComposerFtuxDictationLayout and data.isInFooter then
		trailingRef = data.trailingRef
	end

	local element = React.createElement(EducationalTooltip, {
		LayoutOrder = if trailingRef == nil then data.layoutOrder else nil,
		anchorRef = trailingRef,
		align = Foundation.Enums.PopoverAlign.End,
		hasActions = false,
		hasSecondaryButtons = false,
		isOpen = data.isOpen,
		onPressedOutside = data.onClose,
		showSteps = false,
		side = Foundation.Enums.PopoverSide.Top,
		text = "Pick a chip, or edit the prompt yourself, to send",
		title = "",
	}, if trailingRef == nil then { Anchor = anchor } else nil)
	if trailingRef ~= nil then
		return React.cloneElement(anchor, { ref = trailingRef }), element
	end
	return element, nil
end

local function useTrailingRef()
	return React.useRef(nil)
end

local function useNoTrailingRef()
	return nil
end

local trailingRef = if FFlagBuildExperienceComposerFtuxDictationLayout then useTrailingRef else useNoTrailingRef

local function ChatComposer(props)
	local tokens = useTokens()
	local ref = React.useRef(nil)
	local trailingRef2 = trailingRef()
	local result = React.useMemo(function()
		local flag = trimMessage(props.text:getValue()) == "" -- inferred equivalent call
		local signal, setIsComposerEmpty = Signals.createSignal(flag)
		return {
			getIsComposerEmpty = signal,
			setIsComposerEmpty = setIsComposerEmpty,
		}
	end, { props.text })

	local dictation = props.dictation

	local composerDictationState
	if FFlagBuildExperienceComposerDictation then
		composerDictationState = useComposerDictationState(
			if dictation ~= nil then dictation.surface else "other",
			if dictation ~= nil then dictation.getTelemetryGranularity else nil,
			props.text
		)
	end

	local isBusy = composerDictationState ~= nil and composerDictationState.isBusy
	local state = false
	local function _(_: boolean) end

	local placeholder
	local onRecordingRowChanged
	local state2 = false
	local function fn(_: boolean) end
	if FFlagBuildExperienceComposerDictationRecordingRow then
		local setState
		state, setState = React.useState(false)

		local state3, setState2 = React.useState(nil)
		placeholder = state3

		onRecordingRowChanged = React.useCallback(function(flag: boolean, p: string?)
			setState(flag)
			setState2(if flag then p else nil)
		end, {})

		state2, fn = React.useState(false)
	end
	local telemetry = if composerDictationState ~= nil then composerDictationState.telemetry else nil
	local queuesWhileResponding = queuesWhileRespondingOf(props) -- inferred equivalent call
	local isDisabled, v2 = typingStateOf(props, queuesWhileResponding) -- inferred equivalent call
	local modelPicker = if FFlagBuildExperienceModelPicker then props.modelPicker else nil
	local isReadOnly = props.isReadOnly == true
	if isReadOnly then
		isDisabled = true
	end
	local attachDisabledOf = isAttachDisabledOf(props, queuesWhileResponding) -- inferred equivalent call
	local hasError = props.composerErrorText ~= nil
	local hasAttachments = props.images ~= nil and #props.images > 0
		or FFlagBuildChatPasteAsAttachment and props.hasSendableAttachments

	local v3
	if FFlagBuildChatAttachmentMenu then
		v3 = #props.attachmentMenuItems > 0
	else
		v3 = props.isAttachmentSupported and props.onOpenCaptureGallery ~= nil
	end
	local state3 = false
	local function fn2(_: boolean) end
	if FFlagBuildExperienceFTUXChipSendGuidance then
		state3, fn2 = React.useState(false)

		React.useEffect(function()
			if props.isFtuxSendGated ~= true then
				fn2(false)
			end
		end, { props.isFtuxSendGated })
	end

	local onChanged = if FFlagBuildChatPasteAsAttachment
		then React.useCallback(function(text: string)
			if props.onTextPasted ~= nil and props.textBoxRef ~= nil and props.textBoxRef.current ~= nil then
				local current = props.textBoxRef.current

				local value = props.text:getValue()

				local result2 = splitPastedText(value, text, current.getCursorPosition() or -1)
				if result2 ~= nil and props.onTextPasted(result2.pastedText) then
					task.defer(function()
						props.onChanged(value)

						current.setCursorPosition(result2.cursorPosition)
					end)
					return
				end
			end

			result.setIsComposerEmpty(trimMessage(text) == "") -- inferred equivalent call
			props.onChanged(text)
		end, { props.onChanged, result, props.onTextPasted, props.text, props.textBoxRef })
		else React.useCallback(function(text: string)
			result.setIsComposerEmpty(trimMessage(text) == "") -- inferred equivalent call
			props.onChanged(text)
		end, { props.onChanged, result })

	local list

	if FFlagBuildExperienceFTUXChipSendGuidance then
		list = {
			props.onSend,
			result,
			v2,
			isReadOnly,
			hasError,
			props.isSendBlocked,
			props.isFtuxSendGated,
			hasAttachments,
			props.text,
		}
	else
		list = {
			props.onSend,
			result,
			v2,
			if FFlagBuildExperienceModelPicker then props.text else nil,
		}
	end
	if FFlagBuildExperienceComposerDictation then
		table.insert(list, isBusy)
		table.insert(list, telemetry)
		table.insert(list, props.text)
	end

	local callback = React.useCallback(function()
		if v2 or FFlagBuildExperienceComposerDictation and isBusy then
			return
		end
		if FFlagBuildExperienceFTUXChipSendGuidance and props.isFtuxSendGated == true then
			if
				not isReadOnly
				and (FFlagBuildExperienceModelPicker or not hasError)
				and props.isSendBlocked ~= true
				and (trimMessage(props.text:getValue()) ~= "" or hasAttachments) -- inferred equivalent call
			then
				fn2(true)
			end
			return
		end
		if FFlagBuildExperienceFTUXChipSendGuidance then
			fn2(false)
		end
		local value = if FFlagBuildExperienceComposerDictation then props.text:getValue() else ""
		if props.onSend() then
			if FFlagBuildExperienceComposerDictation and telemetry ~= nil then
				telemetry.logSend(value)
			end
			result.setIsComposerEmpty(
				not FFlagBuildExperienceModelPicker or trimMessage(props.text:getValue()) == "" -- inferred equivalent call
			)
		end
	end, list)

	if FFlagBuildExperienceComposerDictationRecordingRow then
		React.useEffect(
			function()
				if state2 and not isBusy then
					fn(false)

					if not blocksSend(v2, hasError, props.isSendBlocked, isReadOnly) then -- inferred equivalent call
						callback()
					end
				end
			end,
			{
				state2,
				isBusy,
				callback,
				v2,
				hasError,
				props.isSendBlocked,
				isReadOnly,
			}
		)
	end

	local onActivated = React.useCallback(function()
		if props.textBoxRef ~= nil and props.textBoxRef.current ~= nil then
			props.textBoxRef.current.releaseFocus()
		end
		if props.onOpenCaptureGallery ~= nil then
			props.onOpenCaptureGallery()
		end
	end, { props.textBoxRef, props.onOpenCaptureGallery })

	if FFlagBuildExperienceModelPicker then
		React.useEffect(function()
			local function updateEmptyState(value: string) -- 1 equivalent call inferred from this helper
				result.setIsComposerEmpty(trimMessage(value) == "") -- inferred equivalent call
			end
			local result2 = React.__subscribeToBinding(props.text, updateEmptyState)
			updateEmptyState(props.text:getValue()) -- inferred equivalent call
			return result2
		end, { props.text, result })
	elseif FFlagBuildExperienceLibrary or FFlagBuildExperiencePromptQueue then
		local followsBindingText2 = followsBindingText(props) -- inferred equivalent call
		React.useEffect(function()
			if not followsBindingText2 then
				return nil
			end
			local function updateEmptyState(value: string) -- 1 equivalent call inferred from this helper
				result.setIsComposerEmpty(trimMessage(value) == "") -- inferred equivalent call
			end
			local result2 = React.__subscribeToBinding(props.text, updateEmptyState)
			updateEmptyState(props.text:getValue()) -- inferred equivalent call
			return result2
		end, { followsBindingText2, props.text, result })
	end

	useReleaseFocusOnDownSwipe(ref, props.textBoxRef)

	local isInFooter
	if FFlagBuildExperienceSingleLineComposer then
		isInFooter = FFlagBuildExperienceModelPicker and props.isSingleLine ~= true
	else
		isInFooter = FFlagBuildExperienceModelPicker
	end

	local offset = tokens.Size.Size_100
	local tag = "auto-xy"
	local layoutOrder
	local layoutOrder2
	if isInFooter then
		offset = tokens.Padding.Small - tokens.Stroke.Standard
		tag = FFlagBuildExperienceModelPickerChipShrink and "row align-y-center gap-small shrink auto-xy"
			or "row align-y-center gap-small auto-xy"
		layoutOrder = 1
		layoutOrder2 = 3
	end
	local leading
	if (v3 or modelPicker ~= nil) and not state then
		leading = React.createElement(View, {
			padding = {
				top = UDim.new(0, tokens.Size.Size_200),
				bottom = UDim.new(0, tokens.Size.Size_200 - 1),
				left = UDim.new(0, offset),
				right = if isInFooter and FFlagBuildExperienceModelPickerChipShrink
					then UDim.new(0, tokens.Gap.Small)
					else nil,
			},

			tag = tag,
		}, {
			Attach = if FFlagBuildChatAttachmentMenu
				then (if v3 then React.createElement(ChatAttachmentMenuContainer, {
					items = props.attachmentMenuItems,
					isDisabled = attachDisabledOf,
					telemetry = if FFlagBuildChatAttachmentTelemetry then props.attachmentTelemetry else nil,
					LayoutOrder = layoutOrder,
					testId = "ChatComposer.AttachImage",
				}) else nil)
				elseif v3 then React.createElement(IconButton, {
					LayoutOrder = layoutOrder,
					icon = IconName.PlusSmall,
					isCircular = true,
					isDisabled = attachDisabledOf,
					onActivated = onActivated,
					size = InputSize.Small,
					variant = ButtonVariant.Standard,
					testId = "ChatComposer.AttachImage",
				})
				else nil,

			Picker = if modelPicker ~= nil
				then React.createElement(ModelPickerContainer, {
					LayoutOrder = 2,
					internalTesting = modelPicker.internalTesting,
					data = modelPicker.data,
					selectedId = modelPicker.selectedId,
					onSelect = modelPicker.onSelect,
					isDisabled = props.isAssistantResponding or isReadOnly or modelPicker.isDisabled == true,
				})
				else nil,
		})
	end

	local rowalignycentergapxsmall = FFlagBuildExperienceInGameShellComposer
		and (props.onSelectionActivated ~= nil or props.onCaptureActivated ~= nil)
	local dictationSupported = FFlagBuildExperienceComposerDictation and isDictationSupported()
	local v4 = FFlagBuildExperienceComposerDictationRecordingRow and showsResponseStopButton(props) -- inferred equivalent call
	local fillautoy = state and isInFooter and not v4
	local trailing = React.createElement(
		View,
		{
			LayoutOrder = layoutOrder2,
			padding = {
				top = UDim.new(0, tokens.Size.Size_200),
				bottom = UDim.new(0, tokens.Size.Size_200 - 1),
				left = UDim.new(0, if fillautoy then offset else 0),
				right = UDim.new(0, offset),
			},
			tag = {
				["auto-xy"] = not fillautoy,
				["fill auto-y"] = fillautoy,
				["row align-y-center gap-xsmall"] = rowalignycentergapxsmall or dictationSupported,
			},
		},
		{
			Select = if FFlagBuildExperienceInGameShellComposer and props.onSelectionActivated ~= nil and not state
				then React.createElement(IconButton, {
					LayoutOrder = 1,
					icon = IconName.CursorStars,
					isCircular = true,
					isDisabled = attachDisabledOf,
					onActivated = releaseFocusThen(props.textBoxRef, props.onSelectionActivated), -- inferred equivalent call
					size = InputSize.Small,
					variant = ButtonVariant.Utility,
					testId = "ChatComposer.Select",
				})
				else nil,

			Capture = if FFlagBuildExperienceInGameShellComposer and props.onCaptureActivated ~= nil and not state
				then React.createElement(IconButton, {
					LayoutOrder = 2,
					icon = IconName.FrameCameraCenter,
					isCircular = true,
					isDisabled = attachDisabledOf,
					onActivated = releaseFocusThen(props.textBoxRef, props.onCaptureActivated), -- inferred equivalent call
					size = InputSize.Small,
					variant = ButtonVariant.Utility,
					testId = "ChatComposer.Capture",
				})
				else nil,

			Dictation = if dictationSupported
				then React.createElement(ChatComposerDictationButton, {
					LayoutOrder = 3,
					getText = function()
						return props.text:getValue()
					end,
					onTextChanged = function(text: string)
						result.setIsComposerEmpty(trimMessage(text) == "") -- inferred equivalent call
						props.onChanged(text)
					end,
					isDisabled = isDisabled or isReadOnly or dictation ~= nil and dictation.isSurfaceVisible == false,
					textBoxRef = props.textBoxRef,
					onBusyChanged = composerDictationState.onBusyChanged,
					onNoticeChanged = composerDictationState.onNoticeChanged,
					telemetry = telemetry,
					onTranscript = if dictation ~= nil then dictation.onTranscript else nil,
					onRecordingRowChanged = onRecordingRowChanged,
					onSendRequested = if FFlagBuildExperienceComposerDictationRecordingRow
						then function()
							fn(true)
						end
						else nil,

					isSendDisabled = if FFlagBuildExperienceComposerDictationRecordingRow
						then blocksSend(v2, hasError, props.isSendBlocked, isReadOnly) -- inferred equivalent call
						else nil,

					fillsRow = if FFlagBuildExperienceComposerDictationRecordingRow then isInFooter and not v4 else nil,
				})
				else nil,

			Actions = if state and not v4
				then nil
				else React.createElement(ChatActionsRow, {
					LayoutOrder = if dictationSupported then 4 elseif rowalignycentergapxsmall then 3 else nil,
					isAssistantResponding = props.isAssistantResponding,
					canStopAssistantResponse = props.canStopAssistantResponse,
					canSendWhileResponding = props.canSendWhileResponding,
					queuesWhileResponding = props.queuesWhileResponding,
					getIsComposerEmpty = result.getIsComposerEmpty,
					hasAttachments = hasAttachments,
					isSendDisabled = not FFlagBuildExperienceModelPicker and hasError
						or props.isSendBlocked == true
						or isReadOnly
						or isBusy,

					isFtuxSendGated = if FFlagBuildExperienceFTUXChipSendGuidance then props.isFtuxSendGated else nil,
					isStopDisabled = isReadOnly,
					onSend = callback,
					onStop = props.onStop,
				}),
		}
	)
	local ftuxTooltip
	if FFlagBuildExperienceFTUXChipSendGuidance and props.isFtuxSendGated == true then
		trailing, ftuxTooltip = attachFtuxTooltip(trailing, {
			isInFooter = isInFooter,
			trailingRef = trailingRef2,
			layoutOrder = layoutOrder2,
			isOpen = state3,
			onClose = function()
				fn2(false)
			end,
		})
	end

	local footerElement
	if isInFooter then
		footerElement = React.createElement(
			View,
			{ tag = "row align-y-center size-full-0 auto-y" },
			{
				Leading = leading,
				Spacer = if fillautoy then nil else React.createElement(View, { LayoutOrder = 2, tag = "fill" }),
				Trailing = trailing,
				FtuxTooltip = ftuxTooltip,
			}
		)
	end

	return React.createElement(v, {
		text = props.text,
		onChanged = onChanged,
		label = "",
		hint = if FFlagBuildExperienceComposerDictation and composerDictationState ~= nil
			then props.composerErrorText or composerDictationState.notice
			else props.composerErrorText,
		hasError = hasError,
		placeholder = placeholder or props.placeholder or "",
		width = UDim.new(1, 0),
		size = InputSize.Large,
		maxLines = props.maxLines or 5,
		isDisabled = isDisabled,
		onReturnPressed = callback,
		textBoxRef = props.textBoxRef,
		ref = ref,
		composerDebug = props.composerDebug,
		LayoutOrder = props.LayoutOrder,
		leadingElement = if isInFooter then nil else leading,
		trailingElement = if isInFooter then nil else trailing,
		footerElement = footerElement,
		headerElement = if FFlagBuildChatAttachmentsInComposer then props.attachmentRow else nil,
	})
end

return ChatComposer