local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local FoundationProvider = Foundation.FoundationProvider
local Icon = Foundation.Icon
local View = Foundation.View

local ColorMode = Foundation.Enums.ColorMode

local useCallback = React.useCallback
local useEffect = React.useEffect
local useMemo = React.useMemo
local useRef = React.useRef
local useTokens = Foundation.Hooks.useTokens

local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useFormFactor = MomentsCommon.Hooks.useFormFactor
local useToggleState = MomentsCommon.Hooks.useToggleState
local FormFactor = MomentsCommon.Enums.FormFactor
local GradientBackdrop = MomentsCommon.Components.GradientBackdrop

local EventNames = MomentsCommon.Analytics.EventNames
local SessionManager = MomentsCommon.Analytics.SessionManager
local FunnelEventNames = MomentsCommon.Analytics.FunnelEventNames
local fireAnalyticsEvent = require(MomentsCreation.Analytics.fireAnalyticsEvent)
local makeCreationEventFields = require(MomentsCreation.Analytics.makeCreationEventFields)
local isAvatarMoment = require(MomentsCreation.Utils.isAvatarMoment)
local GetFFlagEnableMomentTextGeneration = MomentsCommon.Flags.GetFFlagEnableMomentTextGeneration
local GetFFlagMomentsCreationSaveDraft = MomentsCommon.Flags.GetFFlagMomentsCreationSaveDraft

local useSignalState = SignalsReact.useSignalState

local CreationController = require(MomentsCreation.CreationController)
local CreationControllerProvider = CreationController.CreationControllerProvider
local useCreationController = CreationController.useCreationController

local useAutoDismissState = require(MomentsCreation.Hooks.useAutoDismissState)
local useDraftRestoreEffect = require(MomentsCreation.Hooks.useDraftRestoreEffect)
local useDraftSaveEffect = require(MomentsCreation.Hooks.useDraftSaveEffect)
local useRestoredVoiceoverCheck = require(MomentsCreation.Hooks.useRestoredVoiceoverCheck)
local useDescriptionKeyboardInset = require(MomentsCreation.Hooks.useDescriptionKeyboardInset)
local GetFFlagMomentsStickerButton = MomentsCommon.Flags.GetFFlagMomentsStickerButton
local GetFFlagMomentsTTSAudioOverlay = require(MomentsCreation.Flags.GetFFlagMomentsTTSAudioOverlay)
local FFlagMomentsReframeTool = require(MomentsCreation.Flags.FFlagMomentsReframeTool)
local GetFFlagMomentsTTSCoachmark = require(MomentsCreation.Flags.GetFFlagMomentsTTSCoachmark)
local FFlagMomentsTTSDraftRestore = require(MomentsCreation.Flags.FFlagMomentsTTSDraftRestore)

local GetFFlagMomentsCreationCloseButtonZIndexFix = require(MomentsCreation.Flags.GetFFlagMomentsCreationCloseButtonZIndexFix)
local FFlagMomentsCreationToolsIxpEnabled = require(MomentsCreation.Flags.FFlagMomentsCreationToolsIxpEnabled)
local FFlagMomentsCreationMusicEditorRedesign = require(MomentsCreation.Flags.FFlagMomentsCreationMusicEditorRedesign)
local FFlagMomentsTextOverlayTopNav = require(MomentsCreation.Flags.FFlagMomentsTextOverlayTopNav)

local FFlagMomentsCreationCompactPanelSquareCorners = require(MomentsCreation.Flags.FFlagMomentsCreationCompactPanelSquareCorners)
local FStringMomentsCreationToolsIxpLayer = require(MomentsCreation.Flags.FStringMomentsCreationToolsIxpLayer)
local FFlagMomentsCreationToolsIxpEnabled2 = require(MomentsCreation.Flags.FFlagMomentsCreationToolsIxpEnabled2)
local FStringMomentsCreationToolsIxpLayer2 = require(MomentsCreation.Flags.FStringMomentsCreationToolsIxpLayer2)
local FFlagMomentsCreationToolsIxpEnabled3 = require(MomentsCreation.Flags.FFlagMomentsCreationToolsIxpEnabled3)
local FStringMomentsCreationToolsIxpLayer3 = require(MomentsCreation.Flags.FStringMomentsCreationToolsIxpLayer3)

