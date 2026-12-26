local TeleportService = game:GetService("TeleportService")
local ExperienceStateRecordingService = game:GetService("ExperienceStateRecordingService")
local HttpService = game:GetService("HttpService")
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")

local defineFastFlag = game:DefineFastFlag("ExperienceStateReplayPreloadAssets", false)

local FFlagExperienceStateReplaySourceClockPlayback = require(script.Parent.Parent.Flags.FFlagExperienceStateReplaySourceClockPlayback)

local FFlagExperienceStateReplayRecordedViewportEvent = require(script.Parent.Parent.Flags.FFlagExperienceStateReplayRecordedViewportEvent)

local LoadSlices = {}

local url = game:DefineFastString(
	"ExperienceStateReplayCaptureMetadataUrl",
	"https://apis.roblox.com/data-model-capture-service/v1/GetCaptureMetadataByEngineContextGuid"
)

function debugPrint(_) end

function LoadSlices.SetLoadedState(self, playbackAsync)
	debugPrint(
		"playResult minFrameNumber " .. tostring(playbackAsync.minFrameNumber) .. " maxFrameNumber "
			.. tostring(playbackAsync.maxFrameNumber) .. " minEpoch " .. tostring(playbackAsync.minEpoch) .. " - "
			.. tostring(DateTime.fromUnixTimestampMillis(playbackAsync.minEpoch):ToIsoDate()) .. " maxEpoch "
			.. tostring(playbackAsync.maxEpoch) .. " - "
			.. tostring(DateTime.fromUnixTimestampMillis(playbackAsync.maxEpoch):ToIsoDate())
	)
	self.minLoadedFrameNumber = playbackAsync.minFrameNumber
	self.maxLoadedFrameNumber = playbackAsync.maxFrameNumber
	self.minLoadedEpoch = playbackAsync.minEpoch
	self.maxLoadedEpoch = playbackAsync.maxEpoch
	if self.minOverallEpoch == nil then
		self.minOverallEpoch = self.minLoadedEpoch
		self.maxOverallEpoch = self.maxLoadedEpoch
	elseif self.sourceType == Enum.ExperienceStateRecordingLoadSourceType.File then
		self.minOverallEpoch = math.min(self.minLoadedEpoch, self.minOverallEpoch)
		self.maxOverallEpoch = math.max(self.maxLoadedEpoch, self.maxOverallEpoch)
	end

	self.loadedLengthSeconds = (self.maxLoadedEpoch - self.minLoadedEpoch) / 1000

	self.overallLengthSeconds = (self.maxOverallEpoch - self.minOverallEpoch) / 1000

	self.replayToLoadedStartSeconds = (self.minLoadedEpoch - self.minOverallEpoch) / 1000

	debugPrint(
		"minOverallEpoch " .. tostring(self.minOverallEpoch) .. " maxOverallEpoch " .. tostring(self.maxOverallEpoch)
			.. " overallLengthSeconds " .. tostring(self.overallLengthSeconds) .. " loadedLengthSeconds "
			.. tostring(self.loadedLengthSeconds)
	)

	local xScale = self.loadedLengthSeconds / self.overallLengthSeconds
	self.ScrubberLoadProgress.Size = UDim2.new(xScale, 0, 1, 0)
	local xScale2 = self.replayToLoadedStartSeconds / self.overallLengthSeconds
	self.ScrubberLoadProgress.Position = UDim2.new(xScale2, 0, 0, 0)
	debugPrint("loadedPercent " .. tostring(xScale) .. " loadedStartPercent " .. tostring(xScale2))
end

function _getMetadataForUser(p)
	local listRecordingsAsync = ExperienceStateRecordingService:ListRecordingsAsync(p, "")

	print(listRecordingsAsync)
end

function LoadSlices.decodeCaptureMetadata(json)
	local decoded = HttpService:JSONDecode(json)
	local metadata = decoded and decoded.metadata
	if type(metadata) ~= "table" then
		error("capture metadata response has no metadata object")
	end

	local placeId = tonumber(metadata.placeId)
	local placeVersion = tonumber(metadata.placeVersion)
	local recordingStartUtcTime = metadata.recordingStartUtcTime
	local recordingEndUtcTime = metadata.recordingEndUtcTime
	if placeId == nil or placeVersion == nil then
		error("capture metadata is missing placeId/placeVersion")
	end

	return placeId, placeVersion, recordingStartUtcTime, recordingEndUtcTime
end

