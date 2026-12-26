local UserInputService = game:GetService("UserInputService")

local MediaGallery = script:FindFirstAncestor("MediaGallery")
local parent = MediaGallery.Parent

local React = require(parent.React)

local MediaGalleryTypes = require(MediaGallery.MediaGalleryTypes)

local function useTouchDragScroll(input, callback)
	React.useEffect(function()
		local touchStarted = false

		local touchStartedConnection = UserInputService.TouchStarted:Connect(function(p)
			local current = input.current
			if current then
				local absolutePosition = current.AbsolutePosition
				local absoluteSize = current.AbsoluteSize

				if
					p.Position.X >= absolutePosition.X
					and p.Position.X <= absolutePosition.X + absoluteSize.X
					and p.Position.Y >= absolutePosition.Y
					and p.Position.Y <= absolutePosition.Y + absoluteSize.Y
				then
					touchStarted = true
				end
			end
		end)

		local touchEndedConnection = UserInputService.TouchEnded:Connect(function()
			touchStarted = false
		end)

		local touchDragConnection = UserInputService.TouchDrag:Connect(function(swipeDirection)
			if touchStarted then
				if swipeDirection == Enum.SwipeDirection.Right then
					callback("Left")
				elseif swipeDirection == Enum.SwipeDirection.Left then
					callback("Right")
				end
			end
		end)

		return function()
			touchStartedConnection:Disconnect()
			touchEndedConnection:Disconnect()
			touchDragConnection:Disconnect()
		end
	end, { callback, input })
end

return useTouchDragScroll