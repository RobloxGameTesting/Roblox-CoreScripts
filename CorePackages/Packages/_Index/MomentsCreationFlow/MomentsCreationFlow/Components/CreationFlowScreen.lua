local MomentsCreationFlow = script:FindFirstAncestor("MomentsCreationFlow")
local parent = MomentsCreationFlow.Parent

local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local Icon = Foundation.Icon
local View = Foundation.View

local CaptureView = require(MomentsCreationFlow.Components.CaptureView)
local DescriptionView = require(MomentsCreationFlow.Components.DescriptionView)
local EditCTABar = require(MomentsCreationFlow.Components.EditCTABar)
local GalleryView = require(MomentsCreationFlow.Components.GalleryView)
local MusicChip = require(MomentsCreationFlow.Components.MusicChip)
local MusicOverlay = require(MomentsCreationFlow.Components.MusicOverlay)
local PlaybackControls = require(MomentsCreationFlow.Components.PlaybackControls)
local PreviewView = require(MomentsCreationFlow.Components.PreviewView)
local TextOverlayDisplay = MomentsCommon.TextOverlayDisplay
local ExitConfirmationDialog = require(MomentsCreationFlow.Components.Dialogs.ExitConfirmationDialog)
local TextFilteredDialog = require(MomentsCreationFlow.Components.Dialogs.TextFilteredDialog)
local TextOverlayEditor = require(MomentsCreationFlow.Components.TextOverlay.TextOverlayEditor)
local TextOverlayView = require(MomentsCreationFlow.Components.TextOverlay.TextOverlayView)
local TrimmingView = require(MomentsCreationFlow.Components.TrimmingView)

local ClearEdits = require(MomentsCreationFlow.Actions.ClearEdits)
local CreationFlowStateUpdated = require(MomentsCreationFlow.Actions.CreationFlowStateUpdated)
local MusicEditUpdated = require(MomentsCreationFlow.Actions.MusicEditUpdated)
local SelectedCaptureUpdated = require(MomentsCreationFlow.Actions.SelectedCaptureUpdated)
local TextOverlayEditsUpdated = require(MomentsCreationFlow.Actions.TextOverlayEditsUpdated)
local TrimEditUpdated = require(MomentsCreationFlow.Actions.TrimEditUpdated)

local useAutoDismissState = require(MomentsCreationFlow.Hooks.useAutoDismissState)
local useCallback = React.useCallback
local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useDispatch = MomentsCommon.Hooks.useDispatch
local useFormFactor = MomentsCommon.Hooks.useFormFactor
local useMemo = React.useMemo
local useRef = React.useRef
local useSelector = MomentsCommon.Hooks.useSelector
local useToggleState = MomentsCommon.Hooks.useToggleState
local useTokens = Foundation.Hooks.useTokens
local useUnifiedPlayback = MomentsCommon.Hooks.useUnifiedPlayback

local CreationFlowContext = require(MomentsCreationFlow.Context.CreationFlowContext)

local getContentFromCapture = require(MomentsCreationFlow.Utils.getContentFromCapture)
local makeMomentMetadata = require(MomentsCreationFlow.Utils.makeMomentMetadata)
local makeRegistrationInfo = require(MomentsCreationFlow.Utils.makeRegistrationInfo)

local CreationFlowState = require(MomentsCreationFlow.Enums.CreationFlowState)
local DialogType = require(MomentsCreationFlow.Enums.DialogType)
local FormFactor = MomentsCommon.Enums.FormFactor

local Constants = require(MomentsCreationFlow.Constants)
local CreationFlowLocalization = require(MomentsCreationFlow.Enums.CreationFlowLocalization)
local EventNames = require(MomentsCreationFlow.Analytics.EventNames)

local v = {
	position = UDim2.fromScale(0.5, 0.5),
	rotation = 0,
	scale = 1,
	text = "",
	textOverlayStyle = {
		font = Enum.Font.BuilderSansMedium,
		fontColor = Color3.new(0, 0, 0),
		fontSize = 16,
		textXAlignment = Enum.TextXAlignment.Center,
	},
	zIndex = 1,
}

