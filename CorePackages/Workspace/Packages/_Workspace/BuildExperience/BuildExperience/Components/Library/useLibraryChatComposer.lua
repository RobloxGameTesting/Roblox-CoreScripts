local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useChatSessionCore = require(BuildExperience.Chat.useChatSessionCore)
local GetLibraryStore = require(BuildExperience.Stores.GetLibraryStore)
local createLibraryStore = require(BuildExperience.Stores.GetLibraryStore.createLibraryStore)
local LibraryTypes = require(script.Parent.LibraryTypes)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local FFlagBuildExperienceComposerDictation = require(BuildExperience.Flags.FFlagBuildExperienceComposerDictation)
local FFlagBuildChatAttachPhotos = require(BuildExperience.Flags.FFlagBuildChatAttachPhotos)
local FFlagBuildChatAttachTextFiles = require(BuildExperience.Flags.FFlagBuildChatAttachTextFiles)
local FFlagBuildLibraryAttachPhotosAndFiles = require(BuildExperience.Flags.FFlagBuildLibraryAttachPhotosAndFiles)
local FFlagBuildChatAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatAttachmentTelemetry)
local attachmentTelemetry = require(BuildExperience.Telemetry.attachmentTelemetry)

local ModelPickerTypes = require(BuildExperience.Components.ModelPicker.ModelPickerTypes)
local PromptQueueUiTypes = require(BuildExperience.PromptQueue.PromptQueueUiTypes)
local getPromptQueueViewKey = require(BuildExperience.PromptQueue.getPromptQueueViewKey)
local FFlagBuildExperiencePromptQueue = require(BuildExperience.Flags.FFlagBuildExperiencePromptQueue)

