local parent = script.Parent
local LoadSlices = require(parent.LoadSlices)
local ExperienceStateRecordingService = game:GetService("ExperienceStateRecordingService")
local Players = game:GetService("Players")

local defineFastFlag = game:DefineFastFlag("ExperienceStateReplayResumeNearSliceBoundary", false)
local defineFastFlag2 = game:DefineFastFlag("ExperienceStateReplayClothingProbe", false)

local FFlagExperienceStateReplayRestoreRecordedClothing = require(parent.Parent.Flags.FFlagExperienceStateReplayRestoreRecordedClothing)

local FFlagExperienceStateReplaySourceClockPlayback = require(parent.Parent.Flags.FFlagExperienceStateReplaySourceClockPlayback)

local VideoCapturePlaybackController = {}

local function reportRecordedClothing(p: number)
	local count = 0
	for _, humanoid in workspace:GetDescendants() do
		if humanoid:IsA("Humanoid") then
			local parent = humanoid.Parent
			if parent and parent:IsA("Model") then
				local shirt = parent:FindFirstChildOfClass("Shirt")
				local pants = parent:FindFirstChildOfClass("Pants")
				local humanoidDescription = humanoid:FindFirstChildOfClass("HumanoidDescription")
				local success, result = pcall(function()
					return humanoid:GetAppliedDescription()
				end)
				print(
					"[CLOTHINGPROBE] frame=" .. tostring(p) .. " shirtId="
						.. tostring(if success and result then result.Shirt else "error") .. " pantsId="
						.. tostring(if success and result then result.Pants else "error") .. " recordedShirtId="
						.. tostring(if humanoidDescription then humanoidDescription.Shirt else "missing")
						.. " recordedPantsId="
						.. tostring(if humanoidDescription then humanoidDescription.Pants else "missing")
						.. " shirtTemplate=" .. tostring(if shirt then shirt.ShirtTemplate else "missing")
						.. " pantsTemplate=" .. tostring(if pants then pants.PantsTemplate else "missing")
				)
				count += 1
				if count >= 8 then
					break
				end
			end
		end
	end
	print("[CLOTHINGPROBE] frame=" .. tostring(p) .. " humanoids=" .. tostring(count))
end

local function isLocalCharacter(character): boolean -- 1 equivalent call inferred from this helper
	local localPlayer = Players.LocalPlayer
	return localPlayer ~= nil and localPlayer.Character == character
end

local function restoreRecordedClothing(byHumanoid)
	for _, humanoid in workspace:GetDescendants() do
		if humanoid:IsA("Humanoid") then
			local parent = humanoid.Parent
			if not byHumanoid[humanoid] and parent and parent:IsA("Model") then
				if isLocalCharacter(parent) then -- inferred equivalent call
					byHumanoid[humanoid] = true
					print("[CLOTHINGSKIP] reason=local-player")
				else
					local success, result = pcall(function()
						return humanoid:GetAppliedDescription()
					end)
					if success and result then
						local shirt = parent:FindFirstChildOfClass("Shirt")
						local pants = parent:FindFirstChildOfClass("Pants")
						local flag = result.Shirt > 0 and (shirt == nil or shirt.ShirtTemplate == "")
						local flag2 = result.Pants > 0 and (pants == nil or pants.PantsTemplate == "")
						if flag or flag2 then
							byHumanoid[humanoid] = true
							task.spawn(function()
								local success, result2 = pcall(function()
									humanoid:ApplyDescriptionResetAsync(result)
								end)
								print(
									"[CLOTHINGRESTORE] applied=" .. tostring(success)
										.. " mode=reset-with-camera-visibility"
										.. " shirtId=" .. tostring(result.Shirt) .. " pantsId="
										.. tostring(result.Pants) .. " error="
										.. tostring(success and "none" or result2)
								)
							end)
						end
					end
				end
			end
		end
	end
end

