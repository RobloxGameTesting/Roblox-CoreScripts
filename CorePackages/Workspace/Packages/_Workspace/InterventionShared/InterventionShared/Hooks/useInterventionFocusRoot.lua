local InterventionShared = script:FindFirstAncestor("InterventionShared")
local parent = InterventionShared.Parent

local React = require(parent.React)
local useMemo = React.useMemo

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local InputHandlers = require(parent.InputHandlers)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local useFocusedGuiObject = ReactFocusNavigation.useFocusedGuiObject
local useFocusRoot = FocusNavigationUtils.useFocusRoot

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
	if scrollableAncestor ~= nil then
		local dy = scrollableAncestor.AbsoluteCanvasSize.Y - scrollableAncestor.AbsoluteWindowSize.Y

		if y > 0 and scrollableAncestor.CanvasPosition.Y >= dy - 350 then
			scrollableAncestor.CanvasPosition = Vector2.new(0, dy)
		elseif y < 0 and scrollableAncestor.CanvasPosition.Y <= 350 then
			scrollableAncestor.CanvasPosition = Vector2.new(0, 0)
		else
			scrollableAncestor.CanvasPosition += Vector2.new(0, y)
		end
	end
end

local function useInterventionFocusRoot(p)
	local scrollableAncestor = getScrollableAncestor(useFocusedGuiObject()) -- inferred equivalent call

	local eventHandlers = useMemo(function()
		local dict = {
			[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onPress(function(object)
					object:cancel()
				end),
			},
		}

		if scrollableAncestor then
			dict[FocusNavigationEventNameEnum.ScrollDown] = {
				handler = InputHandlers.onRelease(function(_)
					scrollTo(scrollableAncestor, 300) -- inferred equivalent call
				end),
			}
			dict[FocusNavigationEventNameEnum.ScrollUp] = {
				handler = InputHandlers.onRelease(function(_)
					scrollTo(scrollableAncestor, -300) -- inferred equivalent call
				end),
			}
		end

		return dict
	end, { scrollableAncestor })

	return useFocusRoot({
		surfaceIdentifier = p.surfaceIdentifier,
		isAutoFocusRoot = p.isAutoFocusRoot == nil or p.isAutoFocusRoot,
		eventMap = eventMap,
		eventHandlers = eventHandlers,
	})
end

return useInterventionFocusRoot