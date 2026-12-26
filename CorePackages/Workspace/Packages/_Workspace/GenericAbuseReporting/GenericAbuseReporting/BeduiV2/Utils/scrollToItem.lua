local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent
local TweenService = game:GetService("TweenService")

local React = require(parent.React)

local function scrollToItem(p, p2)
	if not p or not p.current or not p2 then
		return
	end

	local scrollingFrame = p.current:FindFirstChildWhichIsA("ScrollingFrame", true)
	if not scrollingFrame then
		return
	end

	task.wait()

	local current = p2.current
	if not current then
		return
	end

	local y = current.AbsolutePosition.Y
	local y2 = y + current.AbsoluteSize.Y
	local y3 = scrollingFrame.AbsolutePosition.Y
	local y4 = y3 + scrollingFrame.AbsoluteWindowSize.Y

	if y >= y3 and y2 <= y4 then
		return
	end

	local y5 = y - scrollingFrame.AbsolutePosition.Y + scrollingFrame.CanvasPosition.Y
	local y6 = y2 - scrollingFrame.AbsolutePosition.Y + scrollingFrame.CanvasPosition.Y

	local y7 = scrollingFrame.CanvasPosition.Y
	if y < y3 then
		y7 = y5
	elseif y2 > y4 then
		y7 = y6 - scrollingFrame.AbsoluteWindowSize.Y
	end

	y7 = math.max(0, math.min(y7, scrollingFrame.AbsoluteCanvasSize.Y - scrollingFrame.AbsoluteWindowSize.Y))

	local tweenInfo = TweenInfo.new(
		0.3,
		Enum.EasingStyle.Quad,
		Enum.EasingDirection.Out
	)
	local tween = TweenService:Create(scrollingFrame, tweenInfo, {
		CanvasPosition = Vector2.new(0, y7),
	})
	tween:Play()
end

return scrollToItem