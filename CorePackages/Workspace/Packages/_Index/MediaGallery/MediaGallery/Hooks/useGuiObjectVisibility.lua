local RunService = game:GetService("RunService")

local MediaGallery = script:FindFirstAncestor("MediaGallery")
local parent = MediaGallery.Parent

local React = require(parent.React)
local VideoUtils = require(parent.VideoUtils)
local getIsInstanceVisible = VideoUtils.getIsInstanceVisible

local MediaGalleryConstants = require(MediaGallery.MediaGalleryConstants)
local VIDEO_VISIBLE_PERCENT = MediaGalleryConstants.VIDEO_VISIBLE_PERCENT
local VISIBILITY_SCAN_DEBOUNCE_SEC = MediaGalleryConstants.VISIBILITY_SCAN_DEBOUNCE_SEC

local function useGuiObjectVisibility(p, flag: boolean, callback, callback2)
	local ref = React.useRef(nil)

	React.useEffect(function()
		if not flag or not p.current then
			return nil
		end

		local current = p.current

		local connections = {}
		local thread
		local lastTime = 0

		local function getViewportBounds() -- 1 equivalent call inferred from this helper
			local currentCamera = workspace.CurrentCamera
			if not currentCamera then
				return nil
			end
			return { min = Vector2.new(0, 0), max = currentCamera.ViewportSize }
		end

		local function isVisible() -- 4 equivalent calls inferred from this helper
			local viewportBounds = getViewportBounds() -- inferred equivalent call
			if not viewportBounds then
				return false
			end
			return getIsInstanceVisible(current, viewportBounds, VIDEO_VISIBLE_PERCENT)
		end

		local fn

		local function disconnectRenderStep() -- 2 equivalent calls inferred from this helper
			if ref.current then
				ref.current:Disconnect()
				ref.current = nil
				if callback2 then
					callback2()
				end
			end
		end

		local function disconnectLayoutSignals()
			for _, connection in connections do
				connection:Disconnect()
			end
			connections = {}
			if thread then
				task.cancel(thread)
				thread = nil
			end
		end

		local function fn2()
			if ref.current then
				return
			end

			disconnectLayoutSignals()

			ref.current = RunService.RenderStepped:Connect(function(dt)
				if isVisible() then -- inferred equivalent call
					if callback then
						callback(dt)
					end
				else
					disconnectRenderStep() -- inferred equivalent call

					fn()
				end
			end)
		end

		fn = function()
			if #connections > 0 then
				return
			end

			local function onLayoutChange()
				if thread then
					return
				end
				local timeLeft = math.max(0, lastTime + VISIBILITY_SCAN_DEBOUNCE_SEC - tick())
				if timeLeft > 0 then
					thread = task.delay(timeLeft, function()
						thread = nil
						lastTime = tick()
						if isVisible() then -- inferred equivalent call
							fn2()
						end
					end)
				else
					lastTime = tick()
					if isVisible() then -- inferred equivalent call
						fn2()
					end
				end
			end

			connections = {
				current:GetPropertyChangedSignal("AbsolutePosition"):Connect(onLayoutChange),
				current:GetPropertyChangedSignal("AbsoluteSize"):Connect(onLayoutChange),
			}
		end

		if isVisible() then -- inferred equivalent call
			fn2()
		else
			fn()
		end

		return function()
			disconnectLayoutSignals()
			disconnectRenderStep() -- inferred equivalent call
		end
	end, { flag, p, callback, callback2 })
end

return useGuiObjectVisibility