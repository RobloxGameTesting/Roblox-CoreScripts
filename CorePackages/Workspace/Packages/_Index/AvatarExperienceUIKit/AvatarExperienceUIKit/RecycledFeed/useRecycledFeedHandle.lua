local TweenService = game:GetService("TweenService")

local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent

local React = require(parent.React)
local ViewRecycler = require(parent.ViewRecycler)

local RecycledFeedTypes = require(script.Parent.RecycledFeedTypes)
local getUserSettings = require(script.Parent.Parent.Utils.getUserSettings)

local FFlagViewRecyclerReact084 = require(script.Parent.FFlagViewRecyclerReact084)

local options = {
	animated = true,
	frequency = 5,
	jumpDistance = 2,
}

local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function useRecycledFeedHandle(p, p2, current)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(current)
	ref2.current = current

	local ref3 = React.useRef(nil)

	local ref4 = React.useRef(nil)
	local callback = React.useCallback(function()
		local current = ref4.current
		if current then
			ref4.current = nil
			current:Cancel()

			current:Destroy()
		end
	end, {})

	local ref5 = React.useRef({})
	local callback2 = React.useCallback(function()
		for _, connection in ref5.current do
			connection:Disconnect()
		end
		ref5.current = {}
	end, {})
	local callback3 = React.useCallback(function(current)
		callback()
		callback2()
		ref.current = current
		if current ~= nil then
			ref5.current = {
				current.InputBegan:Connect(function(input)
					if
						input.UserInputType == Enum.UserInputType.Touch
						or input.UserInputType == Enum.UserInputType.MouseWheel
					then
						callback()
					end
				end),
				current.InputChanged:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseWheel then
						callback()
					end
				end),
			}
		end
		local current2 = if current ~= nil then ref2.current else ref3.current
		ref3.current = if current ~= nil then current2 else nil
		if current2 then
			current2(current)
		end
	end, { callback, callback2 })

	React.useLayoutEffect(function()
		local refCurrent = ref3.current
		local current2 = ref.current
		if current2 == nil or refCurrent == current then
			return
		end
		ref3.current = current
		if refCurrent then
			refCurrent(nil)
		end
		if current then
			current(current2)
		end
	end, { current })

	React.useEffect(function()
		return function()
			callback()
			callback2()
		end
	end, { callback, callback2 })

	local scrollToOffset = React.useCallback(function(p3: number, flag: boolean?)
		callback()
		local current = p.current
		local refCurrent = ref.current
		if current == nil then
			return
		end
		if not flag or refCurrent == nil or getUserSettings().ReducedMotion then
			if p3 <= 0 then
				current.scrollToStart()
			else
				current.scrollToOffset(p3)
			end
			return
		end
		if FFlagViewRecyclerReact084 then
			if p3 <= 0 then
				current.scrollToStart(options)
			else
				current.scrollToOffset(p3, options)
			end
			return
		end

		local y = refCurrent.CanvasPosition.Y + p3 - current.getScrollState().scrollOffset
		local tween = TweenService:Create(refCurrent, tweenInfo, {
			CanvasPosition = Vector2.new(refCurrent.CanvasPosition.X, y),
		})
		tween.Completed:Connect(function(playbackState)
			if playbackState ~= Enum.PlaybackState.Completed or ref4.current ~= tween then
				return
			end
			ref4.current = nil
			tween:Destroy()

			local current = p.current
			if current and p3 <= 0 then
				current.scrollToStart()
			elseif current then
				current.scrollToOffset(p3)
			end
		end)
		ref4.current = tween
		tween:Play()
	end, { callback })

	React.useLayoutEffect(function()
		if p2 == nil then
			return nil
		end
		local current = {
			scrollToOffset = scrollToOffset,
			captureScrollAnchorSnapshot = function()
				local current = p.current
				return if current then current.captureScrollAnchorSnapshot() else nil
			end,
			restoreScrollAnchorSnapshot = function(p3): boolean
				callback()
				local current = p.current
				if current == nil then
					return false
				end
				current.restoreScrollAnchorSnapshot(p3)
				return true
			end,
		}
		p2.current = current
		return function()
			if p2.current == current then
				p2.current = nil
			end
		end
	end, { p2, scrollToOffset, callback })

	return callback3
end

return useRecycledFeedHandle