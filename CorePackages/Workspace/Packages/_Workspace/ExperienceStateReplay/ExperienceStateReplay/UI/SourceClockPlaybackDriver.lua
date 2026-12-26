game:DefineFastString("ExperienceStateReplaySourceClockFps", "")
game:DefineFastFlag("ExperienceStateReplayFixedStepSourceClock", false)
game:DefineFastInt("ExperienceStateReplaySourceClockOutputFps", 0)

local defineFastInt = game:DefineFastInt("ExperienceStateReplaySourceClockFirstFrame", -1)

local defineFastInt2 = game:DefineFastInt("ExperienceStateReplaySourceClockLastFrame", -1)

local FFlagExperienceStateReplayUseRecordedCurrentCamera = require(script.Parent.Parent.Flags.FFlagExperienceStateReplayUseRecordedCurrentCamera)

local SourceClockPlaybackDriver = {}

function SourceClockPlaybackDriver.fixedStepFrameOffset(
	p,
	experienceStateReplaySourceClockFps,
	experienceStateReplaySourceClockOutputFps
): number
	return math.floor(p * experienceStateReplaySourceClockFps / experienceStateReplaySourceClockOutputFps + 1e-9)
end

function SourceClockPlaybackDriver.resolveRange(minLoadedFrameNumber, maxLoadedFrameNumber, p: number, p2: number)
	if minLoadedFrameNumber == nil or maxLoadedFrameNumber == nil or minLoadedFrameNumber > maxLoadedFrameNumber then
		return nil
	end
	local v = if p >= 0 then p else minLoadedFrameNumber
	local v2 = if p2 >= 0 then p2 else maxLoadedFrameNumber
	if v < minLoadedFrameNumber or v2 > maxLoadedFrameNumber or v2 < v then
		return nil
	end
	return v, v2
end

