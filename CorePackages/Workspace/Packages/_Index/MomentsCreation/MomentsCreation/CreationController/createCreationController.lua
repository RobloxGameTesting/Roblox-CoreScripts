local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Cryo = require(parent.Cryo)
local Signals = require(parent.Signals)

local Constants = require(MomentsCreation.Constants)
local CreationFlowState = require(MomentsCreation.Enums.CreationFlowState)
local DialogType = require(MomentsCreation.Enums.DialogType)
local MomentType = require(MomentsCreation.Enums.MomentType)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)
local MomentsTypes = require(parent.MomentsTypes)

local creationToolRegistry = require(MomentsCreation.Tools.creationToolRegistry)
local defaultCreationTools = require(MomentsCreation.Tools.defaultCreationTools)
local createCapturePreviewController = require(MomentsCreation.Preview.createCapturePreviewController)
local createTTSAudioManager = require(MomentsCreation.Audio.createTTSAudioManager)
local createEditSession = require(MomentsCreation.Stores.createEditSession)
local fireAnalyticsEvent = require(MomentsCreation.Analytics.fireAnalyticsEvent)
local makeDefaultTextOverlayEdit = require(MomentsCreation.Utils.makeDefaultTextOverlayEdit)
local clampTtsStartTime = require(MomentsCreation.Utils.clampTtsStartTime)
local isAvatarMoment = require(MomentsCreation.Utils.isAvatarMoment)
local FFlagMomentsCommentsCreatorControl = require(MomentsCreation.Flags.FFlagMomentsCommentsCreatorControl)
local GetFFlagMomentsTTSAudioOverlay = require(MomentsCreation.Flags.GetFFlagMomentsTTSAudioOverlay)
local GetFFlagMomentsTTSStartTimePositioning = require(MomentsCreation.Flags.GetFFlagMomentsTTSStartTimePositioning)
local FFlagMomentsTTSVoiceSelector = require(MomentsCreation.Flags.FFlagMomentsTTSVoiceSelector)
local FFlagMomentsTTSPublishMetadataEdits = require(MomentsCreation.Flags.FFlagMomentsTTSPublishMetadataEdits)
local FFlagMomentsTTSDraftRestore = require(MomentsCreation.Flags.FFlagMomentsTTSDraftRestore)

local FFlagMomentsCreationSkipPublishWithoutCapture = require(MomentsCreation.Flags.FFlagMomentsCreationSkipPublishWithoutCapture)
local GetFFlagMomentsGenerateTextInTextOverlay = require(MomentsCreation.Flags.GetFFlagMomentsGenerateTextInTextOverlay)
local FFlagMomentsTextOverlayOnPhotos = require(MomentsCreation.Flags.FFlagMomentsTextOverlayOnPhotos)
local FFlagMomentsAvatarMomentAutoAddMusic = require(MomentsCreation.Flags.FFlagMomentsAvatarMomentAutoAddMusic)
local FIntMomentsAvatarMomentAutoAddMusicTopN = require(MomentsCreation.Flags.FIntMomentsAvatarMomentAutoAddMusicTopN)
local FFlagMomentsReframeTool = require(MomentsCreation.Flags.FFlagMomentsReframeTool)
local FFlagMomentsCreateAvatarPosts = require(parent.SharedFlags).FFlagMomentsCreateAvatarPosts
local FFlagMomentsRenderCreatePostStatus = require(parent.SharedFlags).FFlagMomentsRenderCreatePostStatus
local FFlagMomentsAvatarLookPublishErrors = require(parent.SharedFlags).FFlagMomentsAvatarLookPublishErrors
local MomentsDraftStorage = require(MomentsCreation.Storage.MomentsDraftStorage)

local makeCreationEventFields = require(MomentsCreation.Analytics.makeCreationEventFields)

local MomentsCommon = require(parent.MomentsCommon)
local EventNames = MomentsCommon.Analytics.EventNames
local SessionManager = MomentsCommon.Analytics.SessionManager
local FunnelEventNames = MomentsCommon.Analytics.FunnelEventNames
local GetFFlagEnableMomentTextGeneration = MomentsCommon.Flags.GetFFlagEnableMomentTextGeneration
local GetFFlagMomentsCreationSaveDraft = MomentsCommon.Flags.GetFFlagMomentsCreationSaveDraft
local FFlagMomentTextGenerationFilteredSignal = MomentsCommon.Flags.FFlagMomentTextGenerationFilteredSignal
local FFlagMomentsTextOverlayV2Redesign = MomentsCommon.Flags.FFlagMomentsTextOverlayV2Redesign
local FFlagMomentsCreationGalleryExitAnalytics = MomentsCommon.Flags.FFlagMomentsCreationGalleryExitAnalytics