local FFlagMomentsTextOverlayDragToDeleteRefinement = require(MomentsCreation.Flags.FFlagMomentsTextOverlayDragToDeleteRefinement)
local FFlagMomentsCreationGalleryExitAnalytics = MomentsCommon.Flags.FFlagMomentsCreationGalleryExitAnalytics
local FFlagMomentsCreateAvatarPosts = require(parent.SharedFlags).FFlagMomentsCreateAvatarPosts
local FFlagMomentsRenderCreatePostStatus = require(parent.SharedFlags).FFlagMomentsRenderCreatePostStatus
local FFlagMomentsAvatarLookPublishErrors = require(parent.SharedFlags).FFlagMomentsAvatarLookPublishErrors
local logMomentsLayerExposure = MomentsCommon.Utils.logMomentsLayerExposure
local StepStub = require(script.Parent.StepStub)

local CreationFlowState = require(MomentsCreation.Enums.CreationFlowState)
local DialogType = require(MomentsCreation.Enums.DialogType)
local DockedEditorContext = require(MomentsCreation.Contexts.DockedEditorContext)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)

local CaptureView = require(MomentsCreation.Components.CaptureView)
local CreationMediaProvider = require(MomentsCreation.Components.CreationMediaProvider)
local DescriptionView = require(MomentsCreation.Components.DescriptionView)
local EditCTABar = require(MomentsCreation.Components.EditCTABar)
local GalleryView = require(MomentsCreation.Components.GalleryView)
local PlaybackControls = require(MomentsCreation.Components.PlaybackControls)
local PreviewView = require(MomentsCreation.Components.PreviewView)
local ExitConfirmationDialog = require(MomentsCreation.Components.Dialogs.ExitConfirmationDialog)
local TextFilteredDialog = require(MomentsCreation.Components.Dialogs.TextFilteredDialog)
local GenerateTextOptionsDialog = require(MomentsCreation.Components.Dialogs.GenerateTextOptionsDialog)
local VoiceoverErrorDialog = require(MomentsCreation.Components.Dialogs.VoiceoverErrorDialog)
local VoiceoverDeleteConfirmDialog = require(MomentsCreation.Components.Dialogs.VoiceoverDeleteConfirmDialog)
local ReframeDiscardDialog = require(MomentsCreation.Components.Dialogs.ReframeDiscardDialog)
local VoiceSelectorDialog = require(MomentsCreation.Components.Dialogs.VoiceSelectorDialog)
local VoiceBackControls = require(MomentsCreation.Components.Voice.VoiceBackControls)

local sampleCaptures = require(MomentsCreation.Capture.sampleCaptures)
local publishMoment = require(MomentsCreation.Upload.publishMoment)
local isTextFiltered = require(MomentsCreation.Moderation.isTextFiltered)

local MusicChip = require(MomentsCreation.Components.MusicChip)

local isStudio = require(parent.MomentsCommon.isStudio)

local studio = isStudio()
local captures = if studio then sampleCaptures else {}

local vector2 = Vector2.new(1120, 920)

local function noopActivated() end
local stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None }

local function GallerySourceView(props)
	local captureSource = props.captureSource
	local captures = useSignalState(captureSource.getCaptures)
	local signalState = useSignalState(captureSource.getIsFinished)
	return React.createElement(GalleryView, {
		captures = captures,
		layoutOrder = props.layoutOrder,
		onCaptureSelected = props.onCaptureSelected,
		onNextCallback = props.onNextCallback,
		selectedCapture = props.selectedCapture,

		hasMoreCaptures = not signalState,
		onShowMore = captureSource.fetchMore,
	})
end

