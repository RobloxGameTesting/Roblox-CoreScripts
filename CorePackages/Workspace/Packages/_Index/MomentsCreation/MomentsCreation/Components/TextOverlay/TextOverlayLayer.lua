local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Dash = require(parent.Dash)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local GuiService = game:GetService("GuiService")
local TextService = game:GetService("TextService")

local uiDragDetectorFixEventPositionEnabled = game:GetEngineFeature("UIDragDetectorFixEventPositionEnabled")

local Button = Foundation.Button
local View = Foundation.View

local useAnimatedBinding = ReactOtter.useAnimatedBinding
local useBinding = React.useBinding
local useCallback = React.useCallback
local useEffect = React.useEffect
local useMemo = React.useMemo
local useRef = React.useRef
local useSignalState = SignalsReact.useSignalState
local useTokens = Foundation.Hooks.useTokens
local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useIsMultiTouchActive = MomentsCommon.Hooks.useIsMultiTouchActive

local OverlayDisplay = MomentsCommon.Components.OverlayDisplay
local TextOverlay = MomentsCommon.Components.TextOverlay
local TextOverlayDisplay = MomentsCommon.Components.TextOverlayDisplay
local getScale = MomentsCommon.Utils.getScale

local GetFFlagMomentsStickerButton = MomentsCommon.Flags.GetFFlagMomentsStickerButton
local GetFFlagEnableMomentTextGeneration = MomentsCommon.Flags.GetFFlagEnableMomentTextGeneration
local FFlagMomentsTextOverlayV2Redesign = MomentsCommon.Flags.FFlagMomentsTextOverlayV2Redesign
local EventNames = MomentsCommon.Analytics.EventNames
local fireAnalyticsEvent = require(MomentsCreation.Analytics.fireAnalyticsEvent)
local makeCreationEventFields = require(MomentsCreation.Analytics.makeCreationEventFields)

local CreationFlowState = require(MomentsCreation.Enums.CreationFlowState)
local Constants = require(MomentsCreation.Constants)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)
local MomentsTypes = require(parent.MomentsTypes)
local TextOverlayTrashZone = require(MomentsCreation.Components.TextOverlay.TextOverlayTrashZone)
local useOnScreenKeyboardHeight = require(MomentsCreation.Hooks.useOnScreenKeyboardHeight)
local useOnScreenKeyboardTop = require(MomentsCreation.Hooks.useOnScreenKeyboardTop)
local useCreationFlowStrings = require(MomentsCreation.Hooks.useCreationFlowStrings)
local GetFFlagMomentsGenerateTextInTextOverlay = require(MomentsCreation.Flags.GetFFlagMomentsGenerateTextInTextOverlay)
local makeDefaultTextOverlayEdit = require(MomentsCreation.Utils.makeDefaultTextOverlayEdit)
local makeTextOverlayEditsForEditor = require(MomentsCreation.Utils.makeTextOverlayEditsForEditor)
local fitTextOverlayFontSize = require(MomentsCreation.Utils.fitTextOverlayFontSize)
local computeEditorChipLayout = require(MomentsCreation.Utils.computeEditorChipLayout)
local isPointOverTrashTarget = require(MomentsCreation.Utils.isPointOverTrashTarget)
local playDragToDeleteHaptic = require(MomentsCreation.Utils.playDragToDeleteHaptic)
local FFlagMomentsTextOverlayChipGrowAboveKeyboard = MomentsCommon.Flags.FFlagMomentsTextOverlayChipGrowAboveKeyboard

local FFlagMomentsTextOverlayToolbarWhileTyping = require(MomentsCreation.Flags.FFlagMomentsTextOverlayToolbarWhileTyping)
local FFlagMomentsTextOverlayEdgeClipFix = MomentsCommon.Flags.FFlagMomentsTextOverlayEdgeClipFix
local FFlagMomentsTextOverlayChipGrowWidth = require(MomentsCreation.Flags.FFlagMomentsTextOverlayChipGrowWidth)
local FFlagMomentsTextOverlayNativeTextFit = require(MomentsCreation.Flags.FFlagMomentsTextOverlayNativeTextFit)
local FFlagMomentsTextOverlayModalTextFix = require(MomentsCreation.Flags.FFlagMomentsTextOverlayModalTextFix)