function getMetadataForGuid(engineContextGuid, callback, callback2, p)
	local v = {
		Url = url,
		Method = "POST",
		Body = HttpService:JSONEncode({ engineContextGuid = engineContextGuid }),
		Headers = {
			["Content-Type"] = "application/json",
			Accept = "application/json",
		},
	}

	local function fail(message) -- 3 equivalent calls inferred from this helper
		if callback2 ~= nil then
			callback2(message)
		else
			warn(message)
		end
	end

	local fn = p or function(p, p2)
		return HttpService:RequestInternal(p):Start(p2)
	end
	return fn(v, function(flag, p)
		if flag then
			if callback2 == nil then
				print(p.Body)
				local decoded = HttpService:JSONDecode(p.Body)
				local metadata = decoded.metadata
				callback(tonumber(metadata.placeId), tonumber(metadata.placeVersion))
				return nil
			end

			local success, result, v, v2, v3 = pcall(LoadSlices.decodeCaptureMetadata, p.Body)
			if not success then
				fail("Failed to decode metadata for GUID " .. tostring(engineContextGuid) .. ": " .. tostring(result)) -- inferred equivalent call
				return nil
			end

			local success2, result2 = pcall(callback, result, v, v2, v3)
			if not success2 then
				fail("Failed to process metadata for GUID " .. tostring(engineContextGuid) .. ": " .. tostring(result2)) -- inferred equivalent call
			end

			return nil
		end

		local message = "Failed to get metadata for GUID: " .. tostring(engineContextGuid) .. " Error: "
			.. tostring(p and p.Status)
		if callback2 == nil then
			warn(message)
			for k, v in pairs(p) do
				print(k, v)
			end
		else
			fail(message) -- inferred equivalent call
		end

		return nil
	end)
end

LoadSlices.getMetadataForGuid = getMetadataForGuid

local function reportCaptureLoadFailure(state, message, callback) -- 8 equivalent calls inferred from this helper
	state.LoadingOverlay.Visible = false
	state.state.Loading = false
	warn(message)
	if callback ~= nil then
		callback(message)
	end
end

local function setLoading(state, loading) -- 7 equivalent calls inferred from this helper
	state.LoadingOverlay.Visible = loading
	state.state.Loading = loading
end

local function resetReplayState(state) -- 2 equivalent calls inferred from this helper
	state.minLoadedFrameNumber = 0
	state.maxLoadedFrameNumber = 0
	state.minLoadedEpoch = 0
	state.maxLoadedEpoch = 0
	state.minOverallEpoch = nil
	state.maxOverallEpoch = nil
	state.nextSliceToLoad = nil
	state.noncontiguousSliceToLoad = nil

	if FFlagExperienceStateReplayRecordedViewportEvent and state.resetRecordedScreenContext then
		state.resetRecordedScreenContext()
	end
end

local function prepareReplay(state, recordingsToPlayback, placeURL, sourceType) -- 3 equivalent calls inferred from this helper
	setLoading(state, true) -- inferred equivalent call
	resetReplayState(state) -- inferred equivalent call
	state.recordingsToPlayback = recordingsToPlayback
	state.placeURL = placeURL
	state.sourceType = sourceType
end

function LoadSlices.loadGUIDSlices(_, engineContextGuid, _, _)
	local metadata = getMetadataForGuid(engineContextGuid)
	print(metadata)
end