local function CreationFlowContent(props)
	local creationController = useCreationController()

	if GetFFlagMomentsCreationSaveDraft() then
		useDraftRestoreEffect(props.captureSource, props.disableDrafts)
		useDraftSaveEffect(props.disableDrafts)
		if FFlagMomentsTTSDraftRestore then
			useRestoredVoiceoverCheck(creationController)
		end
	end

	local deviceInsets = useDeviceInsets()
	local tokens = useTokens()
	local formFactor = useFormFactor()
	local toggleState = useToggleState(false)
	local showText, onActivated = useAutoDismissState()

	local current = useSignalState(creationController.getStep)
	local selectedCapture = useSignalState(creationController.getSelectedCapture)

	local avatarMoment =
		if FFlagMomentsCreateAvatarPosts and isAvatarMoment(selectedCapture) then selectedCapture else nil

	local signalState = useSignalState(creationController.getComposedEdits)
	local tools = useSignalState(creationController.getAvailableTools)
	local signalState2 = useSignalState(creationController.getActiveTool)
	local signalState3 = useSignalState(creationController.getActiveModal)
	local signalState4 = useSignalState(creationController.getIsGenerating)

	local signalState5
	if FFlagMomentsRenderCreatePostStatus then
		signalState5 = useSignalState(creationController.getIsPublishing)
	end

	local music = signalState.music

	local descriptionKeyboardInset, fn = useDescriptionKeyboardInset(
		current == CreationFlowState.Description
			or GetFFlagMomentsTTSAudioOverlay and current == CreationFlowState.Voice
	)

	local flag = false
	local kind
	local onAbsoluteSizeChanged = fn
	if FFlagMomentsReframeTool then
		local state, setState = React.useState(false)
		flag = signalState2 ~= nil and signalState2.layout == "SidePanel" and current == signalState2.step
		kind = if flag then state and "Beside" or "Below" else nil

		onAbsoluteSizeChanged = useCallback(function(guiObject)
			fn(guiObject)
			setState(guiObject.AbsoluteSize.X >= 760)
		end, { fn })
	end

	local v = 0
	local value
	if FFlagMomentsCreationMusicEditorRedesign then
		local dockedEditorHeight, setDockedEditorHeight = React.useState(0)
		v = dockedEditorHeight
		value = useMemo(function()
			return { setDockedEditorHeight = setDockedEditorHeight }
		end, { setDockedEditorHeight })
	end

	local captureSource = props.captureSource

	local onCaptureSelected = useCallback(function(p)
		creationController.selectCapture(p)
		onActivated()
	end, { creationController, onActivated })

	local function withCreationSession(p)
		local sessionId = SessionManager.getSessionId(FunnelEventNames.FunnelTypes.CreationFlow)
		return Cryo.Dictionary.join(p, makeCreationEventFields.makeCreationBaseFields(sessionId))
	end

	local function flowStepFields()
		return withCreationSession(makeCreationEventFields.makeStepFieldFromState((creationController.getStep(false))))
	end

	local onNextCallback = useCallback(function()
		fireAnalyticsEvent(EventNames.EditingFlowNextButtonPressed, flowStepFields())
		creationController.navigate(CreationFlowState.Preview)
		onActivated()
		fireAnalyticsEvent(
			EventNames.MomentsEditingFlowContinueToEditButtonPressed,
			withCreationSession(
				makeCreationEventFields.makeStepField(EventNames.MomentsEditingFlowContinueToEditButtonPressed)
			)
		)
	end, { creationController, onActivated })

	local onContinueCallback = useCallback(function()
		fireAnalyticsEvent(EventNames.EditingFlowNextButtonPressed, flowStepFields())
		creationController.navigate(CreationFlowState.Description)
		toggleState.disable()
		fireAnalyticsEvent(
			EventNames.MomentsEditingFlowContinueToDescriptionButtonPressed,
			withCreationSession(
				makeCreationEventFields.makeStepField(EventNames.MomentsEditingFlowContinueToDescriptionButtonPressed)
			)
		)
	end, { creationController, toggleState.disable })

	local onReturnToEditing = useCallback(function()
		fireAnalyticsEvent(EventNames.EditingFlowReturnButtonPressed, flowStepFields())
		creationController.navigate(CreationFlowState.Preview)
	end, { creationController })

	local onToolSelected = useCallback(function(p: string)
		creationController.beginTool(p)
	end, { creationController })

	local onActivated2 = useCallback(function()
		creationController.beginTool("music")
	end, { creationController })

	local onRemove = useCallback(function()
		creationController.updateCommittedEdit("music", nil)
	end, { creationController })

	local callback = useCallback(function()
		fireAnalyticsEvent(EventNames.EditingFlowReturnButtonPressed, flowStepFields())
		creationController.showModal({
			modalType = DialogType.ExitCreationConfirmation,
			modalProps = {
				onCancel = creationController.dismissModal,
				onConfirm = function()
					creationController.dismissModal()
					creationController.returnToGallery()
					toggleState.disable()
				end,
			},
		})
	end, { creationController, toggleState.disable })

	local onPublish = useCallback(function()
		creationController.publish()
	end, { creationController })

	local onActivated3 = useCallback(function()
		if selectedCapture then
			creationController.showModal({
				modalType = DialogType.ExitCreationConfirmation,
				modalProps = {
					onCancel = creationController.dismissModal,
					onConfirm = creationController.exit,
				},
			})
		else
			creationController.exit()
		end
	end, { creationController, selectedCapture })

	local ref = useRef(nil)
	useEffect(function()
		local refCurrent = ref.current
		ref.current = current

		if current == CreationFlowState.Gallery then
			local stepField = makeCreationEventFields.makeStepField(EventNames.EditingFlowGalleryPageAppear)
			if FFlagMomentsCreationGalleryExitAnalytics then
				local captures2 = if captureSource ~= nil then captureSource.getCaptures(false) else captures
				local eligibleCaptureCount = #captures2
				local totalCaptureCount = eligibleCaptureCount
				if captureSource ~= nil and captureSource.getTotalCaptureCount ~= nil then
					totalCaptureCount = captureSource.getTotalCaptureCount(false)
				end
				stepField.eligibleCaptureCount = tostring(eligibleCaptureCount)
				stepField.totalCaptureCount = tostring(totalCaptureCount)
			end
			fireAnalyticsEvent(EventNames.EditingFlowGalleryPageAppear, withCreationSession(stepField))
		elseif current == CreationFlowState.Preview then
			local isTrimming = refCurrent == CreationFlowState.Trimming
				or refCurrent == CreationFlowState.Music
				or refCurrent == CreationFlowState.TextOverlay
				or GetFFlagMomentsStickerButton() and refCurrent == CreationFlowState.StickerOverlay
				or GetFFlagMomentsTTSAudioOverlay and refCurrent == CreationFlowState.Voice
				or FFlagMomentsReframeTool and refCurrent == CreationFlowState.Reframe
			if not isTrimming then
				fireAnalyticsEvent(
					EventNames.EditingFlowEditPageAppear,
					withCreationSession(makeCreationEventFields.makeStepField(EventNames.EditingFlowEditPageAppear))
				)

				if FFlagMomentsCreationToolsIxpEnabled and not props.disableExperimentExposure then
					logMomentsLayerExposure(FStringMomentsCreationToolsIxpLayer)
				end

				if FFlagMomentsCreationToolsIxpEnabled2 and not props.disableExperimentExposure then
					logMomentsLayerExposure(FStringMomentsCreationToolsIxpLayer2)
				end
				if FFlagMomentsCreationToolsIxpEnabled3 and not props.disableExperimentExposure then
					logMomentsLayerExposure(FStringMomentsCreationToolsIxpLayer3)
				end
			end
		elseif current == CreationFlowState.Description then
			fireAnalyticsEvent(
				EventNames.EditingFlowPreviewPageAppear,
				withCreationSession(makeCreationEventFields.makeStepField(EventNames.EditingFlowPreviewPageAppear))
			)
		end
	end, { current, props.disableExperimentExposure })

	useEffect(function()
		if
			current == CreationFlowState.Gallery
			or current == CreationFlowState.Music
			or current == CreationFlowState.Description
		then
			toggleState.disable()
		end
	end, { current, toggleState.disable })

	local callback2 = useCallback(function()
		if not signalState3 or not signalState3.modalType then
			return nil
		end
		if signalState3.modalType == DialogType.ExitCreationConfirmation then
			return React.createElement(
				ExitConfirmationDialog,
				if FFlagMomentsCreateAvatarPosts and avatarMoment ~= nil then Cryo.Dictionary.join(signalState3.modalProps, {
					bodyLocalizationKey = "Feature.Moments.Description.LeaveAvatarMomentsCreation",
				}) else signalState3.modalProps
			)
		elseif signalState3.modalType == DialogType.TextFiltered then
			return React.createElement(TextFilteredDialog, signalState3.modalProps)
		elseif signalState3.modalType == DialogType.GenerateTextOptions then
			return React.createElement(GenerateTextOptionsDialog, signalState3.modalProps)
		elseif signalState3.modalType == DialogType.VoiceoverError then
			return React.createElement(VoiceoverErrorDialog, signalState3.modalProps)
		elseif signalState3.modalType == DialogType.VoiceoverDelete then
			return React.createElement(VoiceoverDeleteConfirmDialog, signalState3.modalProps)
		elseif signalState3.modalType == DialogType.VoiceSelector then
			return React.createElement(VoiceSelectorDialog, signalState3.modalProps)
		elseif FFlagMomentsReframeTool and signalState3.modalType == DialogType.ReframeDiscard then
			return React.createElement(ReframeDiscardDialog, signalState3.modalProps)
		end
		return nil
	end, { signalState3, if FFlagMomentsCreateAvatarPosts then avatarMoment else nil })

	local callback3 = useCallback(function(presentation: string)
		if signalState2 == nil or signalState2.presentation ~= presentation or current ~= signalState2.step then
			return nil
		end
		if signalState2.renderEditor ~= nil then
			local editor = signalState2.renderEditor(creationController, kind)
			if editor ~= nil then
				return editor
			end
		end
		return React.createElement(StepStub(signalState2.kind), {})
	end, { signalState2, current, creationController, kind })

	local result = useMemo(function()
		local signal, setItemSize = Signals.createSignal(Vector2.zero)
		return { getItemSize = signal, setItemSize = setItemSize }
	end, {})

	local result2 = useMemo(function()
		local signal, setItemResolution = Signals.createSignal(Vector2.zero)
		return { getItemResolution = signal, setItemResolution = setItemResolution }
	end, {})

	local result3 = useMemo(function()
		local signal, set = Signals.createSignal(false)
		return { get = signal, set = set }
	end, {})
	local signalState6 = useSignalState(result3.get)

	if FFlagMomentsTextOverlayDragToDeleteRefinement then
		useEffect(function()
			result3.set(false)
		end, { current, result3 })
	end

	local result4 = useMemo(function()
		return {
			getItemSize = result.getItemSize,
			getItemResolution = result2.getItemResolution,
			setIsOverlayDragging = result3.set,
		}
	end, { result, result2, result3 })

	local onAbsoluteSizeChanged2 = useCallback(function(guiObject)
		result.setItemSize(guiObject.AbsoluteSize)
	end, { result })

	local onResolutionChanged = useCallback(function(itemResolution: Vector2)
		result2.setItemResolution(itemResolution)
	end, { result2 })

	local previewLayers = useMemo(function()
		local previewLayers = {}
		for _, tool in tools do
			if tool.renderPreviewLayer ~= nil then
				previewLayers[tool.kind .. "PreviewLayer"] = tool.renderPreviewLayer(creationController, result4)
			end
		end
		return previewLayers
	end, { tools, creationController, result4 })

	local scaleType = if toggleState.enabled then Enum.ScaleType.Fit else Enum.ScaleType.Crop

	local AvatarMomentContainer = require(MomentsCreation.Components.AvatarMomentContainer)

	local children = React.createElement(View, {
		backgroundStyle = tokens.Color.Common.Scrim,
		tag = "position-center-center anchor-center-center size-full-full",
		onActivated = onActivated3,
		stateLayer = stateLayer,
		testId = "moments-creation-background-scrim",
	}, {
		CreationFlowView = React.createElement(View, {
			tag = {
				["position-center-center anchor-center-center size-full-full bg-surface-0"] = true,
				["radius-large"] = not FFlagMomentsCreationCompactPanelSquareCorners or formFactor == FormFactor.Wide,
			},
			sizeConstraint = {
				MaxSize = if formFactor ~= FormFactor.Wide then nil elseif flag then vector2 else Vector2.new(600, 700),
			},
			onActivated = noopActivated,
			stateLayer = stateLayer,
			testId = "moments-creation-panel",
		}, {
			VoiceBackControls = if GetFFlagMomentsTTSAudioOverlay and current == CreationFlowState.Voice
				then React.createElement(VoiceBackControls)
				else nil,

			CloseButtonContainer = if GetFFlagMomentsTTSAudioOverlay and current == CreationFlowState.Voice or v > 0
				then nil
				elseif flag then nil
				elseif FFlagMomentsTextOverlayDragToDeleteRefinement and signalState6 then nil
				elseif FFlagMomentsTextOverlayTopNav and current == CreationFlowState.TextOverlay then nil
				else React.createElement(View, {
					padding = {
						top = UDim.new(0, deviceInsets.top + tokens.Padding.Medium),
						right = UDim.new(0, deviceInsets.right + tokens.Padding.Medium),
					},
					tag = "position-top-right anchor-top-right auto-xy",

					ZIndex = if GetFFlagMomentsCreationCloseButtonZIndexFix then 10 else nil,
				}, {
					CloseButton = React.createElement(View, {
						LayoutOrder = 1,
						onActivated = onActivated3,
						tag = "size-1100-1100 padding-medium radius-circle bg-over-media-0",
					}, {
						CloseIcon = React.createElement(Icon, {
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.fromScale(0.5, 0.5),
							name = "icons/navigation/close_small",
							size = Foundation.Enums.IconSize.Small,
							style = tokens.Color.ActionEmphasis.Foreground,
							ZIndex = 2,
						}),
					}),
				}),

			MainViewContainer = React.createElement(View, {
				tag = "size-full",
				ZIndex = if GetFFlagMomentsCreationCloseButtonZIndexFix then 1 else nil,

				onAbsoluteSizeChanged = onAbsoluteSizeChanged,
			}, {
				MainView = React.createElement(View, {
					tag = if FFlagMomentsReframeTool
						then {
							["row align-y-top"] = kind == "Beside",
							["col align-x-center"] = kind ~= "Beside",
						}
						else "col align-x-center",

					Size = descriptionKeyboardInset:map(function(value: number)
						return UDim2.new(1, 0, 1, -(value + v))
					end),
				}, {
					PreviewContainer = React.createElement("CanvasGroup", {
						LayoutOrder = 1,
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = tokens.Color.None.Transparency,
					}, {
						UIFlexItem = React.createElement("UIFlexItem", {
							FlexMode = Enum.UIFlexMode.Custom,
							ShrinkRatio = if selectedCapture then 1 else 2,
						}),

						UICorner = React.createElement("UICorner", {
							CornerRadius = UDim.new(0, tokens.Radius.Large),
						}),

						ClickCapture = React.createElement(View, {
							tag = "size-full",
							onActivated = onActivated,
							stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
							ZIndex = 0,
						}),

						CaptureView = if avatarMoment == nil
							then React.createElement(CaptureView, {
								preview = creationController.preview,
								scaleType = scaleType,
								onAbsoluteSizeChanged = onAbsoluteSizeChanged2,
								onResolutionChanged = onResolutionChanged,
								ttsAudio = creationController.ttsAudio,
							}, previewLayers)
							else nil,

						AvatarMomentView = if avatarMoment ~= nil
							then React.createElement(AvatarMomentContainer, {
								preview = creationController.preview,
								avatarMoment = avatarMoment,
								onAbsoluteSizeChanged = onAbsoluteSizeChanged2,
								onResolutionChanged = onResolutionChanged,
								ttsAudio = creationController.ttsAudio,
							}, previewLayers)
							else nil,

						VoiceTopScrim = if GetFFlagMomentsTTSAudioOverlay and current == CreationFlowState.Voice
							then React.createElement(GradientBackdrop, {
								color3 = tokens.Color.Common.Scrim.Color3,
								rotation = 90,
								size = UDim2.new(1, 0, 0.25, 0),
								zIndex = 2,
							})
							else nil,

						PreviewMediaOverlay = React.createElement(
							View,
							{ tag = "col position-bottom-center anchor-bottom-center size-full-0 auto-y", ZIndex = 5 },
							{
								OtherControls = React.createElement(View, {
									padding = {
										bottom = UDim.new(0, tokens.Padding.Large),
										left = UDim.new(0, math.max(deviceInsets.left, tokens.Padding.Large)),
										right = UDim.new(0, math.max(deviceInsets.right, tokens.Padding.Large)),
									},
									tag = "size-full-0 auto-y",
									LayoutOrder = 1,
								}, {
									MusicIndicator = if music and (current == CreationFlowState.Preview or current == CreationFlowState.Description) and (not FFlagMomentsTextOverlayDragToDeleteRefinement or not signalState6)
										then React.createElement(
											View,
											{ tag = "position-bottom-left anchor-bottom-left auto-xy" },
											{
												MusicChip = React.createElement(MusicChip, {
													musicAssetId = music.assetId,
													onActivated = onActivated2,
													onRemove = onRemove,
												}),
											}
										)
										else nil,
								}),

								PlaybackControls = if selectedCapture and selectedCapture.CaptureType == Enum.CaptureType.Video and (current == CreationFlowState.Gallery or current == CreationFlowState.Preview or GetFFlagMomentsTTSAudioOverlay and current == CreationFlowState.Voice or flag) and (showText or GetFFlagMomentsTTSAudioOverlay and current == CreationFlowState.Voice or flag) and not signalState6
									then React.createElement(PlaybackControls, {
										layoutOrder = 2,
										preview = creationController.preview,
										toggleFitMode = toggleState.toggle,
										isFitMode = toggleState.enabled,

										onSeek = if GetFFlagMomentsTTSAudioOverlay and current == CreationFlowState.Voice
											then function(p: number)
												local ttsAudio = creationController.ttsAudio
												if ttsAudio == nil then
													return
												end
												local timeLength = ttsAudio.getTimeLength(false)
												if timeLength > 0 and p >= 0 and p < timeLength then
													ttsAudio.seek(p)
												end
											end
											else nil,
									})
									else nil,
							}
						),

						EditCTABar = if current == CreationFlowState.Preview
							then React.createElement(EditCTABar, {
								tools = tools,
								onToolSelected = onToolSelected,
								showText = showText,
								zIndex = 4,
								isLoadingMap = if signalState4 then { generateText = true } else nil,

								isDisabledMap = if GetFFlagEnableMomentTextGeneration() and signalState4
									then { text = true }
									else nil,

								onDisabledToolActivated = creationController.onDisabledToolActivated,

								hidden = if FFlagMomentsTextOverlayDragToDeleteRefinement then signalState6 else nil,

								coachmark = if GetFFlagMomentsTTSAudioOverlay and GetFFlagMomentsTTSCoachmark()
									then require(script.Parent.makeVoiceCoachmarkConfig)(
										GetFFlagMomentsTTSAudioOverlay,
										GetFFlagMomentsTTSCoachmark()
									)
									else nil,
							})
							else nil,
					}),

					GalleryView = if current ~= CreationFlowState.Gallery then nil
						elseif captureSource ~= nil then React.createElement(GallerySourceView, {
							captureSource = captureSource,
							layoutOrder = 2,
							onCaptureSelected = onCaptureSelected,
							onNextCallback = onNextCallback,
							selectedCapture = selectedCapture,
						})
						else React.createElement(GalleryView, {
							captures = captures,
							layoutOrder = 2,
							onCaptureSelected = onCaptureSelected,
							onNextCallback = onNextCallback,
							selectedCapture = selectedCapture,
							hasMoreCaptures = false,
							onShowMore = nil,
						}),

					PreviewView = if current == CreationFlowState.Preview
						then React.createElement(PreviewView, {
							layoutOrder = 2,
							onContinueCallback = onContinueCallback,
							onReturnToGalleryCallback = if not props.excludeGallery then callback else nil,
						})
						else nil,

					ActiveStepEditor = callback3("Step"),

					DescriptionView = if current == CreationFlowState.Description
						then React.createElement(DescriptionView, {
							layoutOrder = 2,
							isPublishing = if FFlagMomentsRenderCreatePostStatus then signalState5 else nil,
							onPublish = onPublish,
							onReturnToEditing = onReturnToEditing,
						})
						else nil,
				}),

				MusicView = if FFlagMomentsCreationMusicEditorRedesign
					then React.createElement(DockedEditorContext.Provider, { value = value }, {
						MusicView = callback3("Overlay"),
					})
					else callback3("Overlay"),
			}),
		}),

		Modal = callback2(),
	})

	return React.createElement(CreationMediaProvider, {
		preview = creationController.preview,
		getSelectedCapture = creationController.getSelectedCapture,
	}, children)