return function(p)
	local dispatch = useDispatch()
	local deviceInsets = useDeviceInsets()
	local tokens = useTokens()
	local formFactor = useFormFactor()
	local toggleState = useToggleState(false)
	local showText, onActivated = useAutoDismissState()
	local creationFlow = React.useContext(CreationFlowContext)

	local itemResolution, setItemResolution = React.useState(Vector2.new(0, 0))
	local itemSize, setItemSize = React.useState(Vector2.new(0, 0))
	local state, setState = React.useState({ modalType = nil, modalProps = nil })

	local onAbsoluteSizeChanged = useCallback(function(guiObject)
		setItemSize(guiObject.AbsoluteSize)
	end, {})

	local captures = creationFlow.captures

	local ref = useRef(0)

	local editFlowState = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].CreationFlow.currentState
	end)

	local result = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].CreationFlow.capture
	end)

	local result2 = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].CreationFlow.textOverlayEdits
	end)

	local trim = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].CreationFlow.trimEdit
	end)

	local music = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].CreationFlow.musicEdit
	end)

	local result3 = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].CreationFlow.description
	end)

	local textOverlayEdits, setTextOverlayEdits = React.useState(nil)
	local state2, setState2 = React.useState(nil)
	local state3, setState3 = React.useState(nil)

	local result4 = useMemo(function()
		return state3 or music
	end, { state3, music })

	local result5 = useMemo(function()
		return state2 or trim
	end, { state2, trim })

	local playbackController = useUnifiedPlayback(true, {
		autoplay = true,
		edits = {
			trim = result5,
			music = result4,
		},
		looping = true,
		content = if result then getContentFromCapture(result) else nil,
		captureType = if result then result.CaptureType else nil,
	})

	local onNextCallback = useCallback(function()
		creationFlow.fireEvent(EventNames.EditingFlowNextButtonPressed, {
			editFlowState = editFlowState,
		})
		dispatch(CreationFlowStateUpdated(CreationFlowState.Preview))
		onActivated()
		creationFlow.fireEvent(EventNames.MomentsEditingFlowContinueToEditButtonPressed)
	end, { onActivated, editFlowState })

	local onContinueCallback = useCallback(function()
		creationFlow.fireEvent(EventNames.EditingFlowNextButtonPressed, {
			editFlowState = editFlowState,
		})
		dispatch(CreationFlowStateUpdated(CreationFlowState.Description))
		toggleState.disable()

		creationFlow.fireEvent(EventNames.MomentsEditingFlowContinueToDescriptionButtonPressed)
	end, { editFlowState })

	local callback = useCallback(function(p: string)
		local textFiltered = creationFlow.isTextFiltered(p)
		if textFiltered then
			setState({
				modalType = DialogType.TextFiltered,
				modalProps = {
					onConfirm = function()
						setState(nil)
					end,
				},
			})
		end
		return textFiltered
	end, {})

	local onPublish = useCallback(function()
		if callback(result3) then
			return
		end

		local now = os.clock()
		local elapsed = now - ref.current
		if elapsed < 0.5 then
			return
		end

		ref.current = now

		local v = { trim = trim, music = music, textOverlays = result2 }
		local momentMetadata = makeMomentMetadata(result, result3, v)
		local registrationInfo = makeRegistrationInfo(result, momentMetadata)

		creationFlow.createMoment(result, momentMetadata, registrationInfo)

		if p.excludeGallery then
			dispatch(ClearEdits(CreationFlowState.Preview))
		else
			dispatch(ClearEdits(CreationFlowState.Gallery))
		end

		creationFlow.fireEvent(EventNames.MomentsEditingFlowPublished)

		creationFlow.exitCreationFlow()
	end, {
		result,
		result3,
		music,
		creationFlow,
		result2,
		trim,
		p.excludeGallery,
	})

	local onReturnToEditing = useCallback(function()
		creationFlow.fireEvent(EventNames.EditingFlowReturnButtonPressed, {
			editFlowState = editFlowState,
		})

		dispatch(CreationFlowStateUpdated(CreationFlowState.Preview))
	end, { editFlowState })

	local callback2 = useCallback(function()
		creationFlow.fireEvent(EventNames.EditingFlowReturnButtonPressed, {
			editFlowState = editFlowState,
		})

		local function onExitCreation()
			setState(nil)
			dispatch(ClearEdits(CreationFlowState.Gallery))
			toggleState.disable()
		end

		setState({
			modalType = DialogType.ExitCreationConfirmation,
			modalProps = {
				onCancel = function()
					setState(nil)
				end,
				onConfirm = onExitCreation,
			},
		})
	end, { editFlowState })

	local onTrimDiscard = useCallback(function()
		setState2(nil)
		dispatch(CreationFlowStateUpdated(CreationFlowState.Preview))
		creationFlow.fireEvent(EventNames.EditingFlowTrimBackButtonPressed)
	end, { creationFlow })

	local onTrimSave = useCallback(function()
		dispatch(TrimEditUpdated(state2))
		setState2(nil)
		dispatch(CreationFlowStateUpdated(CreationFlowState.Preview))
		creationFlow.fireEvent(EventNames.EditingFlowTrimDoneButtonPressed)
	end, { state2, creationFlow })

	local onTrimUpdate = useCallback(function(p)
		setState2(p)
	end, {})

	local onMusicDiscard = useCallback(function()
		setState3(nil)
		dispatch(CreationFlowStateUpdated(CreationFlowState.Preview))
		creationFlow.fireEvent(EventNames.EditingFlowMusicBackButtonPressed)
	end, {})

	local onMusicSave = useCallback(function()
		dispatch(MusicEditUpdated(state3))
		setState3(nil)
		dispatch(CreationFlowStateUpdated(CreationFlowState.Preview))
		creationFlow.fireEvent(EventNames.EditingFlowMusicDoneButtonPressed)
	end, { state3 })

	local onMusicUpdate = useCallback(function(p)
		setState3(p)
	end, {})

	local onTextOverlayDiscard = useCallback(function()
		setTextOverlayEdits(nil)
		dispatch(CreationFlowStateUpdated(CreationFlowState.Preview))
		creationFlow.fireEvent(EventNames.EditingFlowTextOverlayBackButtonPressed)
	end, { textOverlayEdits, creationFlow })

	local onTextOverlaySave = useCallback(function()
		local text = textOverlayEdits and textOverlayEdits[1] and textOverlayEdits[1].text
		if text == "" then
			dispatch(TextOverlayEditsUpdated(nil))
		elseif callback(text) then
			return
		else
			dispatch(TextOverlayEditsUpdated(textOverlayEdits))
		end

		dispatch(CreationFlowStateUpdated(CreationFlowState.Preview))
		creationFlow.fireEvent(EventNames.EditingFlowTextOverlayDoneButtonPressed)
		setTextOverlayEdits(nil)
	end, { textOverlayEdits, creationFlow, callback })

	local onTextOverlayUpdated = useCallback(function(p)
		setTextOverlayEdits(p)
	end, {})

	local onTextOverlayDragEnd = useCallback(function(p)
		dispatch(TextOverlayEditsUpdated(p))
	end, {})

	local onTextOverlayActivated = useCallback(function()
		setTextOverlayEdits(result2)
		dispatch(CreationFlowStateUpdated(CreationFlowState.TextOverlay))
	end, { result2 })

	React.useEffect(function()
		if editFlowState == CreationFlowState.TextOverlay then
			setTextOverlayEdits(result2 or { v })
		end
	end, { result2, editFlowState })

	local onActivated2 = useCallback(function()
		dispatch(CreationFlowStateUpdated(CreationFlowState.Music))
		creationFlow.fireEvent(EventNames.EditingFlowMusicButtonPressed)
	end, {})

	local onCaptureSelected = useCallback(function(p)
		dispatch(SelectedCaptureUpdated(p))
		onActivated()
		creationFlow.fireEvent(EventNames.EditingFlowGalleryItemSelected)
	end, { onActivated, creationFlow })

	local onRenderFailed = React.useCallback(function()
		return (React.createElement(View, {
			Size = UDim2.fromScale(1, 1),
			stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
		}, {
			ModeratedText = React.createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				Text = creationFlow.getLocalization(CreationFlowLocalization.PostRemovedTitle),
				TextColor3 = tokens.Color.Extended.White.White_70,
			}),
		}))
	end, {})

	local onActivated3 = useCallback(function()
		local function onExitCreation()
			creationFlow.fireEvent(EventNames.MomentsEditingFlowExited)
			setState(nil)
			if p.excludeGallery then
				dispatch(ClearEdits(CreationFlowState.Preview))
			else
				dispatch(ClearEdits(CreationFlowState.Gallery))
			end
			creationFlow.exitCreationFlow()
		end

		if result then
			setState({
				modalType = DialogType.ExitCreationConfirmation,
				modalProps = {
					onCancel = function()
						setState(nil)
					end,
					onConfirm = onExitCreation,
				},
			})
		else
			onExitCreation()
		end
	end, { result, creationFlow, p.excludeGallery })

	React.useEffect(function()
		creationFlow.setScreenOrientation(Enum.ScreenOrientation.Portrait)

		return function()
			creationFlow.setScreenOrientation(Enum.ScreenOrientation.Sensor)
		end
	end, {})

	React.useEffect(function()
		if
			editFlowState == CreationFlowState.Gallery
			or editFlowState == CreationFlowState.Music
			or editFlowState == CreationFlowState.Description
		then
			toggleState.disable()
		end
	end, { editFlowState })

	local callback3 = React.useCallback(function()
		if not state then
			return nil
		end

		if state.modalType == DialogType.ExitCreationConfirmation then
			return React.createElement(ExitConfirmationDialog, state.modalProps)
		elseif state.modalType == DialogType.TextFiltered then
			return React.createElement(TextFilteredDialog, state.modalProps)
		end
		return nil
	end, { state })

	return React.createElement(View, {
		backgroundStyle = tokens.Color.Common.Scrim,
		tag = "anchor-center-center position-center-center size-full-full",
	}, {
		CreationFlowView = React.createElement(View, {
			tag = "anchor-center-center bg-surface-0 position-center-center radius-large size-full-full",
			sizeConstraint = {
				MaxSize = if formFactor == FormFactor.Wide then Vector2.new(600, 700) else nil,
			},
		}, {
			CloseButtonContainer = React.createElement(
				View,
				{ tag = "auto-xy anchor-top-right position-top-right" },
				{
					Padding = React.createElement("UIPadding", {
						PaddingTop = UDim.new(0, deviceInsets.top + tokens.Padding.Medium),
						PaddingRight = UDim.new(0, deviceInsets.right + tokens.Padding.Medium),
					}),

					CloseButton = React.createElement(View, {
						LayoutOrder = 1,
						onActivated = onActivated3,
						tag = "size-1100-1100 bg-over-media-0 padding-medium radius-circle",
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
				}
			),

			MainViewContainer = React.createElement(
				View,
				{ tag = "size-full" },
				{
					MainView = React.createElement(
						View,
						{ tag = "size-full col align-x-center" },
						{
							PreviewContainer = React.createElement("CanvasGroup", {
								LayoutOrder = 1,
								Size = UDim2.fromScale(1, 1),
								BackgroundTransparency = tokens.Color.None.Transparency,
							}, {
								UIFlexItem = React.createElement("UIFlexItem", {
									FlexMode = Enum.UIFlexMode.Custom,
									ShrinkRatio = if result then 1 else 2,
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

								PreviewMediaOverlay = React.createElement(
									View,
									{
										tag = "auto-y anchor-bottom-center col position-bottom-center size-full-0",
										ZIndex = 5,
									},
									{
										OtherControls = React.createElement(
											View,
											{
												tag = "auto-y padding-x-large padding-bottom-large size-full-0",
												LayoutOrder = 1,
											},
											{
												Padding = React.createElement("UIPadding", {
													PaddingLeft = UDim.new(
														0,
														math.max(deviceInsets.right, tokens.Padding.Large)
													),
													PaddingRight = UDim.new(
														0,
														math.max(deviceInsets.right, tokens.Padding.Large)
													),
												}),

												MusicIndicator = if music and (editFlowState == CreationFlowState.Preview or editFlowState == CreationFlowState.Description)
													then React.createElement(
														View,
														{ tag = "anchor-bottom-left auto-xy position-bottom-left" },
														{
															MusicChip = React.createElement(MusicChip, {
																musicAssetId = music.assetId,
																onActivated = onActivated2,
															}),
														}
													)
													else nil,
											}
										),

										PlaybackControls = if result and result.CaptureType == Enum.CaptureType.Video and showText and (editFlowState == CreationFlowState.Gallery or editFlowState == CreationFlowState.Preview)
											then React.createElement(PlaybackControls, {
												layoutOrder = 2,
												playbackController = playbackController,
												toggleFitMode = toggleState.toggle,
												isFitMode = toggleState.enabled,
											})
											else nil,
									}
								),

								TextOverlayEditor = if editFlowState == CreationFlowState.TextOverlay
									then React.createElement(TextOverlayEditor, {
										layoutOrder = 2,
										onTextOverlayDiscard = onTextOverlayDiscard,
										onTextOverlaySave = onTextOverlaySave,
										onTextOverlayUpdated = onTextOverlayUpdated,
										textOverlayEdits = textOverlayEdits,
									})
									else nil,

								CaptureView = React.createElement(CaptureView, {
									capture = result,
									playbackController = playbackController,
									onAbsoluteSizeChanged = onAbsoluteSizeChanged,
									onRenderFailed = onRenderFailed,
									onResolutionChanged = setItemResolution,
									scaleType = if toggleState.enabled then Enum.ScaleType.Fit else Enum.ScaleType.Crop,
								}, {
									TextOverlayDisplay = React.createElement(TextOverlayDisplay, {
										draggable = editFlowState == CreationFlowState.Preview,
										editable = editFlowState == CreationFlowState.TextOverlay,
										itemResolution = itemResolution,
										itemSize = itemSize,
										scaleType =
											if toggleState.enabled then Enum.ScaleType.Fit else Enum.ScaleType.Crop,
										onTextOverlayActivated = onTextOverlayActivated,
										onTextOverlayDragEnd = onTextOverlayDragEnd,
										textOverlayEdits = result2,
										zIndex = 3,
									}),
								}),

								EditCTABar = if editFlowState == CreationFlowState.Preview
									then React.createElement(EditCTABar, {
										captureType = if result then result.CaptureType else nil,
										showText = showText,
										zIndex = 4,
									})
									else nil,
							}),

							GalleryView = if editFlowState == CreationFlowState.Gallery
								then React.createElement(GalleryView, {
									layoutOrder = 2,
									captures = captures,
									selectedCapture = result,
									onCaptureSelected = onCaptureSelected,
									onNextCallback = onNextCallback,
								})
								else nil,

							PreviewView = if editFlowState == CreationFlowState.Preview
								then React.createElement(PreviewView, {
									layoutOrder = 2,
									onContinueCallback = onContinueCallback,
									onReturnToGalleryCallback = if not p.excludeGallery then callback2 else nil,
								})
								else nil,

							TrimmingView = if editFlowState == CreationFlowState.Trimming
								then React.createElement(TrimmingView, {
									layoutOrder = 2,
									playbackController = playbackController,
									onTrimDiscard = onTrimDiscard,
									onTrimSave = onTrimSave,
									onTrimUpdate = onTrimUpdate,
									selectedCapture = result,
									trimEdit = result5,
								})
								else nil,

							TextOverlayView = if editFlowState == CreationFlowState.TextOverlay
								then React.createElement(TextOverlayView, {
									layoutOrder = 2,
									onTextOverlayDiscard = onTextOverlayDiscard,
									onTextOverlaySave = onTextOverlaySave,
								})
								else nil,

							DescriptionView = if editFlowState == CreationFlowState.Description
								then React.createElement(DescriptionView, {
									layoutOrder = 2,
									onPublish = onPublish,
									onReturnToEditing = onReturnToEditing,
								})
								else nil,
						}
					),

					MusicView = if editFlowState == CreationFlowState.Music
						then React.createElement(View, {
							Size = UDim2.fromScale(1, 1),
							LayoutOrder = 2,
						}, {
							MusicOverlay = React.createElement(MusicOverlay, {
								musicEdit = result4,
								playbackController = playbackController,
								onMusicDiscard = onMusicDiscard,
								onMusicSave = onMusicSave,
								onMusicUpdate = onMusicUpdate,
							}),
						})
						else nil,
				}
			),
		}),

		Modal = callback3(),
	})
end