local FFlagMomentsTextOverlayDragToDeleteRefinement = require(MomentsCreation.Flags.FFlagMomentsTextOverlayDragToDeleteRefinement)
local FFlagMomentsTextOverlayTopNav = require(MomentsCreation.Flags.FFlagMomentsTextOverlayTopNav)
local VerticalFontSizeSlider = require(MomentsCreation.Components.TextOverlay.VerticalFontSizeSlider)
local TextOverlayToolbar = require(MomentsCreation.Components.TextOverlay.TextOverlayToolbar)
local EditorTopNav = require(MomentsCreation.Components.EditorTopNav)

local options = {
	dampingRatio = 0.85,
	frequency = 12,
}

local numberSequence = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(1, 0.2),
})

local function resolveKeyboardTop(keyboardTop: number?, p: number, p2: number): number -- 2 equivalent calls inferred from this helper
	return keyboardTop or p - p2
end

local v = FFlagMomentsTextOverlayV2Redesign
	and FFlagMomentsTextOverlayChipGrowAboveKeyboard
	and FFlagMomentsTextOverlayToolbarWhileTyping

local function useToolbarWhileTyping(p, ref)
	local state = 0
	local callback
	local onScreenKeyboardTop

	if
		FFlagMomentsTextOverlayV2Redesign
		and FFlagMomentsTextOverlayChipGrowAboveKeyboard
		and FFlagMomentsTextOverlayToolbarWhileTyping
	then
		onScreenKeyboardTop = useOnScreenKeyboardTop()
		local setState
		state, setState = React.useState(0)
		callback = useCallback(function(guiObject)
			setState(guiObject.AbsoluteSize.Y)
		end, {})

		local textOverlayStyle = if p ~= nil then p.textOverlayStyle else nil
		local current = if textOverlayStyle ~= nil
			then `{tostring(textOverlayStyle.font)}|{tostring(textOverlayStyle.fontColor)}|{tostring(textOverlayStyle.textXAlignment)}`
			else nil

		local ref2 = useRef(current)
		useEffect(function()
			local refCurrent = ref2.current
			ref2.current = current
			if refCurrent == nil or current == nil or refCurrent == current then
				return
			end
			local current2 = ref.current
			if current2 ~= nil and current2:IsFocused() then
				current2:ReleaseFocus()
			end
		end, { current })
	end

	return state, callback, onScreenKeyboardTop
end

local function GenerateTextButton(props)
	local controller = props.controller
	local tokens = useTokens()
	local creationFlowStrings = useCreationFlowStrings()
	local isLoading = useSignalState(controller.getIsGenerating)

	local onActivated = useCallback(function()
		controller.beginTool("generateText")
	end, { controller })

	return React.createElement(View, {
		tag = "position-bottom-right anchor-bottom-right auto-xy",
		ZIndex = 10,
		padding = {
			bottom = UDim.new(0, tokens.Padding.Large),
			right = UDim.new(0, tokens.Padding.Large),
		},
	}, {
		Button = React.createElement(Button, {
			fillBehavior = Foundation.Enums.FillBehavior.Fit,
			icon = BuilderIcons.Icon.TagSparkle,
			text = creationFlowStrings.GenerateTextCta,
			variant = Foundation.Enums.ButtonVariant.Emphasis,
			onActivated = onActivated,
			isLoading = isLoading,
			size = Foundation.Enums.InputSize.Medium,
		}),
	})
end