end

local function CreationFlowScreen(props)
	local onExit = props.onExit
	local host = props.host
	local captureSource = props.captureSource
	local canDismissCreationFlow = if FFlagMomentsRenderCreatePostStatus then props.canDismissCreationFlow else nil
	local ref
	if FFlagMomentsRenderCreatePostStatus then
		ref = React.useRef(props.onPublishFinished)
		ref.current = props.onPublishFinished
	end

	local host2 = React.useMemo(function()
		if host ~= nil then
			return host
		end
		return {
			exitCreationFlow = onExit,
			canDismissCreationFlow = if FFlagMomentsRenderCreatePostStatus then canDismissCreationFlow else nil,
			onPublishFinished = if FFlagMomentsRenderCreatePostStatus
				then function(flag: boolean, p: string?)
					local current = ref.current
					if current ~= nil then
						if FFlagMomentsAvatarLookPublishErrors and p ~= nil then
							current(flag, p)
						else
							current(flag)
						end
					end
				end
				else nil,

			captureSource = captureSource,
			isTextFiltered = isTextFiltered,
			createMoment = if studio
				then function(_, _, p: string)
					print(`[moments-creation] dev publish (not uploaded): "{p}"`)
				end
				else publishMoment,
		}
	end, {
		host,
		onExit,
		captureSource,
		if FFlagMomentsRenderCreatePostStatus then canDismissCreationFlow else nil,
	})

	return React.createElement(FoundationProvider, { colorMode = ColorMode.Dark }, {
		Root = React.createElement(CreationControllerProvider, {
			host = host2,
			excludeGallery = props.excludeGallery,
			initialAvatarMoment = if FFlagMomentsCreateAvatarPosts then props.initialAvatarMoment else nil,
		}, {
			Content = React.createElement(CreationFlowContent, {
				excludeGallery = props.excludeGallery,
				captureSource = host2.captureSource,
				disableDrafts = host2.disableDrafts,
				disableExperimentExposure = host2.disableExperimentExposure,
			}),
		}),
	})
end

return CreationFlowScreen