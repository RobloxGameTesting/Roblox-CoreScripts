local OnPlatformSurveys = script:FindFirstAncestor("OnPlatformSurveys")
local parent = OnPlatformSurveys.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local defineFastFlag = game:DefineFastFlag("InlineSurveyFocusRoot", false)

local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useAppFocusRoot = FocusNavigationUtils.useAppFocusRoot
local useFocusRoot = FocusNavigationUtils.useFocusRoot
local useDefaultFocusBehavior = ReactFocusNavigation.useDefaultFocusBehavior
local useFocusedGuiObject = ReactFocusNavigation.useFocusedGuiObject

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.PageUp] = FocusNavigationEventNameEnum.ScrollUp,
	[Enum.KeyCode.LeftBracket] = FocusNavigationEventNameEnum.ScrollUp,
	[Enum.KeyCode.PageDown] = FocusNavigationEventNameEnum.ScrollDown,
	[Enum.KeyCode.RightBracket] = FocusNavigationEventNameEnum.ScrollDown,
}

local function getScrollableAncestor(scrollingFrame) -- 1 equivalent call inferred from this helper
	if scrollingFrame == nil then
		return nil
	elseif scrollingFrame:IsA("ScrollingFrame") then
		return scrollingFrame
	end
	return scrollingFrame:FindFirstAncestorWhichIsA("ScrollingFrame")
end

local function scrollTo(scrollableAncestor, y: number) -- 2 equivalent calls inferred from this helper
	local dy = scrollableAncestor.AbsoluteCanvasSize.Y - scrollableAncestor.AbsoluteWindowSize.Y

	if y > 0 and scrollableAncestor.CanvasPosition.Y >= dy - 350 then
		scrollableAncestor.CanvasPosition = Vector2.new(0, dy)
	elseif y < 0 and scrollableAncestor.CanvasPosition.Y <= 350 then
		scrollableAncestor.CanvasPosition = Vector2.new(0, 0)
	else
		scrollableAncestor.CanvasPosition += Vector2.new(0, y)
	end
end

local function mergeRefs(focusRoot, defaultFocusBehavior) -- 1 equivalent call inferred from this helper
	return function(current)
		if type(focusRoot) == "function" then
			focusRoot(current)
		elseif focusRoot ~= nil then
			focusRoot.current = current
		end

		if type(defaultFocusBehavior) == "function" then
			defaultFocusBehavior(current)
		elseif defaultFocusBehavior ~= nil then
			defaultFocusBehavior.current = current
		end
	end
end

local function useSurveyFocusRefs(surfaceIdentifier, callback)
	local defaultFocusBehavior = useDefaultFocusBehavior()

	local focusRoot

	if defineFastFlag then
		local focusedGuiObject = useFocusedGuiObject()
		local scrollableAncestor = getScrollableAncestor(focusedGuiObject) -- inferred equivalent call

		local eventHandlers = React.useMemo(function()
			local dict = {
				[FocusNavigationEventNameEnum.NavigateBack] = {
					handler = InputHandlers.onRelease(callback),
				},
			}

			if scrollableAncestor then
				dict[FocusNavigationEventNameEnum.ScrollUp] = {
					handler = InputHandlers.onRelease(function()
						scrollTo(scrollableAncestor, -300) -- inferred equivalent call
					end),
				}
				dict[FocusNavigationEventNameEnum.ScrollDown] = {
					handler = InputHandlers.onRelease(function()
						scrollTo(scrollableAncestor, 300) -- inferred equivalent call
					end),
				}
			end

			return dict
		end, { scrollableAncestor, callback })

		focusRoot = useFocusRoot({
			surfaceIdentifier = surfaceIdentifier,
			eventHandlers = eventHandlers,
			eventMap = eventMap,
			isAutoFocusRoot = true,
		})
	else
		focusRoot = useAppFocusRoot({
			surfaceIdentifier = surfaceIdentifier,
			customEventHandlers = {
				[FocusNavigationEventNameEnum.NavigateBack] = {
					handler = InputHandlers.onRelease(callback),
				},
			},
			isAutoFocusRoot = true,
		})
	end

	return React.useMemo(function()
		return mergeRefs(focusRoot, defaultFocusBehavior) -- inferred equivalent call
	end, { focusRoot, defaultFocusBehavior })
end

return useSurveyFocusRefs