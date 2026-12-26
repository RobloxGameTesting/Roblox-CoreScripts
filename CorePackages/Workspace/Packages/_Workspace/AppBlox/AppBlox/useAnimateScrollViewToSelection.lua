local UserGameSettings = UserSettings():GetService("UserGameSettings")
local TweenService = game:GetService("TweenService")
local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent
local React = require(parent.React)
local GamepadService = game:GetService("GamepadService")

local SharedFlags = require(parent.SharedFlags)
local FFlagUseAnimateScrollViewToSelectionHelper = SharedFlags.FFlagUseAnimateScrollViewToSelectionHelper
local FFlagLuaAppMediaGalleryGamepadSupport = SharedFlags.FFlagLuaAppMediaGalleryGamepadSupport
local AnimateScrollViewToSelectionHelper = require(AppBlox.AnimateScrollViewToSelectionHelper)

local function useAnimateScrollViewToSelection(p, duration: number, flag: boolean?)
	if FFlagUseAnimateScrollViewToSelectionHelper then
		React.useEffect(
			function()
				local v
				local connections = {}
				if p then
					connections, v = AnimateScrollViewToSelectionHelper(
						p.current,
						duration,
						nil,
						if FFlagLuaAppMediaGalleryGamepadSupport then flag else nil
					)
				end

				return function()
					for _, connection in connections do
						connection:Disconnect()
					end
					if v then
						v:Cancel()
					end
				end
			end,
			{
				p,
				duration,
				if FFlagLuaAppMediaGalleryGamepadSupport then flag else nil,
			}
		)
	else
		React.useEffect(function()
			local connections = {}
			local tween

			if p and p.current ~= nil then
				local current = p.current
				local y = current.AbsolutePosition.Y
				local y2 = current.AbsoluteWindowSize.Y
				table.insert(
					connections,
					current:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
						y = current.AbsolutePosition.Y
					end)
				)

				table.insert(
					connections,
					current:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(function()
						y2 = current.AbsoluteWindowSize.Y
					end)
				)

				table.insert(
					connections,
					current.SelectionChanged:Connect(function(_, _, instance)
						if
							instance == nil
							or not instance:IsDescendantOf(current)
							or GamepadService.GamepadCursorEnabled
						then
							return
						end

						if tween then
							tween:Cancel()
							tween = nil
						end

						local y3 = instance.AbsoluteSize.Y
						local y4 = instance.AbsolutePosition.Y

						local sum = y2 * 0.5 - y3 * 0.5 + y
						local difference = y4 - sum
						local canvasPosition = current.CanvasPosition
						local vector2 = Vector2.new(canvasPosition.X, canvasPosition.Y + difference)

						if UserGameSettings.ReducedMotion then
							current.CanvasPosition = vector2
						else
							tween = TweenService:Create(
								current,
								TweenInfo.new(duration, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
								{ CanvasPosition = vector2 }
							)
							if tween then
								tween:Play()
							end
						end
					end)
				)
			end

			return function()
				for _, connection in connections do
					connection:Disconnect()
				end
				if tween then
					tween:Cancel()
				end
			end
		end, { p, duration })
	end
end

return useAnimateScrollViewToSelection