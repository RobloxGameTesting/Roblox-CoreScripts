local parent = script:FindFirstAncestor("RobloxAppHooks").Parent
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local userScrollInput = require(script.Parent.userScrollInput)

local FFlagFriendsDeepLinkScrollToCandidates = require(parent.SharedFlags).FFlagFriendsDeepLinkScrollToCandidates

local v = {
	dampingRatio = 1,
	frequency = 3,
}

local function calculateTargetScrollOffset(scrollingFrame, guiObject, scrollingDirection, p: number, p2: number): number -- 2 equivalent calls inferred from this helper
	local v
	if scrollingDirection == Enum.ScrollingDirection.X then
		v = scrollingFrame.CanvasPosition.X + (guiObject.AbsolutePosition.X - scrollingFrame.AbsolutePosition.X)
	else
		v = scrollingFrame.CanvasPosition.Y + (guiObject.AbsolutePosition.Y - scrollingFrame.AbsolutePosition.Y)
	end

	if v < p2 then
		return 0
	end

	return math.max(v - p, 0)
end

local function useAnimatedScrollToSelection(scrollingDirection, value: number?, value2: number?, p)
	local v2 = value or 0
	local v3 = value2 or 0
	local v4 = p or v
	local ref = if FFlagFriendsDeepLinkScrollToCandidates then React.useRef(nil) else nil

	local fn = if FFlagFriendsDeepLinkScrollToCandidates
		then React.useCallback(function()
			if ref.current then
				ref.current()
			end
		end, {})
		else nil

	local animatedBinding, fn2 = ReactOtter.useAnimatedBinding(0, fn)
	if FFlagFriendsDeepLinkScrollToCandidates then
		React.useEffect(function()
			return fn
		end, { fn })
	end

	local callback = React.useCallback(
		function(ancestor, flag: boolean, _, instance)
			if flag then
				return
			end
			if instance and instance:IsDescendantOf(ancestor) then
				local targetScrollOffset = calculateTargetScrollOffset(ancestor, instance, scrollingDirection, v2, v3) -- inferred equivalent call

				fn2(ReactOtter.spring(targetScrollOffset, v4))
			end
		end,
		{ v2, scrollingDirection, v3, v4 }
	)

	local v5 = if FFlagFriendsDeepLinkScrollToCandidates
		then React.useCallback(
			function(scrollingFrame, guiObject, p)
				local function getAxis(vector: Vector2): number -- 4 equivalent calls inferred from this helper
					return if scrollingDirection == Enum.ScrollingDirection.X then vector.X else vector.Y
				end

				local targetScrollOffset = calculateTargetScrollOffset( -- inferred equivalent call
					scrollingFrame,
					guiObject,
					scrollingDirection,
					v2,
					v3
				)

				local axisDifference = getAxis(scrollingFrame.AbsoluteCanvasSize) -- inferred equivalent call
					- getAxis(scrollingFrame.AbsoluteWindowSize) -- inferred equivalent call
				local clampedTargetScrollOffset = math.clamp(targetScrollOffset, 0, math.max(axisDifference, 0))

				fn()

				if math.abs(animatedBinding:getValue() - getAxis(scrollingFrame.CanvasPosition)) > 1 then -- inferred equivalent call
					fn2(ReactOtter.instant(clampedTargetScrollOffset))
					return
				end
				fn2(ReactOtter.spring(clampedTargetScrollOffset, p or v4))

				local function interrupt() -- 2 equivalent calls inferred from this helper
					fn()
					fn2(ReactOtter.instant(getAxis(scrollingFrame.CanvasPosition))) -- inferred equivalent call
				end
				local UserInputService = game:GetService("UserInputService")
				local connections = {
					UserInputService.InputBegan:Connect(function(input)
						if userScrollInput.isUserInput(input) then
							interrupt() -- inferred equivalent call
						end
					end),
					UserInputService.InputChanged:Connect(function(input)
						if userScrollInput.isUserScroll(input) then
							interrupt() -- inferred equivalent call
						end
					end),
				}
				function ref.current()
					ref.current = nil
					for _, connection in connections do
						connection:Disconnect()
					end
				end
			end,
			{
				v2,
				scrollingDirection,
				v3,
				v4,
				animatedBinding,
				fn,
			}
		)
		else nil

	local result = React.useMemo(function()
		return animatedBinding:map(function(y: number): Vector2
			if scrollingDirection == Enum.ScrollingDirection.X then
				return Vector2.new(y, 0)
			end
			return Vector2.new(0, y)
		end)
	end, { scrollingDirection })

	return result, callback, v5
end

return useAnimatedScrollToSelection