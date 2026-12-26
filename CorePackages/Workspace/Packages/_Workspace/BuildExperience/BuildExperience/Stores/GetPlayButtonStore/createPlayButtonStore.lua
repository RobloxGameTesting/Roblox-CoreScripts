local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local chatTypes = require(BuildExperience.Chat.chatTypes)
local PromptQueueUiTypes = require(BuildExperience.PromptQueue.PromptQueueUiTypes)
local FFlagBuildExperienceInGameShellComposer = require(parent.SharedFlags).FFlagBuildExperienceInGameShellComposer
local FFlagBuildExperienceComposerDictation = require(BuildExperience.Flags.FFlagBuildExperienceComposerDictation)

local function createPlayButtonStore()
	local signal, setIsActive = Signals.createSignal(false)
	local signal2, setResumeTarget = Signals.createSignal(nil)

	local signal3, setPendingResourceAttachment = Signals.createSignal(nil)
	local signal4
	local setComposerDraftText
	local signal5
	local setComposerAttachmentCount
	local signal6
	local setPromptQueue
	if FFlagBuildExperienceInGameShellComposer then
		signal4, setComposerDraftText = Signals.createSignal("")
		signal5, setComposerAttachmentCount = Signals.createSignal(0)
		signal6, setPromptQueue = Signals.createSignal(nil)
	end
	local signal7
	local setIsDictationRequested
	if FFlagBuildExperienceComposerDictation then
		local fn
		signal7, fn = Signals.createSignal(false)

		local count = 0
		setIsDictationRequested = function(flag: boolean)
			count += 1
			fn(flag)
			if flag then
				local thisCount = count
				task.delay(3, function()
					if count == thisCount then
						fn(false)
					end
				end)
			end
		end
	end

	local function useIsActive()
		return SignalsReact.useSignalState(signal)
	end

	local function useResumeTarget()
		return SignalsReact.useSignalState(signal2)
	end

	return {
		getIsActive = signal,
		useIsActive = useIsActive,
		setIsActive = setIsActive,
		getResumeTarget = signal2,
		useResumeTarget = useResumeTarget,
		setResumeTarget = setResumeTarget,
		getPendingResourceAttachment = signal3,
		setPendingResourceAttachment = setPendingResourceAttachment,
		getComposerDraftText = signal4,
		setComposerDraftText = setComposerDraftText,
		getComposerAttachmentCount = signal5,
		setComposerAttachmentCount = setComposerAttachmentCount,
		getPromptQueue = signal6,
		setPromptQueue = setPromptQueue,
		getIsDictationRequested = signal7,
		setIsDictationRequested = setIsDictationRequested,
	}
end

return createPlayButtonStore