function LoadSlices.loadGUID(self, guid, callback, callback2, callback3, p, data)
	debugPrint("Loading slices for GUID: " .. tostring(guid))
	local recordingService =
		if data and data.recordingService then data.recordingService else ExperienceStateRecordingService

	local spawn = if data and data.spawn then data.spawn else task.spawn
	local setLoadedState = if data and data.setLoadedState then data.setLoadedState else LoadSlices.SetLoadedState
	local getMetadataForGuid = if data and data.getMetadataForGuid then data.getMetadataForGuid else getMetadataForGuid

	local loadSlicesAfterFirst =
		if data and data.loadSlicesAfterFirst then data.loadSlicesAfterFirst else LoadSlices.loadSlicesAfterFirst

	local function fn(p2, p3, value, value2)
		debugPrint("Received metadata - PlaceId: " .. tostring(p2) .. " PlaceVersion: " .. tostring(p3))
		if callback ~= nil and (type(value) ~= "string" or type(value2) ~= "string") then
			error("capture metadata is missing recording timestamps")
		end

		local value3 = if callback ~= nil and type(value) == "string" then value else "2024-12-10T00:20:14.556Z"

		local value4 = if callback ~= nil and type(value2) == "string" then value2 else "2026-12-18T00:25:59.412Z"

		local listCaptureURLsAsync = recordingService:ListCaptureURLsAsync(guid, value3, value4)
		local placeFileURLAsync = recordingService:GetPlaceFileURLAsync(p3, p2)

		prepareReplay( -- inferred equivalent call
			self,
			listCaptureURLsAsync.urls,
			placeFileURLAsync,
			Enum.ExperienceStateRecordingLoadSourceType.S3Url
		)

		for k, v in self.recordingsToPlayback do
			debugPrint("Recording " .. tostring(k) .. " " .. v)
		end

		spawn(function()
			local success, result = pcall(function()
				local playbackAsync = recordingService:LoadPlaybackAsync(
					self.recordingsToPlayback[1],
					self.placeURL,
					Enum.ExperienceStateRecordingLoadMode.NewReplay,
					self.sourceType
				)
				setLoadedState(self, playbackAsync)
				self.nextSliceToLoad = 2
				setLoading(self, false) -- inferred equivalent call
				if callback ~= nil then
					callback()
				else
					self.ControlButtons(self.PlayButton)
				end

				if #self.recordingsToPlayback == 1 and callback3 ~= nil then
					callback3()
				else
					spawn(function()
						loadSlicesAfterFirst(self, callback3, callback2, p)
					end)
				end
			end)
			if not success then
				local message = "Failed to load initial slice because " .. tostring(result)
				self.LoadingLabel.Text = "Failed To Load Initial Slice, See Logs"
				if callback2 ~= nil then
					reportCaptureLoadFailure(self, message, callback2) -- inferred equivalent call
				else
					warn(message)
				end
			end
		end)
	end

	local fn2 = if callback2 ~= nil
		then function(message)
			reportCaptureLoadFailure(self, message, callback2) -- inferred equivalent call
		end
		else nil

	getMetadataForGuid(guid, fn, fn2)
end