function SourceClockPlaybackDriver.start(data, callback, callback2, p)
	local function reportFailure(text) -- 7 equivalent calls inferred from this helper
		warn("[SOURCECLOCK] failed: " .. text)
		if callback2 then
			callback2(text)
		end
	end
	local experienceStateReplaySourceClockFps = tonumber(game:GetFastString("ExperienceStateReplaySourceClockFps"))
	if experienceStateReplaySourceClockFps == nil or experienceStateReplaySourceClockFps <= 0 then
		reportFailure("missing or invalid source fps") -- inferred equivalent call
		return
	end

	local experienceStateReplayFixedStepSourceClock = game:GetFastFlag("ExperienceStateReplayFixedStepSourceClock")

	local experienceStateReplaySourceClockOutputFps = if experienceStateReplayFixedStepSourceClock
		then game:GetFastInt("ExperienceStateReplaySourceClockOutputFps")
		else 0

	local v = if experienceStateReplayFixedStepSourceClock
		then game:GetFastInt("ExperienceStateReplaySourceClockFirstFrame")
		else defineFastInt

	local v2 = if experienceStateReplayFixedStepSourceClock
		then game:GetFastInt("ExperienceStateReplaySourceClockLastFrame")
		else defineFastInt2

	if experienceStateReplayFixedStepSourceClock and experienceStateReplaySourceClockOutputFps <= 0 then
		reportFailure("missing or invalid output fps") -- inferred equivalent call
		return
	end
	local recordingService = game:GetService("ExperienceStateRecordingService")
	local runService = game:GetService("RunService")
	if experienceStateReplayFixedStepSourceClock and p then
		recordingService = p.recordingService or recordingService
		runService = p.runService or runService
	end
	local function noteFrameApplied() -- 2 equivalent calls inferred from this helper
		if data.noteSourceClockFrameApplied then
			data.noteSourceClockFrameApplied()
		end
	end

	local flag = false
	local flag2 = false
	local elapsed = 0

	local v3 = 0
	local playbackFrame

	local flag3 = false
	runService:BindToRenderStep("ReplaySourceClock", Enum.RenderPriority.Camera.Value - 1, function(dt)
		if flag3 then
			return
		end
		if data.state.Loading then
			return
		end
		local minLoadedFrameNumber = data.minLoadedFrameNumber
		local maxLoadedFrameNumber = data.maxLoadedFrameNumber
		if minLoadedFrameNumber == nil or maxLoadedFrameNumber == nil then
			return
		end

		local range, v4 = SourceClockPlaybackDriver.resolveRange(minLoadedFrameNumber, maxLoadedFrameNumber, v, v2)
		if range == nil or v4 == nil then
			runService:UnbindFromRenderStep("ReplaySourceClock")
			reportFailure(string.format( -- inferred equivalent call
				"requested range outside loaded %d..%d",
				minLoadedFrameNumber,
				maxLoadedFrameNumber
			))
			return
		end

		if not flag then
			local success, result = pcall(function()
				recordingService:SetPlaybackMode(Enum.ExperienceStateRecordingPlaybackMode.Stopped)

				if experienceStateReplayFixedStepSourceClock then
					local ratio = experienceStateReplaySourceClockFps / experienceStateReplaySourceClockOutputFps
					local rounded = math.ceil(4 / math.min(ratio, 1))

					local min = math.min(rounded, math.floor((range - minLoadedFrameNumber) / ratio))
					v3 = -min
					playbackFrame = range
						+ SourceClockPlaybackDriver.fixedStepFrameOffset(
							v3,
							experienceStateReplaySourceClockFps,
							experienceStateReplaySourceClockOutputFps
						)
				else
					playbackFrame = minLoadedFrameNumber
				end
				recordingService:SetPlaybackFrame(playbackFrame)
			end)
			if not success then
				runService:UnbindFromRenderStep("ReplaySourceClock")
				reportFailure("failed to start: " .. tostring(result)) -- inferred equivalent call
				return
			end
			if FFlagExperienceStateReplayUseRecordedCurrentCamera then
				noteFrameApplied() -- inferred equivalent call
			end
			flag = true
			if range <= playbackFrame then
				flag2 = true
				print(string.format(
					"[SOURCECLOCK] start first=%d last=%d fps=%.6f",
					range,
					v4,
					experienceStateReplaySourceClockFps
				))
			end
			return
		end

		local playbackFrame2

		if experienceStateReplayFixedStepSourceClock then
			v3 += 1
			playbackFrame2 = math.min(
				v4,
				range
					+ SourceClockPlaybackDriver.fixedStepFrameOffset(
						v3,
						experienceStateReplaySourceClockFps,
						experienceStateReplaySourceClockOutputFps
					)
			)
		else
			elapsed += dt
			playbackFrame2 = math.min(
				v4,
				minLoadedFrameNumber + math.floor(elapsed * experienceStateReplaySourceClockFps)
			)
		end
		local playbackCurrentFrame
		local success, result = pcall(function()
			recordingService:SetPlaybackFrame(playbackFrame2)
			playbackCurrentFrame = recordingService:GetPlaybackCurrentFrame()
		end)
		if not success then
			runService:UnbindFromRenderStep("ReplaySourceClock")
			reportFailure("at frame " .. tostring(playbackFrame2) .. ": " .. tostring(result)) -- inferred equivalent call
			return
		end
		if playbackCurrentFrame == nil then
			runService:UnbindFromRenderStep("ReplaySourceClock")
			reportFailure("at frame " .. tostring(playbackFrame2) .. ": no applied playback frame") -- inferred equivalent call
			return
		end
		if FFlagExperienceStateReplayUseRecordedCurrentCamera then
			noteFrameApplied() -- inferred equivalent call
		end
		if not flag2 and range <= playbackCurrentFrame then
			flag2 = true
			print(string.format(
				"[SOURCECLOCK] start first=%d last=%d fps=%.6f",
				range,
				v4,
				experienceStateReplaySourceClockFps
			))
		end
		if playbackFrame2 >= v4 then
			runService:UnbindFromRenderStep("ReplaySourceClock")
			print("[SOURCECLOCK] reached frame=" .. tostring(playbackFrame2))
			if playbackCurrentFrame == v4 then
				print("[PLAYBACK] complete frame=" .. tostring(playbackCurrentFrame))
				if callback then
					callback(playbackCurrentFrame)
				end
			else
				reportFailure(string.format("final scrub requested=%d applied=%d", v4, playbackCurrentFrame)) -- inferred equivalent call
			end
		end
	end)

	return function()
		if not flag3 then
			flag3 = true
			runService:UnbindFromRenderStep("ReplaySourceClock")
		end
	end
end

return SourceClockPlaybackDriver