function VideoCapturePlaybackController.start(data, text: string, data2)
	local v = FFlagExperienceStateReplaySourceClockPlayback and string.sub(text, 1, 4) == "RWS;"
	local loadForCapture = if data2 and data2.loadForCapture then data2.loadForCapture else LoadSlices.loadForCapture

	local fn = if data2 and data2.connectPlaybackStatusUpdated
		then data2.connectPlaybackStatusUpdated
		else function(onPlaybackStatusUpdated)
			local playbackStatusUpdatedConnection = ExperienceStateRecordingService.PlaybackStatusUpdated:Connect(onPlaybackStatusUpdated)
			return function()
				playbackStatusUpdatedConnection:Disconnect()
			end
		end

	local screenGui = data.screenGui
	if screenGui == nil then
		warn("[VIDEOCAPTURE] failed reason=replay GUI is unavailable")
		return
	end

	local flag = false
	local flag2 = false
	local flag3 = false
	local v2 = 0
	local v3 = 0
	local v4
	local v5 = -600
	local v6 = -1
	local v7 = 0
	local v8 = {}
	local fn2 = if data2 and data2.restoreRecordedClothing
		then data2.restoreRecordedClothing
		else function()
			restoreRecordedClothing(v8)
		end
	local function fn3() end
	local fn4
	local fn5 = if data2 and data2.anonymizationFailure
		then data2.anonymizationFailure
		else function()
			return nil
		end
	local function fail(message) -- 5 equivalent calls inferred from this helper
		if flag then
			return
		end
		flag = true
		fn3()
		if fn4 ~= nil then
			fn4()
		end
		warn("[VIDEOCAPTURE] failed reason=" .. tostring(message))
	end
	local function failIfAnonymizationFailed(): boolean -- 4 equivalent calls inferred from this helper
		local result = fn5()
		if result == nil then
			return false
		end
		fail("playback anonymization failed: " .. result) -- inferred equivalent call
		return true
	end
	local function finishIfComplete()
		if flag or not flag2 or not flag3 then
			return
		end
		local maxLoadedFrameNumber = data.maxLoadedFrameNumber

		local v9
		if v then
			v9 = v4 ~= nil
		else
			v9 = maxLoadedFrameNumber ~= nil
				and (maxLoadedFrameNumber <= v3 or v2 >= 1 and v3 >= maxLoadedFrameNumber - 1)
		end
		if v9 then
			if failIfAnonymizationFailed() then -- inferred equivalent call
				return
			end

			if data.hasSyncedRecordedCamera == nil or not data.hasSyncedRecordedCamera() then
				fail("recorded playback camera was never synchronized") -- inferred equivalent call
				return
			end
			flag = true
			fn3()
			print("[VIDEOCAPTURE] finished frame=" .. tostring(math.floor(v3)))
		end
	end
	local function resumeIfStalled() -- 3 equivalent calls inferred from this helper
		if flag or v then
			return
		end
		local maxLoadedFrameNumber = data.maxLoadedFrameNumber

		if
			flag2
			and (v2 >= 1 or defineFastFlag and v2 >= 0.99)
			and maxLoadedFrameNumber ~= nil
			and maxLoadedFrameNumber > v3
			and data.SetPlaying ~= nil
		then
			v2 = 0
			data.SetPlaying()
		end
	end

	screenGui.Enabled = false
	if failIfAnonymizationFailed() then -- inferred equivalent call
		return
	end
	local success, result = pcall(function(): boolean
		loadForCapture(
			data,
			text,
			function()
				if flag or failIfAnonymizationFailed() then -- inferred equivalent call
					return
				end
				if data.activateFollowRecordedCamera then
					data.activateFollowRecordedCamera(v)
				end

				local maxLoadedFrameNumber = data.maxLoadedFrameNumber
				if maxLoadedFrameNumber == nil or maxLoadedFrameNumber <= 0 then
					fail("maxLoadedFrameNumber is not positive after loading the capture") -- inferred equivalent call
				else
					if not v and data.SetPlaying == nil then
						fail("replay controls are unavailable after loading the capture") -- inferred equivalent call
						return
					end

					fn3 = fn(function(p, p2)
						if flag or failIfAnonymizationFailed() then -- inferred equivalent call
							return
						end
						v2 = p
						v3 = p2

						if FFlagExperienceStateReplayRestoreRecordedClothing and flag2 and p2 >= v7 + 60 then
							v7 = p2
							fn2()
						end
						if defineFastFlag2 and v6 < 600 and p2 >= 600 then
							v6 = p2
							reportRecordedClothing(math.floor(p2))
						end
						if p2 >= v5 + 600 then
							v5 = p2
							print(
								"[VIDEOCAPTURE] progress frame=" .. tostring(math.floor(p2)) .. " percentage="
									.. tostring(p)
							)
						end
						finishIfComplete()

						local maxLoadedFrameNumber = data.maxLoadedFrameNumber
						if not flag and maxLoadedFrameNumber ~= nil and p2 < maxLoadedFrameNumber - 1 then
							resumeIfStalled() -- inferred equivalent call
						end
					end)
					if flag then
						fn3()
					end

					flag2 = true
					v7 = math.floor(data.minLoadedFrameNumber or 0)
					if defineFastFlag2 then
						reportRecordedClothing(math.floor(data.minLoadedFrameNumber or 0))
					end
					if FFlagExperienceStateReplayRestoreRecordedClothing then
						fn2()
					end
					print(
						"[VIDEOCAPTURE] started frame=" .. tostring(math.floor(data.minLoadedFrameNumber or 0))
							.. " epochMs=" .. tostring(math.floor(data.minLoadedEpoch or 0)) .. " maxFrame="
							.. tostring(math.floor(data.maxLoadedFrameNumber or 0)) .. " maxEpochMs="
							.. tostring(math.floor(data.maxLoadedEpoch or 0))
					)
					if v then
						local fn6
						if data2 and data2.startSourceClock then
							fn6 = data2.startSourceClock
						else
							fn6 = require(parent.SourceClockPlaybackDriver).start
						end
						fn4 = fn6(data, function(p)
							v3 = p
							v4 = p
							finishIfComplete()
						end, fail)
					else
						local setPlaying = data.SetPlaying
						if setPlaying then
							setPlaying()
						end
					end
				end
			end,
			fail,
			function()
				flag3 = true
				finishIfComplete()
				if not flag then
					resumeIfStalled() -- inferred equivalent call
				end
			end,
			function()
				resumeIfStalled() -- inferred equivalent call
			end
		)
		return true
	end)
	if not success then
		fail(result) -- inferred equivalent call
	end
end

return VideoCapturePlaybackController