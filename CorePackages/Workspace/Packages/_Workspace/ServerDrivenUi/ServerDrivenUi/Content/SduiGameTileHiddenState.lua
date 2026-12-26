local GuiService = game:GetService("GuiService")

local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local Display = require(parent.Display)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local Responsive = require(parent.Responsive)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local View = Foundation.View
local getSduiComponentWrapper = SduiCoreSystem.getSduiComponentWrapper
local useFocusGuiObject = ReactFocusNavigation.useFocusGuiObject

local FFlagLuaAppNotInterestedTileFeedbackButton = require(parent.SharedFlags).FFlagLuaAppNotInterestedTileFeedbackButton
local FFlagLuaAppNotInterestedMobileSnackbar = require(parent.SharedFlags).FFlagLuaAppNotInterestedMobileSnackbar

local function SduiGameTileHiddenState(props)
	local ref = React.useRef(nil)
	local focusGuiObject = useFocusGuiObject()
	local signalState
	if FFlagLuaAppNotInterestedMobileSnackbar then
		local computed = React.useMemo(function()
			return Signals.createComputed(function(p)
				local viewportSize = Display.GetDisplayStore(p).getViewportSize(p)
				local preferredInputType = Responsive.GetInputModeStore(p).getPreferredInputType(p)
				return Responsive.getIsCompactTouch(viewportSize, preferredInputType)
			end)
		end, {})

		signalState = SignalsReact.useSignalState(computed)
	end

	local onActivated = React.useCallback(function()
		if not props.onUndoActivated then
			return
		end

		local flag = GuiService.SelectedCoreObject == ref.current

		props.onUndoActivated()

		if flag then
			task.defer(function()
				local current = if props.parentRef then props.parentRef.current else nil
				if current then
					focusGuiObject(current)
				end
			end)
		end
	end, { focusGuiObject, props.onUndoActivated, props.parentRef })

	local undoButton
	if props.undoButtonComponent and props.onUndoActivated then
		undoButton = React.createElement(getSduiComponentWrapper(props.undoButtonComponent), {
			componentConfig = props.undoButtonComponent,
			debugName = "SduiGameTileHiddenState.UndoButton",
			extraLocalProps = {
				buttonRef = ref,
				onActivated = onActivated,
				testId = "--sdui-game-tile-undo",
			},
			sduiContext = props.sduiContext,
		})
	end

	local element
	if
		FFlagLuaAppNotInterestedTileFeedbackButton
		and props.canGiveFeedback
		and props.feedbackButtonComponent
		and props.onFeedbackActivated
	then
		element = React.createElement(getSduiComponentWrapper(props.feedbackButtonComponent), {
			componentConfig = props.feedbackButtonComponent,
			debugName = "SduiGameTileHiddenState.GiveFeedbackButton",
			extraLocalProps = {
				onActivated = props.onFeedbackActivated,
				testId = "--sdui-game-tile-give-feedback",
			},
			sduiContext = props.sduiContext,
		})
	end

	return React.createElement(View, {
		tag = props.containerTag
			or "col align-x-center align-y-center gap-small size-full padding-medium radius-medium bg-surface-100",
	}, {
		Message = if FFlagLuaAppNotInterestedMobileSnackbar and signalState then nil else props.messageComponent,
		UndoButton = undoButton,
		GiveFeedbackButton = if FFlagLuaAppNotInterestedTileFeedbackButton then element else nil,
	})
end

return React.memo(SduiGameTileHiddenState)