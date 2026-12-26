local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local ViewRecycler = require(parent.ViewRecycler)

local function distanceFromEnd(scrollingFrame) -- 2 equivalent calls inferred from this helper
	return scrollingFrame.AbsoluteCanvasSize.Y - scrollingFrame.AbsoluteWindowSize.Y - scrollingFrame.CanvasPosition.Y
end

local function useKeepEndOnResize(p, p2)
	React.useEffect(function()
		if p == nil then
			return nil
		end
		local instance = p
		local lastY = instance.AbsoluteWindowSize.Y
		local flag = distanceFromEnd(instance) <= 1 -- inferred equivalent call
		local thread

		local canvasPositionChangedConnection = instance:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			if instance.AbsoluteWindowSize.Y ~= lastY or thread ~= nil then
				return
			end
			flag = distanceFromEnd(instance) <= 1 -- inferred equivalent call
		end)
		local absoluteWindowSizeChangedConnection = instance:GetPropertyChangedSignal("AbsoluteWindowSize")
			:Connect(function()
				local y = instance.AbsoluteWindowSize.Y
				if y == lastY then
					return
				end
				lastY = y
				if not flag or thread ~= nil then
					return
				end
				thread = task.defer(function()
					thread = nil
					local current = p2.current
					if current ~= nil then
						current.scrollToEnd()
					end
				end)
			end)
		return function()
			canvasPositionChangedConnection:Disconnect()
			absoluteWindowSizeChangedConnection:Disconnect()
			if thread ~= nil then
				task.cancel(thread)
			end
		end
	end, { p, p2 })
end

return useKeepEndOnResize