local createComputed = Signals.createComputed
local createSignal = Signals.createSignal

local function createCreationController(data)
	local store = data.store
	local host = data.host or {}
	local list = defaultCreationTools
	if host.toolKinds ~= nil then
		local toolKindSet = {}
		for _, toolKind in host.toolKinds do
			toolKindSet[toolKind] = true
		end
		list = {}
		for _, defaultCreationTool in defaultCreationTools do
			if toolKindSet[defaultCreationTool.kind] then
				table.insert(list, defaultCreationTool)
			end
		end
	end
	if FFlagMomentsReframeTool and host.excludeToolKinds ~= nil then
		local v = list
		list = {}
		for _, v2 in v do
			if table.find(host.excludeToolKinds, v2.kind) == nil then
				table.insert(list, v2)
			end
		end
	end
	local registry = data.registry or creationToolRegistry(list)

	if SessionManager.getSessionId(FunnelEventNames.FunnelTypes.CreationFlow) == nil then
		SessionManager.startSession(FunnelEventNames.FunnelTypes.CreationFlow)
	end
	local random = data.random or function(max: number): number
		return Random.new():NextInteger(1, max)
	end

	local function autoAddTrendingMusic(initialAvatarMoment)
		store.setMusicAutoAdd({ status = "pending" })
		local GetMusicStore = require(MomentsCreation.Stores.GetMusicStore)
		task.spawn(function()
			local landingMusic = GetMusicStore(false).fetchLandingMusic(Constants.ScreenshotMusicDuration)
			local musicAutoAdd = store.getMusicAutoAdd(false)
			if
				musicAutoAdd == nil
				or musicAutoAdd.status ~= "pending"
				or store.getSelectedCapture(false) ~= initialAvatarMoment
				or store.getEditsMap(false).music ~= nil
			then
				return
			end
			local min = math.min(FIntMomentsAvatarMomentAutoAddMusicTopN, #landingMusic)
			if min < 1 then
				store.setMusicAutoAdd(nil)
				return
			end
			local rank = random(min)
			local assetId = landingMusic[rank].AssetId
			store.setCommittedEdit("music", { assetId = assetId, startTime = 0 })
			store.setMusicAutoAdd({ status = "added", assetId = assetId, rank = rank })
		end)
	end

	if
		FFlagMomentsCreateAvatarPosts
		and data.initialAvatarMoment ~= nil
		and store.getSelectedCapture(false) ~= data.initialAvatarMoment
	then
		store.clearEdits(CreationFlowState.Preview)
		store.onSelectedCaptureUpdated(data.initialAvatarMoment)
		if FFlagMomentsAvatarMomentAutoAddMusic and FIntMomentsAvatarMomentAutoAddMusicTopN > 0 then
			autoAddTrendingMusic(data.initialAvatarMoment)
		end
	end

	local creationController

	local getActiveSession = store.getActiveSession
	local setActiveSession = store.setActiveSession

	local signal, fn = createSignal(nil)
	local signal2, fn2
	if FFlagMomentsRenderCreatePostStatus then
		signal2, fn2 = createSignal(false)
	end

	local computed = createComputed(function(p)
		local editsMap = store.getEditsMap(p)
		local edits = {}
		for k, edit in editsMap do
			if edit ~= nil then
				local result = registry.get(k)
				if result ~= nil and result.toEdits ~= nil then
					for k2, edit2 in result.toEdits(edit) do
						edits[k2] = edit2
					end
				else
					edits[k] = edit
				end
			end
		end
		return edits
	end)

	local function dropPendingMusicAutoAdd() -- 2 equivalent calls inferred from this helper
		local musicAutoAdd = store.getMusicAutoAdd(false)
		if musicAutoAdd ~= nil and musicAutoAdd.status == "pending" then
			store.setMusicAutoAdd(nil)
		end
	end

	local function makeMusicAutoAddPublishFields()
		local musicAutoAdd = store.getMusicAutoAdd(false)
		if musicAutoAdd == nil or musicAutoAdd.status ~= "added" then
			return {}
		end
		local music = computed(false).music
		return {
			musicAutoAddOutcome = music == nil and "removed"
				or music.assetId == musicAutoAdd.assetId and "kept"
				or "replaced",

			musicAutoAddRank = tostring(musicAutoAdd.rank),
		}
	end

	local getIsGenerating, fn3

	if GetFFlagEnableMomentTextGeneration() then
		getIsGenerating = store.getIsGenerating
		fn3 = store.setIsGenerating
	else
		getIsGenerating, fn3 = createSignal(false)
	end

	local fn4, fn5

	if GetFFlagEnableMomentTextGeneration() then
		fn4 = store.getActiveGeneration
		fn5 = store.setActiveGeneration
	else
		fn4, fn5 = createSignal(nil)
	end

	local function cancelActiveGeneration() -- 3 equivalent calls inferred from this helper
		local result = fn4(false)
		if result == nil then
			return
		end
		result.promise:cancel()
		fn5(nil)
		fn3(false)
	end

	local signal3, fn6 = createSignal(false)

	local signal4, setSelectedVoiceId = createSignal(nil)

	local computed2 = createComputed(function(p)
		local selectedCapture = store.getSelectedCapture(p)
		local captureType = if selectedCapture ~= nil then selectedCapture.CaptureType else nil
		local avatar
		if FFlagMomentsCreateAvatarPosts and isAvatarMoment(selectedCapture) then
			avatar = MomentType.Avatar
		end

		local v = {
			canGenerateText = host.generateMomentText ~= nil,
			captureType = captureType,
			capture = if FFlagMomentsReframeTool then selectedCapture else nil,
			momentType = avatar,
			getComposedEdits = computed,
		}
		local result = {}
		for _, v2 in registry.getAll() do
			local flag = v2.supportedCaptureTypes == nil
				or captureType ~= nil and table.find(v2.supportedCaptureTypes, captureType) ~= nil

			if FFlagMomentsCreateAvatarPosts and avatar ~= nil then
				flag = v2.supportedMomentTypes ~= nil and table.find(v2.supportedMomentTypes, avatar) ~= nil
			end
			if flag and (v2.isAvailable == nil or v2.isAvailable(v)) then
				table.insert(result, v2)
			end
		end
		return result
	end)

	local computed3 = createComputed(function(p)
		local step = store.getStep(p)
		for _, v in registry.getAll() do
			if v.step == step then
				return v
			end
		end
		return nil
	end)

	local computed4 = createComputed(function(p)
		local result = computed3(p)
		if result ~= nil and result.kind == "trim" then
			local activeSession = getActiveSession(p)
			local draft = if activeSession ~= nil then activeSession.getDraft(p) else nil
			if draft ~= nil and draft.startTime ~= nil and draft.endTime ~= nil then
				return { startTime = draft.startTime, endTime = draft.endTime }
			end
		end
		local trim = computed(p).trim
		if trim ~= nil and trim.startTime ~= nil and trim.endTime ~= nil then
			return { startTime = trim.startTime, endTime = trim.endTime }
		end
		return nil
	end)

	local computed5 = createComputed(function(p)
		local result = computed3(p)
		if result ~= nil and result.kind == "music" then
			local activeSession = getActiveSession(p)
			local draft = if activeSession ~= nil then activeSession.getDraft(p) else nil
			if draft ~= nil and draft.assetId ~= nil then
				return draft
			end
		end
		return computed(p).music
	end)

	local computed6 = createComputed(function(p)
		if not GetFFlagMomentsTTSAudioOverlay then
			return nil
		end
		local result = computed3(p)
		if result ~= nil and result.kind == "voice" then
			local activeSession = getActiveSession(p)
			local draft = if activeSession ~= nil then activeSession.getDraft(p) else nil
			if draft ~= nil and draft.text ~= nil and draft.text ~= "" then
				return draft
			end
		end
		return computed(p).tts
	end)

	local preview = data.preview or createCapturePreviewController(store, computed4, computed5)

	local flag = host.toolKinds == nil or table.find(host.toolKinds, "voice") ~= nil
	local ttsAudio
	if data.ttsAudio ~= nil then
		ttsAudio = data.ttsAudio
	elseif GetFFlagMomentsTTSAudioOverlay and flag then
		ttsAudio = store.getTTSAudio(false)
		if ttsAudio == nil then
			ttsAudio = createTTSAudioManager(nil, host.ttsAudioParent)
			store.setTTSAudio(ttsAudio)
		end
	end

	local function showModal(p)
		fn(p)
	end

	local function dismissModal()
		fn(nil)
	end

	local function dismissVoiceCoachmark()
		fn6(true)
	end

	local function withCreationSession(p)
		local sessionId = SessionManager.getSessionId(FunnelEventNames.FunnelTypes.CreationFlow)
		return Cryo.Dictionary.join(p, makeCreationEventFields.makeCreationBaseFields(sessionId))
	end

	local function navigate(p)
		store.navigate(p)
	end

	local function returnToGallery()
		if GetFFlagEnableMomentTextGeneration() then
			cancelActiveGeneration() -- inferred equivalent call
		end

		store.clearEdits(CreationFlowState.Gallery)
		setActiveSession(nil)

		if ttsAudio ~= nil then
			ttsAudio.reset()
		end
		if GetFFlagMomentsCreationSaveDraft() then
			if not host.disableDrafts then
				MomentsDraftStorage.clear()
			end
			fireAnalyticsEvent(EventNames.MomentsReturnToGallery, withCreationSession({}))
		end
	end

	local function selectCapture(galleryPickedCapture)
		local result = fn4(false)
		if GetFFlagEnableMomentTextGeneration() and result ~= nil and galleryPickedCapture ~= result.capture then
			cancelActiveGeneration() -- inferred equivalent call
		end

		store.onSelectedCaptureUpdated(galleryPickedCapture)
		if FFlagMomentsCreationGalleryExitAnalytics then
			local setGalleryPickedCapture = store.setGalleryPickedCapture
			if setGalleryPickedCapture ~= nil then
				setGalleryPickedCapture(galleryPickedCapture)
			end
		end
		if galleryPickedCapture ~= nil then
			fireAnalyticsEvent(
				EventNames.EditingFlowGalleryItemSelected,
				withCreationSession(makeCreationEventFields.makeToolFieldFromKind("gallery"))
			)
			MomentsCommon.Analytics.reportMomentsCreationStep("gallery_selected")
		end
	end

	local function setDescription(description: string)
		store.updateDescription(description)
	end

	local function beginTool(key: string)
		local result = registry.get(key)
		if result == nil then
			return
		end
		MomentsCommon.Analytics.reportMomentsEditToolOpened(result.kind)
		if result.cta.analyticsEvent ~= nil then
			fireAnalyticsEvent(
				result.cta.analyticsEvent,
				withCreationSession(makeCreationEventFields.makeToolField(result))
			)
		end

		if result.presentation == "InstantAction" then
			if result.apply ~= nil then
				result.apply(creationController)
			end
			return
		end

		local createSession = result.createSession
		local session = if createSession ~= nil then createSession() else createEditSession()

		if result.step ~= nil and not store.navigate(result.step) then
			return
		end
		if FFlagMomentsAvatarMomentAutoAddMusic and key == "music" then
			dropPendingMusicAutoAdd() -- inferred equivalent call
		end
		local edit = store.getEditsMap(false)[key]
		session.begin(edit)
		setActiveSession(session)
	end

	local function commitActiveTool()
		local activeSession = getActiveSession(false)
		local result = computed3(false)
		if activeSession == nil or result == nil then
			store.navigate(CreationFlowState.Preview)
			return
		end
		local commit = activeSession.commit()

		if result.onCommit ~= nil and result.onCommit(commit, creationController) == false then
			return
		end
		store.setCommittedEdit(result.kind, commit)

		if
			GetFFlagMomentsTTSStartTimePositioning
			and result.kind == "trim"
			and commit ~= nil
			and commit.startTime ~= nil
			and commit.endTime ~= nil
		then
			local timeDifference = commit.endTime - commit.startTime

			local tts = computed(false).tts
			if tts ~= nil and tts.startTime ~= nil and timeDifference > 0 then
				local startTime = clampTtsStartTime(tts.startTime, timeDifference)
				if startTime ~= tts.startTime then
					local clone = table.clone(tts)
					clone.startTime = startTime
					store.setCommittedEdit("voice", clone)
				end
			end
		end

		local flag = result.toEdits == nil or next(result.toEdits(commit)) ~= nil
		if result.cta.commitAnalyticsEvent ~= nil and (not result.cta.commitRequiresEdit or flag) then
			fireAnalyticsEvent(
				result.cta.commitAnalyticsEvent,
				withCreationSession(makeCreationEventFields.makeToolField(result))
			)
		end
		setActiveSession(nil)
		store.navigate(CreationFlowState.Preview)
	end

	local function saveActiveTool()
		local activeSession = getActiveSession(false)
		local result = computed3(false)
		if activeSession == nil or result == nil then
			return
		end
		local commit = activeSession.commit()
		store.setCommittedEdit(result.kind, commit)
	end

	local function clearActiveTool()
		local activeSession = getActiveSession(false)
		local result = computed3(false)
		if result == nil then
			return
		end
		if activeSession ~= nil then
			activeSession.update(nil)
		end
		if result.kind == "voice" and ttsAudio ~= nil then
			ttsAudio.reset()
		end
	end

	local function discardActiveTool()
		local activeSession = getActiveSession(false)
		local result = computed3(false)
		if activeSession ~= nil then
			activeSession.discard()
		end

		if result ~= nil and result.kind == "voice" and ttsAudio ~= nil then
			local tts = computed(false).tts
			if tts ~= nil and tts.text ~= nil and tts.text ~= "" then
				ttsAudio.generate(tts.text, tts.voiceId)
			else
				ttsAudio.reset()
			end
		end
		if result ~= nil and result.cta.cancelAnalyticsEvent ~= nil then
			fireAnalyticsEvent(
				result.cta.cancelAnalyticsEvent,
				withCreationSession(makeCreationEventFields.makeToolField(result))
			)
		end

		if result ~= nil then
			MomentsCommon.Analytics.reportMomentsEditToolAbandoned(result.kind)
		end
		setActiveSession(nil)
		store.navigate(CreationFlowState.Preview)
	end

	local function updateCommittedEdit(p: string, p2)
		store.setCommittedEdit(p, p2)
	end

	local function dismiss()
		if
			FFlagMomentsRenderCreatePostStatus
			and host.canDismissCreationFlow ~= nil
			and not host.canDismissCreationFlow()
		then
			return
		end

		local selectedCapture = if FFlagMomentsCreateAvatarPosts then store.getSelectedCapture(false) else nil
		local avatarMoment = FFlagMomentsCreateAvatarPosts and isAvatarMoment(selectedCapture)
		if GetFFlagEnableMomentTextGeneration() then
			cancelActiveGeneration() -- inferred equivalent call

			if host.dismissGenerationToasts ~= nil then
				host.dismissGenerationToasts()
			end
		end
		fn(nil)
		local v = if data.excludeGallery then CreationFlowState.Preview else CreationFlowState.Gallery
		store.clearEdits(v)

		if ttsAudio ~= nil then
			ttsAudio.destroy()
			store.setTTSAudio(nil)
		end
		if GetFFlagMomentsCreationSaveDraft() and not host.disableDrafts and not avatarMoment then
			MomentsDraftStorage.clear()
		end
		if host.exitCreationFlow ~= nil then
			host.exitCreationFlow()
		end
	end

	local function emitGeneratedTextFeedback(generatedTextFeedback: string)
		if not FFlagMomentTextGenerationFilteredSignal or host.momentGeneratedTextFeedback == nil then
			return
		end
		local generationToken = store.getGenerationToken(false)
		if generationToken == nil or generationToken == "" then
			return
		end
		host.momentGeneratedTextFeedback(generationToken, generatedTextFeedback):catch(function() end)
	end

	local function submitGeneratedTextFeedback(generatedTextFeedback: string)
		if not FFlagMomentTextGenerationFilteredSignal then
			return
		end
		if generatedTextFeedback == "policy_violation" then
			store.setGeneratedTextFeedback(nil)
			emitGeneratedTextFeedback(generatedTextFeedback)
		else
			store.setGeneratedTextFeedback(generatedTextFeedback)
		end
	end

	local lastValue = 0

	local function acceptPublishTap(): boolean -- 1 equivalent call inferred from this helper
		if host.publishDebounceSeconds == nil then
			return true
		end
		local v = if data.clock ~= nil then data.clock() else os.clock()
		if v - lastValue < host.publishDebounceSeconds then
			return false
		end
		lastValue = v
		return true
	end

	local function settlePublishResult(moment)
		local Promise = require(parent.Promise)
		if FFlagMomentsRenderCreatePostStatus and Promise.is(moment) then
			fn2(true)
			local function finishPublish(didPublish: boolean, errorMessageKey: string?) -- 1 equivalent call inferred from this helper
				fn2(false)
				if host.onPublishFinished ~= nil then
					if FFlagMomentsAvatarLookPublishErrors and errorMessageKey ~= nil then
						host.onPublishFinished(didPublish, errorMessageKey)
					else
						host.onPublishFinished(didPublish)
					end
				end
				if didPublish then
					dismiss()
				end
			end
			moment:andThen(function(value)
				if FFlagMomentsAvatarLookPublishErrors and type(value) == "table" then
					finishPublish(value.didPublish == true, value.errorMessageKey) -- inferred equivalent call
					return
				end
				local v = type(value) == "boolean" and value
				fn2(false)
				if host.onPublishFinished ~= nil then
					host.onPublishFinished(v)
				end

				if v then
					dismiss()
				end
			end, function()
				fn2(false)
				if host.onPublishFinished ~= nil then
					host.onPublishFinished(false)
				end
			end)
			return
		end
		dismiss()
	end

	local function publish()
		if FFlagMomentsRenderCreatePostStatus and signal2(false) then
			return
		end
		local description = store.getDescription(false)
		if host.isTextFiltered ~= nil and host.isTextFiltered(description) then
			fn({
				modalType = DialogType.TextFiltered,
				modalProps = { onConfirm = dismissModal },
			})
			return
		end

		if FFlagMomentsCreationSkipPublishWithoutCapture and store.getSelectedCapture(false) == nil then
			return
		elseif not acceptPublishTap() then -- inferred equivalent call
			return
		end

		if FFlagMomentsAvatarMomentAutoAddMusic then
			dropPendingMusicAutoAdd() -- inferred equivalent call
		end

		if FFlagMomentsTTSDraftRestore and store.getPendingRestoredVoice(false) ~= nil then
			store.setPendingRestoredVoice(nil)
			store.setCommittedEdit("voice", nil)
		end

		if FFlagMomentTextGenerationFilteredSignal then
			local generatedTextFeedback = store.getGeneratedTextFeedback(false)
			if generatedTextFeedback ~= nil then
				emitGeneratedTextFeedback(generatedTextFeedback)
			end
		end

		local sessionId = SessionManager.getSessionId(FunnelEventNames.FunnelTypes.CreationFlow)
		local moment
		if host.createMoment ~= nil then
			local timeLength = preview.playback.getTimeLength(false)
			if FFlagMomentsCommentsCreatorControl then
				moment = host.createMoment(
					store.getSelectedCapture(false),
					computed(false),
					description,
					sessionId,
					timeLength,
					store.getCommentsEnabled(false)
				)
			else
				moment = host.createMoment(
					store.getSelectedCapture(false),
					computed(false),
					description,
					sessionId,
					timeLength
				)
			end
		end

		local joined = Cryo.Dictionary.join(
			makeCreationEventFields.makeStepField(EventNames.MomentsEditingFlowPublished),
			makeCreationEventFields.makeCreationBaseFields(sessionId)
		)
		if GetFFlagEnableMomentTextGeneration() then
			local textOverlayEdits = store.getTextOverlayEdits(false)
			local text
			if textOverlayEdits ~= nil and textOverlayEdits[1] ~= nil then
				text = textOverlayEdits[1].text
			end
			joined = Cryo.Dictionary.join(
				joined,
				makeCreationEventFields.makeGeneratedTextOutcomeFields(
					store.getGeneratedDescription(false),
					description,
					store.getGeneratedSummary(false),
					text
				)
			)
		end

		local v = GetFFlagMomentsTTSAudioOverlay and FFlagMomentsTTSPublishMetadataEdits
		if FFlagMomentsTTSVoiceSelector and not v then
			local tts = computed(false).tts
			if tts ~= nil then
				joined = Cryo.Dictionary.join(joined, { voiceId = tostring(tts.voiceId) })
			end
		end
		if GetFFlagMomentsTTSAudioOverlay and GetFFlagMomentsTTSStartTimePositioning and not v then
			local result = computed(false)
			local tts = result.tts
			if tts ~= nil then
				local startTime = tts.startTime or 0
				local ttsVideoDurationSeconds
				if result.trim ~= nil then
					ttsVideoDurationSeconds = result.trim.endTime - result.trim.startTime
				else
					ttsVideoDurationSeconds = preview.playback.getTimeLength(false)
				end
				joined = Cryo.Dictionary.join(joined, {
					ttsStartTimeSeconds = tostring(startTime),
					ttsVideoDurationSeconds = tostring(ttsVideoDurationSeconds),
					ttsStartTimeFraction = tostring(if ttsVideoDurationSeconds > 0 then startTime / ttsVideoDurationSeconds else 0),
				})
			end
		end
		if v then
			local result = computed(false)
			local tts = result.tts
			if tts ~= nil then
				local v2
				if result.trim ~= nil then
					v2 = result.trim.endTime - result.trim.startTime
				else
					v2 = preview.playback.getTimeLength(false)
				end

				local timeLength

				if
					ttsAudio ~= nil
					and ttsAudio.getLoadedText(false) == tts.text
					and ttsAudio.getLoadedVoiceId(false) == tts.voiceId
				then
					timeLength = ttsAudio.getTimeLength(false)
				end
				joined = Cryo.Dictionary.join(
					joined,
					makeCreationEventFields.makeVoicePublishSummaryFields(tts, v2, timeLength)
				)
			end
		end
		if FFlagMomentsTextOverlayV2Redesign then
			local textOverlays = computed(false).textOverlays
			joined = Cryo.Dictionary.join(
				joined,
				makeCreationEventFields.makeTextOverlayPublishSummaryFields(textOverlays and textOverlays[1])
			)
		end
		if FFlagMomentsAvatarMomentAutoAddMusic then
			joined = Cryo.Dictionary.join(joined, makeMusicAutoAddPublishFields())
		end
		fireAnalyticsEvent(EventNames.MomentsEditingFlowPublished, joined)
		MomentsCommon.Analytics.reportMomentsCreationStep("published")

		local analytics = MomentsCommon.Analytics
		local result = computed(false)
		local count = 0
		if result.music ~= nil then
			count += 1
			analytics.reportMomentsPublishedWithEdit("music")
		end
		if result.trim ~= nil then
			count += 1
			analytics.reportMomentsPublishedWithEdit("trim")
		end
		if result.textOverlays ~= nil and #result.textOverlays > 0 then
			count += 1
			analytics.reportMomentsPublishedWithEdit("text_overlay")
		end
		if result.stickerOverlays ~= nil and #result.stickerOverlays > 0 then
			count += 1
			analytics.reportMomentsPublishedWithEdit("sticker")
		end
		if description ~= nil and description ~= "" then
			count += 1
			analytics.reportMomentsPublishedWithEdit("description")
		end

		if GetFFlagMomentsTTSAudioOverlay and result.tts ~= nil then
			count += 1
			analytics.reportMomentsPublishedWithEdit("tts")
		end
		analytics.reportMomentsPublishedEditCount(count)

		local selectedCapture = store.getSelectedCapture(false)
		if selectedCapture ~= nil then
			local text = selectedCapture.CaptureType == Enum.CaptureType.Video and "video"
				or selectedCapture.CaptureType == Enum.CaptureType.Screenshot and "screenshot"
				or "unknown"

			analytics.reportMomentsPublishedByCaptureType(text)
		end
		if FFlagMomentsRenderCreatePostStatus then
			settlePublishResult(moment)
		else
			dismiss()
		end
	end

	local function getCanGenerateText(_): boolean
		if host.generateMomentText == nil then
			return false
		end
		if not FFlagMomentsTextOverlayOnPhotos then
			return true
		end
		local selectedCapture = store.getSelectedCapture(false)
		return selectedCapture ~= nil and selectedCapture.CaptureType == Enum.CaptureType.Video
	end

	local function generateText(p: string?)
		if getIsGenerating(false) then
			return
		end
		if host.generateMomentText == nil then
			return
		end
		local selectedCapture = store.getSelectedCapture(false)
		if selectedCapture == nil then
			return
		end
		if GetFFlagEnableMomentTextGeneration() and host.onGenerateTextWillReplaceInput ~= nil then
			local textOverlayEdits = store.getTextOverlayEdits(false)
			if textOverlayEdits ~= nil and #textOverlayEdits > 0 then
				host.onGenerateTextWillReplaceInput()
			end
		end
		fn3(true)
		local promise = host.generateMomentText(selectedCapture, p)
		if promise == nil then
			fn3(false)
			return
		end
		if GetFFlagEnableMomentTextGeneration() then
			fn5({ promise = promise, capture = selectedCapture })
		end

		promise:andThen(function(data)
			if GetFFlagEnableMomentTextGeneration() then
				fn5(nil)
			end

			if FFlagMomentTextGenerationFilteredSignal and data ~= nil and data.error == "CONTENT_FILTERED" then
				fireAnalyticsEvent(EventNames.EditingFlowGenerateTextFiltered, withCreationSession({}))
				MomentsCommon.Analytics.reportMomentsGenerateText("filtered")
				if host.onGenerateTextFiltered ~= nil then
					host.onGenerateTextFiltered()
				end
				fn3(false)
				return
			end
			if data == nil or data.error ~= nil then
				fireAnalyticsEvent(EventNames.EditingFlowGenerateTextFailed, withCreationSession({}))
				MomentsCommon.Analytics.reportMomentsGenerateText("failed")
				if host.onGenerateTextFailure ~= nil then
					host.onGenerateTextFailure()
				end
				fn3(false)
				return
			end
			if data.summary ~= nil and data.summary ~= "" then
				local textOverlayEdits = store.getTextOverlayEdits(false)
				local textOverlayEdit = if textOverlayEdits ~= nil then textOverlayEdits[1] else nil
				local v

				if GetFFlagEnableMomentTextGeneration() and textOverlayEdit ~= nil then
					v = table.clone(textOverlayEdit)
				else
					v = makeDefaultTextOverlayEdit()
				end
				v.text = data.summary

				local clone

				if textOverlayEdits == nil or #textOverlayEdits == 0 then
					clone = { v }
				else
					clone = table.clone(textOverlayEdits)
					clone[1] = v
				end
				store.updateTextOverlayEdits(clone)

				if GetFFlagMomentsGenerateTextInTextOverlay() then
					local activeSession = getActiveSession(false)
					local result = computed3(false)
					if activeSession ~= nil and result ~= nil and result.kind == "text" then
						local draft = activeSession.getDraft(false)
						local v2 = draft and draft[1]
						if v2 ~= nil then
							local clone2 = table.clone(v2)
							clone2.text = data.summary
							activeSession.update({ clone2 })
						else
							activeSession.update(clone)
						end
					end
				end

				if GetFFlagEnableMomentTextGeneration() then
					store.setGeneratedSummary(data.summary)
				end
			end
			if data.description ~= nil and data.description ~= "" then
				store.updateDescription(data.description)

				if FFlagMomentTextGenerationFilteredSignal or GetFFlagEnableMomentTextGeneration() then
					store.setGeneratedDescription(data.description)
					store.setGenerationToken(data.generationToken)

					store.setGeneratedTextFeedback(nil)
				end
			end
			fireAnalyticsEvent(EventNames.EditingFlowGenerateTextSucceeded, withCreationSession({}))
			MomentsCommon.Analytics.reportMomentsGenerateText("succeeded")
			if host.onGenerateTextSuccess ~= nil then
				host.onGenerateTextSuccess()
			end
			fn3(false)
		end)
			:catch(function()
				if GetFFlagEnableMomentTextGeneration() then
					fn5(nil)
				end
				fireAnalyticsEvent(EventNames.EditingFlowGenerateTextFailed, withCreationSession({}))
				MomentsCommon.Analytics.reportMomentsGenerateText("failed")
				if host.onGenerateTextFailure ~= nil then
					host.onGenerateTextFailure()
				end
				fn3(false)
			end)
	end

	local function onDisabledToolActivated(kind: string)
		if
			GetFFlagEnableMomentTextGeneration()
			and kind == "text"
			and getIsGenerating(false)
			and host.onGenerateTextManualEditBlocked ~= nil
		then
			host.onGenerateTextManualEditBlocked()
		end
	end

	local function exit()
		local stepField = makeCreationEventFields.makeStepField(EventNames.MomentsEditingFlowExited)
		if FFlagMomentsCreationGalleryExitAnalytics then
			local selectedCapture = store.getSelectedCapture(false)
			local getGalleryPickedCapture = store.getGalleryPickedCapture
			local galleryPickedCapture = if getGalleryPickedCapture ~= nil then getGalleryPickedCapture(false) else nil
			stepField.endReason = selectedCapture == nil and "closed_before_select"
				or selectedCapture == galleryPickedCapture and "discarded_after_select"
				or "exited_preselected"
		end

		fireAnalyticsEvent(EventNames.MomentsEditingFlowExited, withCreationSession(stepField))
		dismiss()
	end

	creationController = {
		getStep = store.getStep,
		navigate = navigate,
		returnToGallery = returnToGallery,
		getSelectedCapture = store.getSelectedCapture,
		selectCapture = selectCapture,
		getDescription = store.getDescription,
		setDescription = setDescription,
		getAvailableTools = computed2,
		getActiveTool = computed3,
		getActiveSession = getActiveSession,
		getComposedEdits = computed,
		getEffectiveTTS = computed6,
		beginTool = beginTool,
		commitActiveTool = commitActiveTool,
		saveActiveTool = saveActiveTool,
		clearActiveTool = clearActiveTool,
		discardActiveTool = discardActiveTool,
		updateCommittedEdit = updateCommittedEdit,
		onDisabledToolActivated = onDisabledToolActivated,
		getActiveModal = signal,
		showModal = showModal,
		dismissModal = dismissModal,
		getVoiceCoachmarkDismissed = signal3,
		dismissVoiceCoachmark = dismissVoiceCoachmark,
		getSelectedVoiceId = signal4,
		setSelectedVoiceId = setSelectedVoiceId,
		getIsPublishing = signal2,
		publish = publish,
		exit = exit,
		generateText = generateText,
		getIsGenerating = getIsGenerating,
		getCanGenerateText = getCanGenerateText,
		submitGeneratedTextFeedback = submitGeneratedTextFeedback,
		preview = preview,
		ttsAudio = ttsAudio,
		ttsAudioParent = host.ttsAudioParent,
	}

	return creationController
end

return createCreationController