local function useLibraryChatComposer(current, flag: boolean, isReadOnly: boolean?, modelPicker, p)
	local libraryStore = GetLibraryStore()
	local signalState = SignalsReact.useSignalState(libraryStore.getChatResourceRequest)
	local ref = React.useRef(0)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(current)
	ref3.current = current
	local onAddResource = React.useCallback(
		function(p, p2, flag: boolean?): boolean
			local current = ref3.current
			local resourceAttachment = LibraryTypes.toResourceAttachment(p)
			if current.findComposerResourceAttachmentIndexByUri(resourceAttachment.uri) ~= nil then
				return false
			end
			if FFlagBuildChatAttachmentTelemetry then
				current.addComposerResourceAttachment(resourceAttachment, p2, flag)
			else
				current.addComposerResourceAttachment(resourceAttachment)
			end
			return true
		end,
		{}
	)
	local onRemoveResourceByPath = React.useCallback(function(p: string): boolean
		local current = ref3.current
		local composerResourceAttachmentIndex = current.findComposerResourceAttachmentIndexByUri(LibraryTypes.toResourceUri(p))
		if composerResourceAttachmentIndex == nil then
			return false
		end
		current.removeComposerResourceAttachmentAtIndex(composerResourceAttachmentIndex)
		return true
	end, {})

	local promptQueue = if FFlagBuildExperiencePromptQueue then p else nil
	local queuesWhileResponding = promptQueue ~= nil and promptQueue.queuesWhileResponding
	local isComposerSendBlocked = current.isComposerSendBlocked
		or current.isAssistantResponding and #current.composerResourceAttachments > 0 and not queuesWhileResponding

	local answerForm = current.answerForm
	local localToolActions = current.localToolActions
	local submitAnswerText = current.submitAnswerText
	React.useEffect(
		function()
			if signalState == nil or signalState.token <= ref.current then
				return
			end
			ref.current = signalState.token
			local resources = signalState.resources
			if signalState.action == "Remove" then
				for _, resource in resources do
					onRemoveResourceByPath(resource.path)
				end
			else
				local pathSet = {}
				for _, resource in resources do
					pathSet[resource.path] = true
				end
				for _, replacePath in signalState.replacePaths do
					if not pathSet[replacePath] then
						onRemoveResourceByPath(replacePath)
					end
				end
				for _, resource in resources do
					if FFlagBuildChatAttachmentTelemetry then
						onAddResource(resource, "library_sheet")
					else
						onAddResource(resource)
					end
				end
			end
			libraryStore.consumeChatResourceRequest(signalState.token)

			if
				flag
				and answerForm == nil
				and signalState.action == "Add"
				and signalState.focusComposer ~= false
				and current.textBoxRef.current ~= nil
			then
				current.textBoxRef.current.focus()
			end
		end,
		{
			libraryStore,
			signalState,
			flag,
			answerForm,
			onAddResource,
			onRemoveResourceByPath,
			current.textBoxRef,
		}
	)
	React.useLayoutEffect(
		function()
			local v = {
				modelPicker = modelPicker,
				answerForm = answerForm,
				localToolActions = localToolActions,
				onSubmitAnswerText = submitAnswerText,
				composerText = current.composerText,
				composerErrorText = current.composerErrorText,
				onComposerChanged = current.setComposerText,
				images = current.composerImages,
				onImagesChanged = current.setComposerImages,
				onRetryImage = current.retryComposerImage,
				resourceAttachments = current.composerResourceAttachments,
				onAddResource = onAddResource,
				onAddPickedTextFiles = if FFlagBuildLibraryAttachPhotosAndFiles and FFlagBuildChatAttachTextFiles
					then current.addComposerPickedTextFiles
					else nil,

				onAddPickedImages = if FFlagBuildLibraryAttachPhotosAndFiles and FFlagBuildChatAttachPhotos
					then current.addComposerPickedImages
					else nil,

				onRemoveResourceAttachment = current.removeComposerResourceAttachmentAtIndex,
				onRemoveResourceByPath = onRemoveResourceByPath,
				isSendBlocked = isComposerSendBlocked,
				isReadOnly = isReadOnly,
				tracksExternalText = true,
				textBoxRef = current.textBoxRef,
				isAssistantResponding = current.isAssistantResponding,
				canStopAssistantResponse = current.canStopAssistantResponse,
				canSendWhileResponding = current.canSendWhileResponding,
				onSend = if promptQueue ~= nil then promptQueue.onSend else current.sendMessage,
				onStop = current.stopAssistantResponse,
				promptQueue = promptQueue,
				currentSessionId = if FFlagBuildExperienceComposerDictation or FFlagBuildChatAttachmentTelemetry
					then current.currentSessionId
					else nil,
			}

			ref2.current = v
			libraryStore.setChatComposerState(v)
		end,
		{
			libraryStore,
			modelPicker,
			current.composerText,
			answerForm,
			localToolActions,
			submitAnswerText,
			current.composerErrorText,
			current.setComposerText,
			current.composerImages,
			current.setComposerImages,
			current.retryComposerImage,
			current.composerResourceAttachments,
			onAddResource,
			if FFlagBuildLibraryAttachPhotosAndFiles and FFlagBuildChatAttachTextFiles
				then current.addComposerPickedTextFiles
				else nil,

			if FFlagBuildLibraryAttachPhotosAndFiles and FFlagBuildChatAttachPhotos
				then current.addComposerPickedImages
				else nil,

			current.removeComposerResourceAttachmentAtIndex,
			onRemoveResourceByPath,
			isComposerSendBlocked,
			isReadOnly,
			current.textBoxRef,
			current.isAssistantResponding,
			current.canStopAssistantResponse,
			current.canSendWhileResponding,
			current.sendMessage,
			current.stopAssistantResponse,

			if FFlagBuildExperiencePromptQueue then getPromptQueueViewKey(promptQueue) else false,
			promptQueue ~= nil and promptQueue.onSend,
			promptQueue ~= nil and promptQueue.onQueue,
			promptQueue ~= nil and promptQueue.onRemove,
			promptQueue ~= nil and promptQueue.onEdit,
			promptQueue ~= nil and promptQueue.onSteer,
			promptQueue ~= nil and promptQueue.onMove,
			promptQueue ~= nil and promptQueue.isEditDisabled,
			queuesWhileResponding,
			if FFlagBuildExperienceComposerDictation or FFlagBuildChatAttachmentTelemetry then current.currentSessionId else nil,
		}
	)

	React.useEffect(function()
		return function()
			if libraryStore.getChatComposerState(false) == ref2.current then
				libraryStore.setChatComposerState(nil)
			end
		end
	end, { libraryStore })
	return isComposerSendBlocked
end

return useLibraryChatComposer