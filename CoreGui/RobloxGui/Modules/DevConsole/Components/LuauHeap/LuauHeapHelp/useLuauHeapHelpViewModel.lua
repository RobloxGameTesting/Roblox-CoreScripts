local CorePackages = game:GetService("CorePackages")
local ContextActionService = game:GetService("ContextActionService")
local Packages = CorePackages.Packages
local React = require(Packages.React)
local Foundation = require(Packages.Foundation)
local ReactFocusNavigation = require(Packages.ReactFocusNavigation)
local FocusNavigationUtils = require(CorePackages.Workspace.Packages.FocusNavigationUtils)
local InputHandlers = require(Packages.InputHandlers)

local LuauHeapHelpView = require(script.Parent.LuauHeapHelpView)

local NavigateBack = FocusNavigationUtils.FocusNavigationEventNameEnum.NavigateBack
local eventMap = {
	[Enum.KeyCode.Escape] = NavigateBack,
	[Enum.KeyCode.ButtonB] = NavigateBack,
}

local function useLuauHeapHelpViewModel(data)
	local state, setState = React.useState(false)
	local ref = React.useRef(nil)
	local tokens = Foundation.Hooks.useTokens()
	local lastInputMode = FocusNavigationUtils.useLastInputMode()
	local focusGuiObject = ReactFocusNavigation.useFocusGuiObject()

	local onClose = React.useCallback(function()
		setState(false)
	end, {})

	local ref2 = React.useRef(false)
	React.useEffect(function()
		if ref2.current and not state and lastInputMode == "Focus" and ref.current then
			focusGuiObject(ref.current)
		end
		ref2.current = state
	end, { state, lastInputMode, focusGuiObject })

	local onToggle = React.useCallback(function()
		setState(function(flag)
			return not flag
		end)
	end, {})

	local eventHandlers = React.useMemo(function()
		return {
			[NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					onClose()
					object:cancel()
				end),
			},
		}
	end, { onClose })

	local focusRoot = FocusNavigationUtils.useFocusRoot({
		surfaceIdentifier = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum.PopUp,
		isAutoFocusRoot = true,
		isFocusable = state,
		shouldRestoreFocus = false,
		eventMap = eventMap,
		eventHandlers = eventHandlers,
	})

	local defaultFocusBehavior, focusRef = ReactFocusNavigation.useDefaultFocusBehavior(focusRoot)
	local state2, setState2 = React.useState(nil)
	local scrollRef = React.useCallback(function(p)
		if type(defaultFocusBehavior) == "function" then
			defaultFocusBehavior(p)
		end
		setState2(p)
	end, { defaultFocusBehavior })

	React.useEffect(function()
		if state and lastInputMode == "Focus" and state2 then
			focusGuiObject(state2)
		end
	end, { state, lastInputMode, state2, focusGuiObject })

	React.useEffect(function()
		if not state then
			return
		end

		ContextActionService:BindCoreActionAtPriority(
			"LuauHeapHelpBack",
			function(_, userInputState)
				if userInputState == Enum.UserInputState.End then
					onClose()
				end
				return Enum.ContextActionResult.Sink
			end,
			false,
			Enum.ContextActionPriority.High.Value,
			Enum.KeyCode.Escape,
			Enum.KeyCode.ButtonB
		)
		return function()
			ContextActionService:UnbindCoreAction("LuauHeapHelpBack")
		end
	end, { state, onClose })

	local width = math.min(tokens.Size.Size_2400 * 4, data.viewportSize.X)
	local x = math.max(1, width - tokens.Padding.Medium * 2)
	local bodySmall = tokens.Typography.BodySmall
	local textSize = Foundation.Hooks.useTextSize(data.text, bodySmall, Vector2.new(x, math.huge))
	local v = if textSize then math.ceil(textSize.Y * bodySmall.LineHeight) else bodySmall.FontSize
	local labelSmall = tokens.Typography.LabelSmall
	local textSize2 = Foundation.Hooks.useTextSize(
		data.title,
		labelSmall,
		Vector2.new(math.max(1, x - tokens.Size.Size_600 - tokens.Gap.Small), math.huge)
	)
	local max = math.max(
		tokens.Size.Size_600,
		if textSize2 then math.ceil(textSize2.Y * labelSmall.LineHeight) else labelSmall.FontSize
	)

	return {
		title = data.title,
		text = data.text,
		isOpen = state,
		onToggle = onToggle,
		onClose = onClose,
		anchorRef = ref,
		focusRef = focusRef,
		scrollRef = scrollRef,
		showClose = lastInputMode ~= "Focus",
		width = width,
		contentHeight = v,
		textHeight = math.min(v, math.max(0, data.viewportSize.Y - tokens.Padding.Medium * 2 - max - tokens.Gap.Small)),
	}
end

return useLuauHeapHelpViewModel