function LoadSlices.preloadAssets(p)
	local descendants = {}
	local roots = if p and p.roots then p.roots else { workspace, Players }
	local contentProvider = if p and p.contentProvider then p.contentProvider else ContentProvider

	for _, root in roots do
		for _, descendant in root:GetDescendants() do
			if
				descendant:IsA("MeshPart")
				or descendant:IsA("ImageLabel")
				or descendant:IsA("ImageButton")
				or descendant:IsA("Decal")
				or descendant:IsA("Texture")
				or descendant:IsA("SpecialMesh")
				or descendant:IsA("Sound")
				or descendant:IsA("ParticleEmitter")
				or descendant:IsA("Beam")
			then
				table.insert(descendants, descendant)
			end
		end
	end

	if #descendants > 0 then
		print("[PreloadAsync] preloading " .. tostring(#descendants) .. " asset instances")
		contentProvider:PreloadAsync(descendants)
		print("[PreloadAsync] completed")
	end
end

function LoadSlices.loadFileForCapture(self, dir, callback, callback2, sliceCount, data)
	local recordingService =
		if data and data.recordingService then data.recordingService else ExperienceStateRecordingService

	local spawn = if data and data.spawn then data.spawn else task.spawn
	local setLoadedState = if data and data.setLoadedState then data.setLoadedState else LoadSlices.SetLoadedState
	local preloadAssets = if data and data.preloadAssets then data.preloadAssets else LoadSlices.preloadAssets

	prepareReplay(self, nil, nil, Enum.ExperienceStateRecordingLoadSourceType.File) -- inferred equivalent call
	if sliceCount == nil then
		reportCaptureLoadFailure(self, "FILE capture source is missing its exact slice count", callback2) -- inferred equivalent call

		return
	end
	if sliceCount <= 0 then
		reportCaptureLoadFailure( -- inferred equivalent call
			self,
			"FILE capture source has invalid slice count " .. tostring(sliceCount) .. "; expected a positive integer",
			callback2
		)
	else
		local function finishCapture() -- 1 equivalent call inferred from this helper
			if defineFastFlag then
				preloadAssets()
			end
			setLoading(self, false) -- inferred equivalent call
			callback()
		end

		spawn(function()
			local text = "load local DMR"
			local success, result = pcall(function()
				local count = 0
				while count < sliceCount do
					local text2 = string.format("%s/slices/slice_%02d.dmct", dir, count)
					text = "load DMR slice " .. text2
					local playbackAsync = recordingService:LoadPlaybackAsync(
						text2,
						nil,
						if count == 0 then Enum.ExperienceStateRecordingLoadMode.NewReplay else Enum.ExperienceStateRecordingLoadMode.ContiguousSlice,
						self.sourceType
					)
					text = "update loaded state for " .. text2
					setLoadedState(self, playbackAsync)
					count += 1
				end
				text = "finish local DMR capture load"
				finishCapture() -- inferred equivalent call
			end)
			if not success then
				reportCaptureLoadFailure(self, "Failed to " .. text .. " because " .. tostring(result), callback2) -- inferred equivalent call
			end
		end)
	end
end

function LoadSlices.loadRwsForCapture(self, dir, callback, callback2, data)
	local recordingService =
		if data and data.recordingService then data.recordingService else ExperienceStateRecordingService

	local spawn = if data and data.spawn then data.spawn else task.spawn
	local setLoadedState = if data and data.setLoadedState then data.setLoadedState else LoadSlices.SetLoadedState
	local preloadAssets = if data and data.preloadAssets then data.preloadAssets else LoadSlices.preloadAssets

	local sourceType
	if data and data.rwsSourceType then
		sourceType = data.rwsSourceType
	else
		sourceType = Enum.ExperienceStateRecordingLoadSourceType.Rws
	end

	if dir == "" then
		reportCaptureLoadFailure(self, "RWS capture source has an empty directory", callback2) -- inferred equivalent call
	else
		prepareReplay(self, { dir }, nil, sourceType) -- inferred equivalent call
		spawn(function()
			local success, result = pcall(function()
				local playbackAsync = recordingService:LoadPlaybackAsync(
					dir,
					nil,
					Enum.ExperienceStateRecordingLoadMode.NewReplay,
					self.sourceType
				)
				setLoadedState(self, playbackAsync)
				if defineFastFlag then
					preloadAssets()
				end
				setLoading(self, false) -- inferred equivalent call
				callback()
			end)
			if not success then
				reportCaptureLoadFailure( -- inferred equivalent call
					self,
					"Failed to load local RWS capture because " .. tostring(result),
					callback2
				)
			end
		end)
	end
end

function LoadSlices.loadForCapture(state, options, callback, callback2, callback3, p)
	local ResolveReplaySource = require(script.Parent.ResolveReplaySource)
	local resolved = ResolveReplaySource.resolve(options)
	if resolved.kind == "rws" then
		if not FFlagExperienceStateReplaySourceClockPlayback then
			callback2("RWS capture source requires source-clock playback")
			return
		end
		LoadSlices.loadRwsForCapture(state, resolved.dir, function()
			callback3()
			callback()
		end, callback2)
	elseif resolved.kind == "file" then
		LoadSlices.loadFileForCapture(
			state,
			resolved.dir,
			function()
				callback3()
				callback()
			end,
			callback2,
			resolved.sliceCount
		)
	else
		LoadSlices.loadGUID(
			state,
			resolved.guid,
			function()
				if defineFastFlag then
					LoadSlices.preloadAssets()
				end
				callback()
			end,
			callback2,
			function()
				callback3()
			end,
			p
		)
	end
end

function LoadSlices.experienceCallback(state)
	local localPlayerTeleportData = TeleportService:GetLocalPlayerTeleportData()

	if localPlayerTeleportData then
		if localPlayerTeleportData.directGuid then
			LoadSlices.loadGUID(state, localPlayerTeleportData.directGuid)
			return
		end
		debugPrint("No direct GUID found in teleport data, falling back to loading slices")
		LoadSlices.loadSlices(state)
	end
end

function LoadSlices.loadSlices(self)
	setLoading(self, true) -- inferred equivalent call
	resetReplayState(self) -- inferred equivalent call

	local localPlayerTeleportData = TeleportService:GetLocalPlayerTeleportData()
	self.recordingsToPlayback = { "/path/to/default/file" }

	self.sourceType = Enum.ExperienceStateRecordingLoadSourceType.File

	if localPlayerTeleportData then
		self.recordingsToPlayback = localPlayerTeleportData.captureURLs
		if localPlayerTeleportData.startTime then
			self.minOverallEpoch = localPlayerTeleportData.startTime.UnixTimestampMillis
		end
		if localPlayerTeleportData.endTime then
			self.maxOverallEpoch = localPlayerTeleportData.endTime.UnixTimestampMillis
		end

		self.sourceType = Enum.ExperienceStateRecordingLoadSourceType:FromValue(localPlayerTeleportData.sourceType)
		self.placeURL = localPlayerTeleportData.placeURL
	end

	for k, v in self.recordingsToPlayback do
		debugPrint("Recording " .. tostring(k) .. " " .. v)
	end

	task.spawn(function()
		local success, result = pcall(function()
			local playbackAsync = ExperienceStateRecordingService:LoadPlaybackAsync(
				self.recordingsToPlayback[1],
				self.placeURL,
				Enum.ExperienceStateRecordingLoadMode.NewReplay,
				self.sourceType
			)
			LoadSlices.SetLoadedState(self, playbackAsync)
			self.nextSliceToLoad = 2
			setLoading(self, false) -- inferred equivalent call
			self.ControlButtons(self.PlayButton)

			task.spawn(LoadSlices.loadSlicesAfterFirst, self)
		end)
		if not success then
			self.LoadingLabel.Text = "Failed To Load Initial Slice, See Logs"
			warn("Failed to load initial slice because " .. tostring(result))
		end
	end)
end

function LoadSlices.loadSlicesAfterFirst(self, callback, callback2, callback3, data)
	local recordingService =
		if data and data.recordingService then data.recordingService else ExperienceStateRecordingService

	local wait = if data and data.wait then data.wait else task.wait
	local setLoadedState = if data and data.setLoadedState then data.setLoadedState else LoadSlices.SetLoadedState
	local success, result = pcall(function()
		local count = 0

		while true do
			wait(1)

			if callback ~= nil and self.nextSliceToLoad > #self.recordingsToPlayback then
				callback()
				return
			elseif self.noncontiguousSliceToLoad ~= nil then
				local entry = self.recordingsToPlayback[self.noncontiguousSliceToLoad]
				debugPrint(
					"loading noncontiguous " .. tostring(self.noncontiguousSliceToLoad) .. " url " .. entry
				)
				local playbackAsync = recordingService:LoadPlaybackAsync(
					entry,
					nil,
					Enum.ExperienceStateRecordingLoadMode.NoncontiguousSlice,
					self.sourceType
				)
				setLoadedState(self, playbackAsync)

				local playbackPercentage = (self.playbackSecondToFetch - self.replayToLoadedStartSeconds)
					/ self.loadedLengthSeconds
				recordingService:SetPlaybackPercentage(playbackPercentage)

				setLoading(self, false) -- inferred equivalent call

				count = 0
				self.nextSliceToLoad = self.noncontiguousSliceToLoad + 1
				self.noncontiguousSliceToLoad = nil
			elseif self.nextSliceToLoad <= #self.recordingsToPlayback and count >= 4 then
				local entry = self.recordingsToPlayback[self.nextSliceToLoad]
				debugPrint(
					"loading contiguous " .. tostring(self.nextSliceToLoad) .. " url " .. entry
				)
				local playbackAsync = recordingService:LoadPlaybackAsync(
					entry,
					nil,
					Enum.ExperienceStateRecordingLoadMode.ContiguousSlice,
					self.sourceType
				)
				setLoadedState(self, playbackAsync)

				self.nextSliceToLoad += 1
				if callback3 ~= nil then
					callback3()
				end

				count = 0
			else
				count += 1
			end
		end
	end)

	if not success then
		local message = "Failed to load later slice because " .. tostring(result)
		self.LoadingLabel.Text = "Failed To Load Later Slice, See Logs"
		if callback2 ~= nil then
			reportCaptureLoadFailure(self, message, callback2) -- inferred equivalent call
		else
			warn(message)
		end
	end
end

function LoadSlices.loadNoncontiguousSlice(self, p)
	if self.noncontiguousSliceToLoad ~= nil then
		warn("skipping non-contiguous slice load as still waiting for last jump")
	end

	self.LoadingOverlay.Visible = true
	self.state.Loading = true

	local playbackSecondToFetch = p * self.overallLengthSeconds
	local scaledPlaybackSecondToFetch = math.floor(playbackSecondToFetch / 60)
	self.noncontiguousSliceToLoad = math.min(scaledPlaybackSecondToFetch + 1, #self.recordingsToPlayback)
	self.playbackSecondToFetch = playbackSecondToFetch
	debugPrint(
		"percentOverallLength " .. tostring(p) .. " playbackSecondToFetch " .. tostring(playbackSecondToFetch)
			.. " playbackMinuteToFetch " .. tostring(scaledPlaybackSecondToFetch) .. " nextSliceToLoad "
			.. tostring(self.nextSliceToLoad)
	)
end

return LoadSlices