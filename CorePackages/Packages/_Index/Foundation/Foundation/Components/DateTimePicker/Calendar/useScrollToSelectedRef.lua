local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Dropdown = require(Foundation.Components.Dropdown)

local function useScrollToSelectedRef(list, id: number)
	local ref = React.useRef(nil)
	local callback = React.useCallback(function()
		if ref.current then
			for _, connection in ref.current do
				connection:Disconnect()
			end
			ref.current = nil
		end
	end, {})

	local callback2 = React.useCallback(function(scrollingFrame)
		callback()
		if not scrollingFrame then
			return
		end

		local function scrollToSelected(): boolean
			local len = #list
			local y = scrollingFrame.AbsoluteCanvasSize.Y
			local y2 = scrollingFrame.AbsoluteWindowSize.Y
			if len == 0 or y2 <= 0 or y2 >= y then
				return false
			end
			local ratio = y / len
			local v = 0
			for i, item in list do
				if item.id == id then
					v = i - 1
					break
				end
			end
			local value = v * ratio - y2 / 2 + ratio / 2
			scrollingFrame.CanvasPosition = Vector2.new(0, math.clamp(value, 0, y - y2))
			return true
		end

		if not scrollToSelected() then
			local function onSizeChanged()
				if scrollToSelected() then
					callback()
				end
			end
			ref.current = {
				scrollingFrame:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(onSizeChanged),
				scrollingFrame:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(onSizeChanged),
			}
		end
	end, { list, id, callback })

	React.useEffect(function()
		return callback
	end, { callback })

	return callback2
end

return useScrollToSelectedRef