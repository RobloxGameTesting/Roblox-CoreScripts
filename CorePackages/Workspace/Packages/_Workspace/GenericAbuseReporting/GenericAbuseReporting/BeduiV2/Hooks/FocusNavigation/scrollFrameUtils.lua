local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local gamepadUtils = require(parent.InputUi).Gamepad.GamepadUtils

local function getScrollableAncestor(scrollingFrame) -- 1 equivalent call inferred from this helper
	if scrollingFrame == nil then
		return nil
	elseif scrollingFrame:IsA("ScrollingFrame") then
		return scrollingFrame
	end
	return scrollingFrame:FindFirstAncestorWhichIsA("ScrollingFrame")
end

local function canScrollVertically(scrollingFrame): boolean -- 1 equivalent call inferred from this helper
	if not scrollingFrame.ScrollingEnabled then
		return false
	end

	return scrollingFrame.AbsoluteCanvasSize.Y > scrollingFrame.AbsoluteWindowSize.Y
end

local function clampCanvasY(scrollingFrame, value: number): number -- 1 equivalent call inferred from this helper
	local dy = scrollingFrame.AbsoluteCanvasSize.Y - scrollingFrame.AbsoluteWindowSize.Y
	return math.clamp(value, 0, math.max(0, dy))
end

local function scrollByIncrement(scrollingFrame, y: number)
	if scrollingFrame == nil then
		return
	end

	local dy = scrollingFrame.AbsoluteCanvasSize.Y - scrollingFrame.AbsoluteWindowSize.Y

	if y > 0 and scrollingFrame.CanvasPosition.Y >= dy - 350 then
		scrollingFrame.CanvasPosition = Vector2.new(0, dy)
	elseif y < 0 and scrollingFrame.CanvasPosition.Y <= 350 then
		scrollingFrame.CanvasPosition = Vector2.new(0, 0)
	else
		scrollingFrame.CanvasPosition += Vector2.new(0, y)
	end
end

local function scrollByAnalogInput(scrollingFrame, p, p2: number)
	if scrollingFrame == nil or not canScrollVertically(scrollingFrame) then -- inferred equivalent call
		return
	end

	local vector2 = Vector2.new(p.Position.X, p.Position.Y)
	local stickByDeadzone = gamepadUtils.normalizeStickByDeadzone(vector2)
	if stickByDeadzone.Y == 0 then
		return
	end

	local y = scrollingFrame.CanvasPosition.Y
	local y2 = clampCanvasY(scrollingFrame, y + p2 * -stickByDeadzone.Y * 1000) -- inferred equivalent call
	scrollingFrame.CanvasPosition = Vector2.new(scrollingFrame.CanvasPosition.X, y2)
end

local function isInsideContainer(instance, ancestor): boolean -- 1 equivalent call inferred from this helper
	if instance == nil or ancestor == nil then
		return false
	end

	return instance == ancestor or instance:IsDescendantOf(ancestor)
end

local function resolveScrollTarget(p, ancestor)
	if ancestor == nil then
		return nil
	elseif not isInsideContainer(p, ancestor) then -- inferred equivalent call
		return nil
	end
	local scrollableAncestor = getScrollableAncestor(p) -- inferred equivalent call
	if scrollableAncestor == nil then
		return nil
	end

	if scrollableAncestor == ancestor or scrollableAncestor:IsDescendantOf(ancestor) then
		return scrollableAncestor
	end

	return nil
end

return {
	getScrollableAncestor = getScrollableAncestor,
	canScrollVertically = canScrollVertically,
	clampCanvasY = clampCanvasY,
	scrollByIncrement = scrollByIncrement,
	scrollByAnalogInput = scrollByAnalogInput,
	isInsideContainer = isInsideContainer,
	resolveScrollTarget = resolveScrollTarget,
	SCROLL_INCREMENT = 300,
	STICK_MAX_SPEED = 1000,
}