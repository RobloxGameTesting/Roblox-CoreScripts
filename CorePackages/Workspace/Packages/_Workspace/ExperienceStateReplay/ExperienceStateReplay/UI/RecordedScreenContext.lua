local RecordedScreenContext = {}

function RecordedScreenContext.start(p)
	local viewportSize
	local screenContextReplayingConnection
	local success, result = pcall(function()
		local v = p or game:GetService("ExperienceStateRecordingService")

		if v == nil then
			return
		end
		screenContextReplayingConnection = v.ScreenContextReplaying:Connect(
			function(rect: Rect, vector: Vector2, vector2: Vector2, _: Vector2, _: Vector2, _: Rect, _: number)
				if typeof(rect) ~= "Rect" or typeof(vector) ~= "Vector2" or typeof(vector2) ~= "Vector2" then
					return
				end

				local vector_2 = Vector2.new(rect.Width, rect.Height) - vector - vector2

				viewportSize = if vector_2.X >= 16 and vector_2.Y >= 16 then vector_2 else nil
			end
		)
	end)
	if not success then
		warn("[AIMALIGN] recorded screen context event unavailable: " .. tostring(result))
	end

	local function getViewportSize()
		return viewportSize
	end

	local function reset() -- 1 equivalent call inferred from this helper
		viewportSize = nil
	end

	local function stop()
		if screenContextReplayingConnection ~= nil then
			screenContextReplayingConnection:Disconnect()
			screenContextReplayingConnection = nil
		end
		reset() -- inferred equivalent call
	end

	return {
		getViewportSize = getViewportSize,
		reset = reset,
		stop = stop,
	}
end

return RecordedScreenContext