local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Signals = require(parent.Signals)
local MomentsTypes = require(parent.MomentsTypes)
local MomentsCommon = require(parent.MomentsCommon)

local CreationFlowState = require(MomentsCreation.Enums.CreationFlowState)
local createNavigationMachine = require(MomentsCreation.Stores.createNavigationMachine)
local createSelectionStore = require(MomentsCreation.Stores.createSelectionStore)
local createDescriptionStore = require(MomentsCreation.Stores.createDescriptionStore)
local createEditsStore = require(MomentsCreation.Stores.createEditsStore)
local FFlagMomentsTTSDraftRestore = require(MomentsCreation.Flags.FFlagMomentsTTSDraftRestore)
local FFlagMomentsAvatarMomentAutoAddMusic = require(MomentsCreation.Flags.FFlagMomentsAvatarMomentAutoAddMusic)
local FFlagMomentsCreationGalleryExitAnalytics = MomentsCommon.Flags.FFlagMomentsCreationGalleryExitAnalytics

local createComputed = Signals.createComputed
local createSignal = Signals.createSignal
local FFlagMomentTextGenerationFilteredSignal = MomentsCommon.Flags.FFlagMomentTextGenerationFilteredSignal
local GetFFlagEnableMomentTextGeneration = MomentsCommon.Flags.GetFFlagEnableMomentTextGeneration

local function createCreationFlowStore()
	local navigationMachine = createNavigationMachine(CreationFlowState.Gallery)
	local selectionStore = createSelectionStore()
	local descriptionStore = createDescriptionStore()
	local editsStore = createEditsStore()

	local signal, fn = createSignal(false)

	local signal2, fn2 = createSignal({})

	local signal3, setActiveSession = createSignal(nil)

	local signal4, setIsGenerating = createSignal(false)

	local signal5, setActiveGeneration = createSignal(nil)

	local signal6, setTTSAudio = createSignal(nil)
	local signal7, fn3 = createSignal(nil)

	local signal8
	local setMusicAutoAdd
	if FFlagMomentsAvatarMomentAutoAddMusic then
		signal8, setMusicAutoAdd = createSignal(nil)
	end
	local signal9
	local setGalleryPickedCapture
	if FFlagMomentsCreationGalleryExitAnalytics then
		signal9, setGalleryPickedCapture = createSignal(nil)
	end

	local computed = createComputed(function(p)
		return editsStore.getMap(p).trim
	end)
	local computed2 = createComputed(function(p)
		return editsStore.getMap(p).music
	end)
	local computed3 = createComputed(function(p)
		return editsStore.getMap(p).text
	end)

	local function updateCurrentState(p)
		navigationMachine.reset(p)
	end

	local function onSelectedCaptureUpdated(selectedCapture)
		selectionStore.setSelectedCapture(selectedCapture)
	end

	local function updateDescription(description: string)
		descriptionStore.setDescription(description)
	end

	local function setGeneratedDescription(generatedDescription: string?)
		descriptionStore.setGeneratedDescription(generatedDescription)
	end

	local function setGeneratedSummary(generatedSummary: string?)
		descriptionStore.setGeneratedSummary(generatedSummary)
	end

	local function setGenerationToken(generationToken: string?)
		descriptionStore.setGenerationToken(generationToken)
	end

	local function setPendingRestoredVoice(pendingRestoredVoice) -- 1 equivalent call inferred from this helper
		fn3(pendingRestoredVoice)
	end

	local function setGeneratedTextFeedback(generatedTextFeedback: string?)
		descriptionStore.setGeneratedTextFeedback(generatedTextFeedback)
	end

	local function updateCommentsEnabled(commentsEnabled: boolean)
		descriptionStore.setCommentsEnabled(commentsEnabled)
	end

	local function updateTrimEdit(p)
		editsStore.setCommitted("trim", p)
	end

	local function updateMusicEdit(p)
		editsStore.setCommitted("music", p)
	end

	local function updateTextOverlayEdits(p)
		editsStore.setCommitted("text", p)
	end

	local function onMusicSearchRetrieved(p)
		fn2(p)
	end

	local function clearEdits(p)
		fn(true)
		selectionStore.setSelectedCapture(nil)
		navigationMachine.reset(p)
		descriptionStore.setDescription("")
		descriptionStore.setCommentsEnabled(true)
		if FFlagMomentTextGenerationFilteredSignal or GetFFlagEnableMomentTextGeneration() then
			descriptionStore.setGeneratedDescription(nil)
			descriptionStore.setGenerationToken(nil)
			descriptionStore.setGeneratedTextFeedback(nil)
			descriptionStore.setGeneratedSummary(nil)
		end
		fn2({})
		editsStore.clear()

		setActiveSession(nil)
		if FFlagMomentsTTSDraftRestore then
			setPendingRestoredVoice(nil) -- inferred equivalent call
		end
		if FFlagMomentsCreationGalleryExitAnalytics and setGalleryPickedCapture ~= nil then
			setGalleryPickedCapture(nil)
		end
		if FFlagMomentsAvatarMomentAutoAddMusic and setMusicAutoAdd ~= nil then
			setMusicAutoAdd(nil)
		end
	end

	return {
		getStep = navigationMachine.getStep,
		getCurrentState = navigationMachine.getStep,
		canNavigate = navigationMachine.canNavigate,
		navigate = navigationMachine.navigate,

		getActive = signal,
		getSelectedCapture = selectionStore.getSelectedCapture,
		getDescription = descriptionStore.getDescription,
		getGeneratedDescription = descriptionStore.getGeneratedDescription,
		getGenerationToken = descriptionStore.getGenerationToken,
		getGeneratedTextFeedback = descriptionStore.getGeneratedTextFeedback,
		getGeneratedSummary = descriptionStore.getGeneratedSummary,
		getCommentsEnabled = descriptionStore.getCommentsEnabled,
		getMusicList = signal2,
		getMusicEdit = computed2,
		getTextOverlayEdits = computed3,
		getTrimEdit = computed,
		getEditsMap = editsStore.getMap,
		getActiveSession = signal3,
		getIsGenerating = signal4,
		getActiveGeneration = signal5,
		getTTSAudio = signal6,
		getPendingRestoredVoice = signal7,
		getGalleryPickedCapture = signal9,
		getMusicAutoAdd = signal8,
		updateCurrentState = updateCurrentState,
		onSelectedCaptureUpdated = onSelectedCaptureUpdated,
		updateDescription = updateDescription,
		setGeneratedDescription = setGeneratedDescription,
		setGenerationToken = setGenerationToken,
		setGeneratedTextFeedback = setGeneratedTextFeedback,
		setGeneratedSummary = setGeneratedSummary,
		updateCommentsEnabled = updateCommentsEnabled,
		updateTrimEdit = updateTrimEdit,
		updateMusicEdit = updateMusicEdit,
		updateTextOverlayEdits = updateTextOverlayEdits,
		setCommittedEdit = editsStore.setCommitted,
		setActiveSession = setActiveSession,
		setIsGenerating = setIsGenerating,
		setActiveGeneration = setActiveGeneration,
		setTTSAudio = setTTSAudio,
		setPendingRestoredVoice = setPendingRestoredVoice,
		setGalleryPickedCapture = setGalleryPickedCapture,
		setMusicAutoAdd = setMusicAutoAdd,
		onMusicSearchRetrieved = onMusicSearchRetrieved,
		clearEdits = clearEdits,
	}
end

return createCreationFlowStore