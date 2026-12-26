local parent = script:FindFirstAncestor("GamePlayButton").Parent
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local Foundation = require(parent.Foundation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local PopForcePickerModel = require(script.Parent.PopForcePickerModel)
local PopForcePickerStore = require(script.Parent.PopForcePickerStore)
local PopForcePickerView = require(script.Parent.PopForcePickerView)

local NavigateBack = FocusNavigationUtils.FocusNavigationEventNameEnum.NavigateBack
local eventMap = {
	[Enum.KeyCode.ButtonB] = NavigateBack,
	[Enum.KeyCode.Escape] = NavigateBack,
}

local function PopForcePicker(props)
	local store = React.useMemo(function()
		return props.store
			or (if props.getService then PopForcePickerStore.createStore(props.getService) else PopForcePickerStore.getStore(false))
	end, { props.store, props.getService })
	local forcedPop = SignalsReact.useSignalState(store.getSelection)
	local signalState = SignalsReact.useSignalState(store.getSupported)
	local ref = React.useRef(nil)
	local isOpen, setIsOpen = React.useState(false)
	local showAll, setShowAll = React.useState(false)
	local state, setState = React.useState({})
	local errorText, setErrorText = React.useState(nil)
	local tokens = Foundation.Hooks.useTokens()
	local overlay = Foundation.Hooks.useOverlay()
	local state2, setState2 = React.useState(Vector2.new(1024, 768))
	local state3, setState3 = React.useState(0)
	local onCanvasSizeChanged = React.useCallback(function(scrollingFrame)
		setState3(scrollingFrame.AbsoluteCanvasSize.Y)
	end, {})
	React.useLayoutEffect(function()
		if not overlay or not isOpen then
			return nil
		end
		local function updateSize() -- 1 equivalent call inferred from this helper
			setState2(overlay.AbsoluteSize)
		end
		updateSize() -- inferred equivalent call
		local absoluteSizeChangedConnection = overlay:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateSize)
		return function()
			absoluteSizeChangedConnection:Disconnect()
		end
	end, { overlay, isOpen })

	React.useEffect(function()
		store.refresh()
	end, { store })

	local onClose = React.useCallback(function()
		setIsOpen(false)
	end, {})
	local eventHandlers = React.useMemo(function()
		return {
			[NavigateBack] = {
				phase = "Bubble",
				handler = InputHandlers.onRelease(function(object)
					onClose()
					object:cancel()
				end),
			},
		}
	end, { onClose })
	local focusRef = FocusNavigationUtils.useFocusRoot({
		surfaceIdentifier = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum.ContextualMenu,
		isFocusable = isOpen and signalState,
		isAutoFocusRoot = true,
		eventMap = eventMap,
		eventHandlers = eventHandlers,
	})

	local onToggleMenu = React.useCallback(function()
		if isOpen then
			onClose()
		else
			store.refresh()

			setState(store.getSnapshot() or {})
			setShowAll(false)
			setErrorText(nil)
			setIsOpen(true)
		end
	end, { isOpen, onClose, store })

	local onSelect = React.useCallback(function(p: string)
		if store.select(p) then
			onClose()
		else
			setErrorText("Could not save this location. Try again.")
		end
	end, { store, onClose })
	local onToggleShowAll = React.useCallback(function()
		setShowAll(function(flag)
			return not flag
		end)
	end, {})

	local roster = React.useMemo(function()
		return PopForcePickerModel.buildRoster(state, forcedPop)
	end, { state, forcedPop })
	local visibleRoster = PopForcePickerModel.getVisibleRoster(roster, forcedPop, showAll)

	if not signalState then
		return nil
	end
	return React.createElement(PopForcePickerView, {
		LayoutOrder = props.LayoutOrder,
		compact = props.compact,
		forcedPop = forcedPop,
		rows = visibleRoster,
		hasMore = #roster > 5,
		showAll = showAll,
		isOpen = isOpen,
		errorText = errorText,
		tokens = tokens,
		anchorRef = ref,
		menuSize = Vector2.new(
			math.min(tokens.Size.Size_1200 * 7, math.max(1, state2.X - tokens.Margin.Medium * 2)),
			math.min(state3, math.max(1, state2.Y - tokens.Margin.Medium * 2))
		),
		onCanvasSizeChanged = onCanvasSizeChanged,
		focusRef = focusRef,
		onToggleMenu = onToggleMenu,
		onClose = onClose,
		onSelect = onSelect,
		onToggleShowAll = onToggleShowAll,
	})
end

return React.memo(PopForcePicker)