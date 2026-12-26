local GameDetail = script:FindFirstAncestor("GameDetail")
local parent = GameDetail.Parent

local RunService = game:GetService("RunService")
local TelemetryService = game:GetService("TelemetryService")

local React = require(parent.React)
local Logger = require(parent.Loggers).Logger

local throttlingPercentage = game:DefineFastInt("ExperienceDetailsMotionJitterHundredthsPercent", 0)

local v = {
	eventName = "ExperienceDetailsMotionJitterPercent",
	backends = { "RobloxTelemetryStat" },
	throttlingPercentage = throttlingPercentage,
	lastUpdated = { 2026, 6, 18 },
	description = "Reverse movement as a percentage of total experience details surface motion",
}

local function readPositionY(current, key: string) -- 1 equivalent call inferred from this helper
	return current[key].Y
end

local function logMotionJitter(state, surface: string, kind: string) -- 2 equivalent calls inferred from this helper
	Logger:info("[useMotionJitterMetric] Logging motion jitter")
	if kind ~= "settled" then
		Logger:warning("[useMotionJitterMetric] Should only log motion jitter for reason: settled")
		return
	end

	TelemetryService:LogStat(v, {
		standardizedFields = { Enum.TelemetryStandardizedField.AddOsInfo },
		customFields = { surface = surface },
	}, state.jitterPx * 100 / state.travelPx)
end

local function useMotionJitterMetric(p, surface: string, flag: boolean, p2: string)
	React.useEffect(function()
		if throttlingPercentage <= 0 then
			return
		end

		local lastPositionY
		local state

		local function flushMotion(p: string) -- 1 equivalent call inferred from this helper
			Logger:info("[useMotionJitterMetric] Flushing motion metric for reason: " .. p)
			if state then
				logMotionJitter(state, surface, p)
				state = nil
			end
		end

		local renderSteppedConnection
		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			local current = p.current
			if not current then
				Logger:info("[useMotionJitterMetric] Flushing motion metric for reason: missingContent")
				if state then
					logMotionJitter() -- inferred equivalent call
					state = nil
				end

				lastPositionY = nil
				return
			end

			local positionY = readPositionY(current, p2) -- inferred equivalent call
			if lastPositionY == nil then
				if positionY >= 0 then
					lastPositionY = positionY
				end
				return
			end

			local difference = positionY - lastPositionY
			lastPositionY = positionY
			if math.abs(difference) <= 0.5 then
				if state then
					state.settledFrames += 1
					if state.settledFrames >= 6 then
						flushMotion("settled") -- inferred equivalent call
						if renderSteppedConnection then
							renderSteppedConnection:Disconnect()
						end
					end
				end
				return
			end

			if not state then
				state = {
					jitterPx = 0,
					travelPx = 0,
					settledFrames = 0,
				}
			end

			local currentState = state
			currentState.travelPx += math.abs(difference)
			currentState.settledFrames = 0
			if difference * (flag and 1 or -1) < -0.5 then
				currentState.jitterPx += math.abs(difference)
			end
		end)

		return function()
			Logger:info("[useMotionJitterMetric] Flushing motion metric for reason: unmount")
			if state then
				logMotionJitter() -- inferred equivalent call
				state = nil
			end

			if renderSteppedConnection then
				renderSteppedConnection:Disconnect()
			end
		end
	end, { p, surface, flag, p2 })
end

return useMotionJitterMetric