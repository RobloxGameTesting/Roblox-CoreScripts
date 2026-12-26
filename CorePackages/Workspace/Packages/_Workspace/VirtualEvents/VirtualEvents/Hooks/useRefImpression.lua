local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local React = require(VirtualEvents.Parent.React)

local function useRefImpression(p, callback)
	local ref = React.useRef(false)

	local callback2 = React.useCallback(function(guiObject, guiObject2)
		if guiObject.AbsolutePosition.Y <= guiObject2.AbsoluteSize.Y then
			ref.current = true
			callback()
		end
	end, { callback })

	React.useEffect(function()
		if ref.current then
			return
		end

		local current = p.current
		local absolutePositionChangedConnection

		if current then
			local screenGui = current:FindFirstAncestorWhichIsA("ScreenGui")

			if screenGui then
				callback2(current, screenGui)

				absolutePositionChangedConnection = current:GetPropertyChangedSignal("AbsolutePosition")
					:Connect(function()
						if ref.current then
							return
						end

						callback2(current, screenGui)
					end)
			end
		end

		return function()
			if absolutePositionChangedConnection then
				absolutePositionChangedConnection:Disconnect()
			end
		end
	end)
end

return useRefImpression