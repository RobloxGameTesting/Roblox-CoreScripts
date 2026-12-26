local UserGameSettings = UserSettings():GetService("UserGameSettings")
local GamepadService = game:GetService("GamepadService")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")

local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent
local CenterOnFocusScroll = require(AppBlox.CenterOnFocusScroll)
local FFlagLuaAppMediaGalleryGamepadSupport = require(parent.SharedFlags).FFlagLuaAppMediaGalleryGamepadSupport
local defineFastFlag = game:DefineFastFlag("AnimateScrollViewIgnoreStaleSelection", false)

function AnimateScrollViewToSelectionHelper(scrollingFrame, duration: number, callback, flag: boolean?)
	local connections = {}
	local tween

	if not scrollingFrame then
		return connections
	end

	local y = scrollingFrame.AbsolutePosition.Y
	local y2 = scrollingFrame.AbsoluteWindowSize.Y
	table.insert(
		connections,
		scrollingFrame:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
			y = scrollingFrame.AbsolutePosition.Y
		end)
	)

	table.insert(
		connections,
		scrollingFrame:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(function()
			y2 = scrollingFrame.AbsoluteWindowSize.Y
		end)
	)

	table.insert(
		connections,
		scrollingFrame.SelectionChanged:Connect(function(_, _, instance)
			if not instance or not instance:IsDescendantOf(scrollingFrame) or GamepadService.GamepadCursorEnabled then
				return
			end

			if
				defineFastFlag
				and instance ~= GuiService.SelectedCoreObject
				and instance ~= GuiService.SelectedObject
			then
				return
			end

			if tween then
				tween:Cancel()
				tween = nil
			end

			local y3 = instance.AbsoluteSize.Y
			local y4 = instance.AbsolutePosition.Y
			local canvasPosition = scrollingFrame.CanvasPosition

			local vector2

			if FFlagLuaAppMediaGalleryGamepadSupport and flag then
				local revealOnlyCanvasY = CenterOnFocusScroll.getRevealOnlyCanvasY(
					y4,
					y3,
					canvasPosition,
					y,
					y2
				)
				if revealOnlyCanvasY == nil then
					return
				end
				vector2 = Vector2.new(canvasPosition.X, revealOnlyCanvasY)
			else
				local sum = y2 * 0.5 - y3 * 0.5 + y
				local difference = y4 - sum
				vector2 = Vector2.new(canvasPosition.X, canvasPosition.Y + difference)
			end

			if UserGameSettings.ReducedMotion or callback and callback() then
				scrollingFrame.CanvasPosition = vector2
			else
				tween = TweenService:Create(
					scrollingFrame,
					TweenInfo.new(duration, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
					{ CanvasPosition = vector2 }
				)
				if tween then
					tween:Play()
				end
			end
		end)
	)

	return connections, tween
end

return AnimateScrollViewToSelectionHelper