local function TextOverlayLayer(props)
	local controller = props.controller

	local signalState = useSignalState(controller.getStep)
	local itemSize = useSignalState(props.ctx.getItemSize)
	local itemResolution = useSignalState(props.ctx.getItemResolution)
	local signalState2 = useSignalState(controller.getComposedEdits)
	local textOverlays = signalState2.textOverlays
	local scale = getScale(itemSize, itemResolution, Enum.ScaleType.Crop)

	local computed = useMemo(function()
		return Signals.createComputed(function(p)
			local activeSession = controller.getActiveSession(p)
			return if activeSession ~= nil then activeSession.getDraft(p) else nil
		end)
	end, { controller })
	local signalState3 = useSignalState(computed)

	local isTextOverlay = signalState == CreationFlowState.TextOverlay
	local v2 = signalState3 and signalState3[1]

	local ref = useRef(nil)
	local ref2 = useRef(nil)
	local state, setState = useBinding(UDim2.fromOffset(0, 0))
	local keyboardHeight = useOnScreenKeyboardHeight()

	local toolbarWhileTyping, onAbsoluteSizeChanged, keyboardTop = useToolbarWhileTyping(v2, ref)

	local signalState4
	if FFlagMomentsTextOverlayModalTextFix then
		signalState4 = useSignalState(controller.getActiveModal)
	end
	local v3 = FFlagMomentsTextOverlayModalTextFix and signalState4 ~= nil

	local scale2
	if FFlagMomentsTextOverlayModalTextFix then
		if FFlagMomentsTextOverlayV2Redesign and scale > 0 then
			scale2 = 1 / scale
		else
			scale2 = 1
		end
	end

	local fontSize = if FFlagMomentsTextOverlayV2Redesign then useMemo(function()
			if v2 == nil then
				return Constants.TextOverlay.DefaultFontSize
			end
			local fontSize = v2.textOverlayStyle.fontSize
			if keyboardHeight > 0 then
				return Constants.TextOverlay.DefaultFontSize
			end

			local v = math.min(300, itemSize.X * 0.9)

			if FFlagMomentsTextOverlayEdgeClipFix then
				local x = TextService:GetTextSize(
					" ",
					fontSize,
					v2.textOverlayStyle.font,
					Vector2.new(1_000_000, 1_000_000)
				).X
				local sum = math.ceil(fontSize * 0.08) + math.ceil(x) * 2
				v = math.min(
					276 - sum,
					itemSize.X * 0.9
				)
			end

			local v4 = itemSize.Y * 0.8
			return fitTextOverlayFontSize(
				v2.text,
				v2.textOverlayStyle.font,
				fontSize,
				v,
				v4,
				Constants.TextOverlay.MinFontSize
			)
		end, { v2, keyboardHeight, itemSize })
		elseif v2 ~= nil
		then v2.textOverlayStyle.fontSize
		else Constants.TextOverlay.DefaultFontSize

	local onActivated = useCallback(function()
		if ref.current then
			ref.current:CaptureFocus()
		end
	end, {})

	local callback = useCallback(function()
		if ref.current then
			ref.current:ReleaseFocus()
		end
	end, {})

	local onTextChanged = useCallback(function(guiObject)
		local activeSession = controller.getActiveSession(false)
		if activeSession == nil then
			return
		end
		local draft = activeSession.getDraft(false)
		local v = draft and draft[1]
		if v == nil then
			return
		end

		local result = utf8.len(guiObject.Text)
		if result ~= nil and result >= 100 then
			local result2 = utf8.offset(guiObject.Text, 101)
			if GetFFlagMomentsStickerButton() then
				if result2 then
					guiObject.Text = string.sub(guiObject.Text, 1, result2 - 1)
				end
			else
				guiObject.Text = string.sub(guiObject.Text, 1, result2 - 1)
			end
		end

		activeSession.update({ Dash.joinDeep(v, { text = guiObject.Text }) })
	end, { controller })

	local callback2 = useCallback(function()
		if GetFFlagEnableMomentTextGeneration() and controller.getIsGenerating(false) then
			controller.onDisabledToolActivated("text")
			return
		end
		controller.beginTool("text")
	end, { controller })

	local callback3 = useCallback(function(p)
		controller.updateCommittedEdit("text", p)
	end, { controller })

	local callback4, callback5
	local ref3
	if FFlagMomentsTextOverlayV2Redesign then
		local ref4 = useRef(false)
		local ref5 = useRef(false)
		ref3 = useRef(false)

		callback4 = useCallback(function(scale: number)
			local textOverlays = controller.getComposedEdits(false).textOverlays
			local textOverlay = textOverlays and textOverlays[1]
			if textOverlay == nil then
				return
			end
			controller.updateCommittedEdit("text", { Dash.joinDeep(textOverlay, { scale = scale }) })

			if not ref4.current then
				ref4.current = true
				fireAnalyticsEvent(
					EventNames.EditingFlowTextOverlayRescaleUsed,
					makeCreationEventFields.makeTextOverlayEventFields()
				)
			end
		end, { controller })

		callback5 = useCallback(function(rotation: number)
			local textOverlays = controller.getComposedEdits(false).textOverlays
			local textOverlay = textOverlays and textOverlays[1]
			if textOverlay == nil then
				return
			end
			controller.updateCommittedEdit("text", { Dash.joinDeep(textOverlay, { rotation = rotation }) })

			if not ref5.current then
				ref5.current = true
				fireAnalyticsEvent(
					EventNames.EditingFlowTextOverlayRotateUsed,
					makeCreationEventFields.makeTextOverlayEventFields()
				)
			end
		end, { controller })
	end

	local deviceInsets
	if FFlagMomentsTextOverlayV2Redesign then
		deviceInsets = useDeviceInsets()
	end

	local tokens
	local onBack
	local onSave
	if FFlagMomentsTextOverlayTopNav then
		tokens = useTokens()
		onBack = useCallback(function()
			controller.discardActiveTool()
		end, { controller })
		onSave = useCallback(function()
			controller.commitActiveTool()
		end, { controller })
	end
	local ref4 = useRef(nil)

	local ref5
	local ref6
	local textOverlayDragHereToDelete
	if FFlagMomentsTextOverlayDragToDeleteRefinement then
		ref5 = useRef(nil)
		ref6 = useRef(nil)
		textOverlayDragHereToDelete = useCreationFlowStrings().TextOverlayDragHereToDelete
	end
	local ref7 = useRef(false)

	local visible, setVisible = useBinding(false)
	local highlightScale, fn = useAnimatedBinding(1)
	local animatedBinding, fn2 = useAnimatedBinding(1)

	local isMultiTouchActive = false
	if FFlagMomentsTextOverlayV2Redesign then
		isMultiTouchActive = useIsMultiTouchActive(signalState == CreationFlowState.Preview)
	end

	local callback6 = useCallback(function(vector2: Vector2)
		local current = ref4.current
		if current == nil then
			return false
		end

		local vector2_2 = Vector2.zero
		local v = 0
		if FFlagMomentsTextOverlayV2Redesign and not uiDragDetectorFixEventPositionEnabled and deviceInsets ~= nil then
			local guiInset = GuiService:GetGuiInset()
			vector2_2 = guiInset + Vector2.new(deviceInsets.left, deviceInsets.top)
		end
		if FFlagMomentsTextOverlayV2Redesign then
			v = 24
		end

		if FFlagMomentsTextOverlayV2Redesign and FFlagMomentsTextOverlayDragToDeleteRefinement then
			local current2 = if ref5 then ref5.current else nil
			if current2 == nil or ref6 == nil then
				return false
			end
			local difference = vector2 - vector2_2
			local radius = current2.AbsoluteSize.X / 2
			local center = current2.AbsolutePosition + current2.AbsoluteSize / 2

			if not ref7.current and math.abs(highlightScale:getValue() - 1) < 0.01 then
				ref6.current = { center = center, radius = radius }
			end
			local refCurrent = ref6.current
				or { center = center, radius = radius / math.max(highlightScale:getValue(), 1) }

			if ref7.current then
				return (difference - refCurrent.center).Magnitude <= refCurrent.radius * 1.15 + 8
					or (difference - center).Magnitude <= radius + 8
			end
			return (difference - refCurrent.center).Magnitude <= refCurrent.radius
		end

		return isPointOverTrashTarget(vector2, vector2_2, current.AbsolutePosition, current.AbsoluteSize, v)
	end, { deviceInsets, highlightScale })

	local callback7 = useCallback(function()
		if not FFlagMomentsTextOverlayV2Redesign then
			return
		end
		if props.ctx.setIsOverlayDragging then
			props.ctx.setIsOverlayDragging(true)
		end
		ref7.current = false
		fn(ReactOtter.instant(1))
		fn2(ReactOtter.instant(1))
		setVisible(true)

		if not ref3.current then
			ref3.current = true
			fireAnalyticsEvent(
				EventNames.EditingFlowTextOverlayRepositionUsed,
				makeCreationEventFields.makeTextOverlayEventFields()
			)
		end
	end, { props.ctx, fn, fn2, setVisible })

	local callback8 = useCallback(function(vector2: Vector2)
		if not FFlagMomentsTextOverlayV2Redesign then
			return
		end
		local current = callback6(vector2)
		if current == ref7.current then
			return
		end
		ref7.current = current
		if FFlagMomentsTextOverlayDragToDeleteRefinement and current then
			playDragToDeleteHaptic()
		end

		fn((ReactOtter.spring(if current then 1.15 else 1, options)))
		fn2((ReactOtter.spring(if current then 0.45 else 1, options)))
	end, { callback6, fn, fn2 })

	local callback9 = useCallback(
		function(p)
			if not FFlagMomentsTextOverlayV2Redesign then
				callback3(p)
				return
			end
			if props.ctx.setIsOverlayDragging then
				props.ctx.setIsOverlayDragging(false)
			end
			local current = ref7.current
			ref7.current = false
			setVisible(false)
			fn(ReactOtter.instant(1))

			if current then
				fireAnalyticsEvent(
					EventNames.EditingFlowTextOverlayDeletedViaTrash,
					makeCreationEventFields.makeTextOverlayEventFields()
				)
				controller.updateCommittedEdit("text", nil)
				return
			end

			fn2(ReactOtter.instant(1))

			callback3(p)
		end,
		{
			props.ctx,
			controller,
			callback3,
			setVisible,
			fn,
			fn2,
		}
	)

	useEffect(function()
		if not FFlagMomentsTextOverlayV2Redesign then
			return
		end
		if textOverlays == nil or #textOverlays == 0 then
			fn2(ReactOtter.instant(1))
		end
	end, { textOverlays })

	if FFlagMomentsTextOverlayV2Redesign then
		useEffect(
			function()
				if not FFlagMomentsTextOverlayV2Redesign or not isMultiTouchActive then
					return
				end
				ref7.current = false
				setVisible(false)
				fn(ReactOtter.instant(1))
				fn2(ReactOtter.instant(1))
				if props.ctx.setIsOverlayDragging then
					props.ctx.setIsOverlayDragging(false)
				end
			end,
			{
				isMultiTouchActive,
				props.ctx,
				setVisible,
				fn,
				fn2,
			}
		)
	end

	useEffect(function()
		if not isTextOverlay then
			return
		end
		local activeSession = controller.getActiveSession(false)
		if activeSession == nil or activeSession.getDraft(false) ~= nil then
			return
		end
		activeSession.update(makeTextOverlayEditsForEditor(textOverlays, makeDefaultTextOverlayEdit(), scale))
	end, { isTextOverlay, textOverlays, controller, scale })

	local ref8 = useRef(false)
	useEffect(function()
		if not isTextOverlay then
			ref8.current = false
			if ref.current then
				ref.current:ReleaseFocus()
			end
			return
		end
		if ref8.current or ref.current == nil or v2 == nil then
			return
		end
		onActivated()
		ref8.current = true
	end, { isTextOverlay, v2, onActivated })

	if FFlagMomentsTextOverlayModalTextFix then
		local ref9 = useRef(false)
		useEffect(function()
			local current = ref.current
			if v3 then
				if current ~= nil and current:IsFocused() then
					ref9.current = true
					current:ReleaseFocus()
				end
			elseif ref9.current then
				ref9.current = false
				if isTextOverlay then
					onActivated()
				end
			end
		end, { v3, isTextOverlay, onActivated })
	end

	useEffect(function()
		if not isTextOverlay or v2 == nil then
			return
		end

		if FFlagMomentsTextOverlayV2Redesign and FFlagMomentsTextOverlayChipGrowAboveKeyboard then
			return
		end

		if keyboardHeight == 0 then
			setState(UDim2.fromOffset(0, 0))
			return
		end

		local textOverlayStyle = v2.textOverlayStyle

		local textSize = TextService:GetTextSize(
			"W",
			fontSize,
			textOverlayStyle.font,
			Vector2.new(itemSize.X, itemSize.Y)
		)
		setState(
			UDim2.fromOffset(
				math.min(textSize.X * 30, itemSize.X / 2),
				math.min(textSize.Y * 5, itemSize.Y / 2)
			)
		)
	end, { isTextOverlay, v2, fontSize, keyboardHeight, itemSize })

	local flag = not FFlagMomentsTextOverlayV2Redesign or keyboardHeight == 0

	if isTextOverlay then
		if v2 == nil then
			return nil
		end

		local size
		local position = UDim2.fromScale(0.5, 0.5)
		local fontSize2 = fontSize

		local v4 = FFlagMomentsTextOverlayV2Redesign
			and FFlagMomentsTextOverlayChipGrowAboveKeyboard
			and keyboardHeight > 0

		local keyboardTop2
		if v4 then
			local currentCamera = workspace.CurrentCamera
			local y = if currentCamera then currentCamera.ViewportSize.Y else itemSize.Y
			local y2 = if ref2.current then ref2.current.AbsolutePosition.Y else 0
			keyboardTop2 = resolveKeyboardTop(nil, resolveKeyboardTop(keyboardTop, y, keyboardHeight), y2) -- inferred equivalent call
			local editorChipLayout = computeEditorChipLayout({
				text = v2.text,
				font = v2.textOverlayStyle.font,
				itemWidth = itemSize.X,
				maxChipWidth = 300,
				viewportHeight = y,
				keyboardHeight = keyboardHeight,
				keyboardTop = keyboardTop,
				layerTopY = y2,
				keyboardGap = if v and toolbarWhileTyping > 0 then toolbarWhileTyping + 16 + 12 else 48,

				topMargin = if FFlagMomentsTextOverlayTopNav
					then y2 + deviceInsets.top + tokens.Padding.Medium + tokens.Size.Size_1000
					else 48,
				chipPadding = 12,

				growWidthWithText = FFlagMomentsTextOverlayChipGrowWidth,
				overhangFraction = 0.08,
				nativeTextFit = FFlagMomentsTextOverlayNativeTextFit,
			})
			fontSize2 = editorChipLayout.fontSize
			size = editorChipLayout.size
			position = editorChipLayout.position
		end

		return React.createElement(View, {
			onActivated = if FFlagMomentsTextOverlayV2Redesign and FFlagMomentsTextOverlayChipGrowAboveKeyboard
				then callback
				else nil,

			ref = ref2,
			stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
			tag = "size-full bg-over-media-0",
			ZIndex = props.zIndex or 1,
		}, {
			TextOverlay = React.createElement(TextOverlay, {
				additionalScale = if FFlagMomentsTextOverlayV2Redesign then scale else nil,
				editable = true,

				fitToContent = keyboardHeight == 0,
				onActivated = onActivated,
				size = if v4 then size else state,
				textOverlayEdit = Dash.joinDeep(v2, {
					position = position,
					rotation = 0,
					scale = scale2,
					textOverlayStyle = { fontSize = fontSize2 },
				}),
				onTextChanged = onTextChanged,
				textBoxRef = ref,
				textVisible = if v3 then false else nil,
			}),

			GenerateText = if GetFFlagMomentsGenerateTextInTextOverlay() and controller.getCanGenerateText(false)
				then React.createElement(GenerateTextButton, { controller = controller })
				else nil,

			VerticalFontSizeSlider = if FFlagMomentsTextOverlayV2Redesign and flag
				then React.createElement(VerticalFontSizeSlider, {
					controller = controller,
					mediaHeight = itemSize.Y,
				})
				else nil,

			BottomScrim = if FFlagMomentsTextOverlayV2Redesign
				then React.createElement(View, {
					ZIndex = 5,
					tag = "position-bottom-center anchor-bottom-center",
					Size = UDim2.new(1, 0, 0, 200),
					backgroundStyle = { Color3 = Color3.new(0, 0, 0) },
				}, {
					UIGradient = React.createElement("UIGradient", {
						Rotation = 90,
						Transparency = numberSequence,
					}),
				})
				else nil,

			TopNav = if FFlagMomentsTextOverlayTopNav
				then React.createElement(EditorTopNav, {
					onBack = onBack,
					onSave = onSave,
					backTestId = "--moments-creation-view-textoverlay-back",
					saveTestId = "--moments-creation-button-textoverlay-save",
					zIndex = 5,
				})
				else nil,

			TextOverlayToolbar = if v then React.createElement(View, {
					Size = if keyboardTop2 ~= nil then UDim2.new(1, 0, 0, keyboardTop2 - 16) else UDim2.fromScale(1, 1),
					tag = "position-top-left anchor-top-left",
					ZIndex = 10,
				}, {
					Toolbar = React.createElement(TextOverlayToolbar, {
						controller = controller,
						isKeyboardVisible = false,
						onAbsoluteSizeChanged = onAbsoluteSizeChanged,
					}),
				})
				elseif FFlagMomentsTextOverlayV2Redesign then React.createElement(TextOverlayToolbar, {
					controller = controller,
					isKeyboardVisible = keyboardHeight > 0,
				})
				else nil,
		})
	end

	if textOverlays == nil or #textOverlays == 0 then
		return nil
	end

	local isPreview = signalState == CreationFlowState.Preview

	local draggable = isPreview and not isMultiTouchActive
	local v4 = FFlagMomentsTextOverlayV2Redesign and isPreview

	local selected = FFlagMomentsTextOverlayV2Redesign and isPreview
	local v5 = FFlagMomentsTextOverlayV2Redesign and FFlagMomentsTextOverlayDragToDeleteRefinement
	local overlay
	if GetFFlagMomentsStickerButton() then
		overlay = React.createElement(OverlayDisplay, {
			clampToBoundsEnabled = not v5,
			unboundedDragEnabled = if v5 then true else nil,
			draggable = draggable,
			editable = false,
			itemResolution = itemResolution,
			itemSize = itemSize,
			scaleType = Enum.ScaleType.Crop,
			onOverlayActivated = if isPreview then callback2 else nil,
			onOverlayDragBegin = if isPreview then callback7 else nil,
			onOverlayDragContinue = if v4 then callback8 else nil,
			onOverlayDragEnd = if isPreview then callback9 else nil,
			onOverlayRotationChanged = if selected then callback5 else nil,
			onOverlayScaleChanged = if selected then callback4 else nil,
			overlayEdits = textOverlays,
			overlayComponent = TextOverlay,
			selected = selected,
			visualScale = if v4 then animatedBinding else nil,
			zIndex = props.zIndex,
		})
	else
		overlay = React.createElement(TextOverlayDisplay, {
			clampToBoundsEnabled = not v5,
			unboundedDragEnabled = if v5 then true else nil,
			draggable = draggable,
			editable = false,
			itemResolution = itemResolution,
			itemSize = itemSize,
			scaleType = Enum.ScaleType.Crop,
			onTextOverlayActivated = if isPreview then callback2 else nil,
			onTextOverlayDragBegin = if isPreview then callback7 else nil,
			onTextOverlayDragContinue = if v4 then callback8 else nil,
			onTextOverlayDragEnd = if isPreview then callback9 else nil,
			onTextOverlayRotationChanged = if selected then callback5 else nil,
			onTextOverlayScaleChanged = if selected then callback4 else nil,
			selected = selected,
			textOverlayEdits = textOverlays,
			visualScale = if v4 then animatedBinding else nil,
			zIndex = props.zIndex,
		})
	end

	if not v4 then
		return overlay
	end

	return React.createElement(View, {
		tag = "size-full",
		ZIndex = props.zIndex or 1,
	}, {
		Overlay = overlay,
		TrashZone = React.createElement(TextOverlayTrashZone, {
			circleRef = ref5,
			highlightScale = highlightScale,
			label = textOverlayDragHereToDelete,
			ref = ref4,
			visible = visible,
			ZIndex = (props.zIndex or 1) + 10,
		}),
	})
end

return TextOverlayLayer