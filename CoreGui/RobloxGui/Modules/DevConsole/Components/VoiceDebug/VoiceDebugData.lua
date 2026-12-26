local CorePackages = game:GetService("CorePackages")

local CircularBuffer = require(script.Parent.Parent.Parent.CircularBuffer)
local Signal = require(script.Parent.Parent.Parent.Signal)
local VoiceDebugFieldMeta = require(script.Parent.VoiceDebugFieldMeta)
local VoiceDebugSource = require(script.Parent.VoiceDebugSource)

local VoiceChatService = game:GetService("VoiceChatService")

local newDevConsoleMaxGraphCount = tonumber(settings():GetFVariable("NewDevConsoleMaxGraphCount")) or 60

local CrossExperienceVoice = require(CorePackages.Workspace.Packages.CrossExperienceVoice)
local default = CrossExperienceVoice.CrossExperienceVoiceManager.default

local InExperience = VoiceDebugSource.InExperience
local Party = VoiceDebugSource.Party

local GetFFlagVoiceDebugConsoleV2 = require(script.Parent.GetFFlagVoiceDebugConsoleV2)

local function parseCodecFromSdp(sdpPublishOffer: string?): string? -- 2 equivalent calls inferred from this helper
	if not sdpPublishOffer or sdpPublishOffer == "" then
		return nil
	end
	local _, match, match2, match3 = string.match(sdpPublishOffer, "a=rtpmap:(%d+) (%a+)/(%d+)/(%d+)")
	if not match or not match2 or not match3 then
		return nil
	end
	return string.format("%s/%s/%s", match, match2, match3)
end

local function computeBitrateKbps(incomingBytes: number?, bytes: number?, elapsed: number?): number? -- 1 equivalent call inferred from this helper
	if type(incomingBytes) ~= "number" or type(bytes) ~= "number" or type(elapsed) ~= "number" or elapsed <= 0 then
		return nil
	end
	if incomingBytes < bytes then
		return nil
	end
	return (incomingBytes - bytes) * 8 / elapsed / 1000
end

local function computeIntervalBitrateKbps(bytes: number?, elapsed: number?): number? -- 4 equivalent calls inferred from this helper
	if type(bytes) ~= "number" or type(elapsed) ~= "number" or elapsed <= 0 then
		return nil
	end
	return bytes * 8 / elapsed / 1000
end

local function computeSubscriptionBitrates(subscriptions, subscriptionBytesBySsrc, elapsed: number?)
	local audioSsrcSet = {}
	for _, subscription in subscriptions do
		local audioSsrc = subscription.audioSsrc
		if type(audioSsrc) == "number" and audioSsrc == audioSsrc and audioSsrc % 1 == 0 then
			audioSsrcSet[audioSsrc] = true
			local item = subscriptionBytesBySsrc[audioSsrc]
			local flag = item ~= nil and item.userId == subscription.userId
			subscription.incomingBitrateKbps = computeBitrateKbps( -- inferred equivalent call
				subscription.incomingBytes,
				flag and item.bytes or nil,
				elapsed
			)
			subscriptionBytesBySsrc[audioSsrc] = { userId = subscription.userId, bytes = subscription.incomingBytes }
		end
	end
	for k in subscriptionBytesBySsrc do
		if not audioSsrcSet[k] then
			subscriptionBytesBySsrc[k] = nil
		end
	end
end

local function countActiveIncomingStreams(subscriptions)
	local count = 0
	for _, subscription in subscriptions do
		if type(subscription.incomingBitrateKbps) == "number" and subscription.incomingBitrateKbps > 0 then
			count += 1
		end
	end
	return count
end

local function computeLossPercent(incomingPackets: number?, incomingPacketsLost: number?): number? -- 2 equivalent calls inferred from this helper
	if type(incomingPackets) ~= "number" or type(incomingPacketsLost) ~= "number" then
		return nil
	end
	local sum = incomingPackets + incomingPacketsLost
	if sum <= 0 then
		return nil
	end
	return incomingPacketsLost / sum * 100
end

local function computeOutgoingLossPercent(outgoingPackets: number?, outgoingPacketsLost: number?): number? -- 2 equivalent calls inferred from this helper
	if type(outgoingPackets) ~= "number" or type(outgoingPacketsLost) ~= "number" or outgoingPackets <= 0 then
		return nil
	end
	return math.min(outgoingPacketsLost / outgoingPackets * 100, 100)
end

local function computeIntervalJitterBufferDelayMs(
	jitterBufferDelayMs: number?,
	jitterBufferEmittedCount: number?
): number? -- 2 equivalent calls inferred from this helper
	if
		type(jitterBufferDelayMs) ~= "number"
		or type(jitterBufferEmittedCount) ~= "number"
		or jitterBufferEmittedCount <= 0
	then
		return nil
	end
	return jitterBufferDelayMs * 1000 / jitterBufferEmittedCount
end

local function nativeSecondsToWallClockSeconds(timestampSeconds: number, nativeNowSeconds: number, now: number): number -- 1 equivalent call inferred from this helper
	return now + (timestampSeconds - nativeNowSeconds)
end

local function formatWallClockTime(time: number) -- 1 equivalent call inferred from this helper
	return os.date("%H:%M:%S", time)
end

local function decorateOperationEntries(list, nativeNowSeconds: number, now: number)
	local result = table.create(#list)
	for k, item in list do
		local timestampText
		if item.timestampSeconds then
			timestampText = formatWallClockTime(nativeSecondsToWallClockSeconds( -- inferred equivalent call
				item.timestampSeconds,
				nativeNowSeconds,
				now
			))
		end

		result[k] = {
			name = item.name,
			operationType = item.operationType,
			timestampSeconds = item.timestampSeconds,
			timestampText = timestampText,
		}
	end
	return result
end

local function decorateRemoteOperationsPayload(options)
	local now = os.time()
	local nativeNowSeconds = options.nativeNowSeconds or 0
	return {
		sent = decorateOperationEntries(options.sent or {}, nativeNowSeconds, now),
		received = decorateOperationEntries(options.received or {}, nativeNowSeconds, now),
		operations = decorateOperationEntries(options.operations or {}, nativeNowSeconds, now),
		nativeNowSeconds = options.nativeNowSeconds,
		sentCaptureEnabled = options.sentCaptureEnabled == true,
		receivedCaptureEnabled = options.receivedCaptureEnabled == true,
		opQueueCaptureEnabled = options.opQueueCaptureEnabled == true,
	}
end

local VoiceDebugData = {}
VoiceDebugData.__index = VoiceDebugData
VoiceDebugData.PARTY_STATS_POLL_INTERVAL_SECONDS = 30

function VoiceDebugData.new()
	local self = {}
	setmetatable(self, VoiceDebugData)

	self._statsUpdated = Signal.new()
	self._statsData = {}
	self._series = {}
	self._connectivityData = {}
	self._subscriptionsData = {}
	self._remoteOperationsData = {}
	self._prevSubscriptionBytesBySsrc = {}
	self._isRunning = false

	self._statsListenerConnection = nil

	self._source = InExperience
	self._partyStatsData = {}
	self._partySeries = {}
	self._partyConnectivityData = {}
	self._partySubscriptionsData = {}
	self._partyRemoteOperationsData = {}
	self._isPartyActive = false
	self._partyPollTask = nil
	self._partyPollGeneration = 0
	self._prevPartySubscriptionBytesBySsrc = {}

	self._prevBytesClock = nil

	return self
end

function VoiceDebugData:Signal()
	return self._statsUpdated
end

function VoiceDebugData:getCurrentData()
	if self._source == Party then
		return self._partyStatsData
	end
	return self._statsData
end

function VoiceDebugData:getSeries()
	if self._source == Party then
		return self._partySeries
	end
	return self._series
end

function VoiceDebugData:getSeriesSnapshot()
	local seriesSnapshot = {}
	for k, v in self:getSeries() do
		seriesSnapshot[k] = {
			max = v.max,
			min = v.min,
			dataSet = v.dataSet:clone(),
		}
	end
	return seriesSnapshot
end

function VoiceDebugData:isRunning()
	return self._isRunning
end

function VoiceDebugData:getConnectivity()
	if self._source == Party then
		return self._partyConnectivityData
	end
	return self._connectivityData
end

function VoiceDebugData:getSource()
	return self._source
end

function VoiceDebugData:isPartyVoiceActive()
	return self._isPartyActive
end

function VoiceDebugData:setSource(source: string)
	if self._source == source then
		return
	end
	self._source = source
	self._statsUpdated:Fire(self:getCurrentData())
end

function VoiceDebugData:getSubscriptions()
	if self._source == Party then
		return self._partySubscriptionsData.subscriptions or {}
	end
	return self._subscriptionsData.subscriptions or {}
end

function VoiceDebugData:getRemoteOperations()
	if self._source == Party then
		return self._partyRemoteOperationsData
	end
	return self._remoteOperationsData
end

function VoiceDebugData:_updateSeriesValueInto(series, key: string, value: number, time: number)
	if not series[key] then
		local circularBuffer = CircularBuffer.new(newDevConsoleMaxGraphCount)
		circularBuffer:push_back({
			value = value,
			time = time,
		})
		series[key] = {
			max = value,
			min = value,
			dataSet = circularBuffer,
		}
		return
	end

	local entry = series[key]
	local max = entry.max
	local min = entry.min

	local v = {
		value = value,
		time = time,
	}

	local result = entry.dataSet:push_back(v)

	if result and (max == result.value or min == result.value) then
		local iterator = entry.dataSet:iterator()
		local result2 = iterator:next()
		local v2 = result2 and result2.value
		local v3 = result2 and result2.value
		while result2 do
			v2 = v2 > result2.value and v2 or result2.value
			v3 = v3 < result2.value and v3 or result2.value
			result2 = iterator:next()
		end
		if max == result.value then
			max = v2
		end
		if min == result.value then
			min = v3
		end
	end

	entry.max = max < value and value or max
	entry.min = min < value and min or value
end

function VoiceDebugData:_updateSeriesValue(p: string, p2: number, now: number)
	self:_updateSeriesValueInto(self._series, p, p2, now)
end

function VoiceDebugData:start()
	if VoiceChatService and not self._statsListenerConnection then
		self._statsListenerConnection = VoiceChatService.VoiceChatStatsCollected:Connect(function()
			self._statsData = VoiceChatService:lastVoiceChatStats()

			self._connectivityData = VoiceChatService:lastVoiceChatConnectivity()
			self._subscriptionsData = VoiceChatService:lastVoiceChatSubscriptions() or {}
			local lastVoiceChatRemoteOperations = VoiceChatService:lastVoiceChatRemoteOperations() or {}

			local now = os.time()

			if GetFFlagVoiceDebugConsoleV2() then
				if lastVoiceChatRemoteOperations.nativeNowSeconds then
					self._remoteOperationsData = decorateRemoteOperationsPayload(lastVoiceChatRemoteOperations)
				else
					self._remoteOperationsData = {}
				end
				local now2 = os.clock()
				local prevBytesClock = self._prevBytesClock
				if prevBytesClock and now2 - prevBytesClock > 180 then
					self._series = {}
					self._prevSubscriptionBytesBySsrc = {}
					prevBytesClock = nil
				end
				local elapsed = if prevBytesClock then now2 - prevBytesClock else nil
				self._statsData.incomingBitrateKbps = computeIntervalBitrateKbps(self._statsData.incomingBytes, elapsed) -- inferred equivalent call
				self._statsData.outgoingBitrateKbps = computeIntervalBitrateKbps(self._statsData.outgoingBytes, elapsed) -- inferred equivalent call
				self._prevBytesClock = now2

				self._statsData.outgoingCodec = parseCodecFromSdp(self._connectivityData.sdpPublishOffer) -- inferred equivalent call

				self._statsData.incomingLossPercent = computeLossPercent( -- inferred equivalent call
					self._statsData.incomingPackets,
					self._statsData.incomingPacketsLost
				)
				self._statsData.outgoingLossPercent = computeOutgoingLossPercent( -- inferred equivalent call
					self._statsData.outgoingPackets,
					self._statsData.outgoingPacketsLost
				)

				self._statsData.jitterBufferDelayMs = computeIntervalJitterBufferDelayMs( -- inferred equivalent call
					self._statsData.jitterBufferDelayMs,
					self._statsData.jitterBufferEmittedCount
				)

				computeSubscriptionBitrates(
					self._subscriptionsData.subscriptions or {},
					self._prevSubscriptionBytesBySsrc,
					elapsed
				)

				if elapsed then
					self._statsData.incomingStreams = countActiveIncomingStreams(
						self._subscriptionsData.subscriptions or {}
					)
				end
			end

			for k, v in self._statsData do
				local entry = VoiceDebugFieldMeta[k]
				if entry and entry.plottable and type(v) == "number" then
					self:_updateSeriesValue(k, v, now)
				end
			end

			if self._source == InExperience then
				self._statsUpdated:Fire(self._statsData)
			end
		end)
		self._isRunning = true

		if GetFFlagVoiceDebugConsoleV2() then
			self:_startPartyPipeline()
		end
	end
end

function VoiceDebugData:_correctPartyJitterBufferDelay()
	self._partyStatsData.jitterBufferDelayMs = computeIntervalJitterBufferDelayMs( -- inferred equivalent call
		self._partyStatsData.jitterBufferDelayMs,
		self._partyStatsData.jitterBufferEmittedCount
	)
end

function VoiceDebugData:_correctPartyAggregateStats(elapsed: number?)
	if not GetFFlagVoiceDebugConsoleV2() then
		return
	end

	self._partyStatsData.incomingBitrateKbps = computeIntervalBitrateKbps(self._partyStatsData.incomingBytes, elapsed) -- inferred equivalent call
	self._partyStatsData.outgoingBitrateKbps = computeIntervalBitrateKbps(self._partyStatsData.outgoingBytes, elapsed) -- inferred equivalent call

	self._partyStatsData.outgoingCodec = parseCodecFromSdp(self._partyConnectivityData.sdpPublishOffer) -- inferred equivalent call

	self._partyStatsData.incomingLossPercent = computeLossPercent( -- inferred equivalent call
		self._partyStatsData.incomingPackets,
		self._partyStatsData.incomingPacketsLost
	)
	self._partyStatsData.outgoingLossPercent = computeOutgoingLossPercent( -- inferred equivalent call
		self._partyStatsData.outgoingPackets,
		self._partyStatsData.outgoingPacketsLost
	)
end

function VoiceDebugData:_clearPartyDataOnDisconnect()
	self._partyStatsData = {}
	self._partyConnectivityData = {}
	self._partyRemoteOperationsData = {}
	self._partySubscriptionsData = {}
	self._partySeries = {}
	self._prevPartySubscriptionBytesBySsrc = {}
	if self._source == Party then
		self._statsUpdated:Fire(self._partyStatsData)
	end
end

function VoiceDebugData:_startPartyPipeline()
	if self._partyPollTask then
		return
	end

	self._partyPollGeneration += 1
	local partyPollGeneration = self._partyPollGeneration

	self._partyPollTask = task.spawn(function()
		local startTime
		while self._isRunning and partyPollGeneration == self._partyPollGeneration do
			local success, result = pcall(function(): boolean
				local v, v2 = false, false
				if game:GetEngineFeature("CEVGetBackgroundState") then
					v, v2 = default:getIsBackgroundDMActive():await()
				end
				if not self._isRunning or partyPollGeneration ~= self._partyPollGeneration then
					return true
				end
				local isPartyActive = self._isPartyActive
				self._isPartyActive = v and v2 == true

				if isPartyActive and not self._isPartyActive then
					self:_clearPartyDataOnDisconnect()
					startTime = nil
				end

				local now = os.clock()
				local v3 = self._isPartyActive and (not startTime or now - startTime >= 30)

				if v3 then
					local success, result = default:getPartyVoiceDebugStats():await()
					if not self._isRunning or partyPollGeneration ~= self._partyPollGeneration then
						return true
					end
					if success and result then
						local now2 = os.clock()
						local elapsed = startTime and now2 - startTime or nil
						startTime = now2
						self._partyStatsData = result.stats or {}
						self._partyConnectivityData = result.connectivity or {}
						self._partySubscriptionsData = result.subscriptions or {}
						local remoteOperations = result.remoteOperations or {}
						self._partyRemoteOperationsData = remoteOperations.nativeNowSeconds
							and decorateRemoteOperationsPayload(remoteOperations)
							or {}
						self:_correctPartyJitterBufferDelay()
						self:_correctPartyAggregateStats(elapsed)
						computeSubscriptionBitrates(
							self._partySubscriptionsData.subscriptions or {},
							self._prevPartySubscriptionBytesBySsrc,
							elapsed
						)
						if elapsed then
							self._partyStatsData.incomingStreams = countActiveIncomingStreams(
								self._partySubscriptionsData.subscriptions or {}
							)
						end

						local now3 = os.time()
						for k, v4 in self._partyStatsData do
							local entry = VoiceDebugFieldMeta[k]
							if entry and entry.plottable and type(v4) == "number" then
								self:_updateSeriesValueInto(self._partySeries, k, v4, now3)
							end
						end

						if self._source == Party then
							self._statsUpdated:Fire(self._partyStatsData)
						end
					end
				end

				return false
			end)

			if not success then
				warn(string.format(
					"VoiceDebugData: party poll tick failed, continuing next interval: %s",
					tostring(result)
				))
			elseif result then
				break
			end

			task.wait(1)
		end
	end)
end

function VoiceDebugData:pausePartyPoll()
	self._partyPollTask = nil
	self._partyPollGeneration += 1
	self._prevPartySubscriptionBytesBySsrc = {}
end

function VoiceDebugData:resumePartyPoll()
	if self._isRunning and GetFFlagVoiceDebugConsoleV2() then
		self:_startPartyPipeline()
	end
end

function VoiceDebugData:stop()
	self._isRunning = false
	if self._statsListenerConnection then
		self._statsListenerConnection:Disconnect()
		self._statsListenerConnection = nil
	end
	self._partyPollTask = nil
	self._partyPollGeneration += 1

	self._prevBytesClock = nil
	self._prevSubscriptionBytesBySsrc = {}
	self._prevPartySubscriptionBytesBySsrc = {}
end

VoiceDebugData._parseCodecFromSdp = parseCodecFromSdp
VoiceDebugData._computeBitrateKbps = computeBitrateKbps
VoiceDebugData._computeIntervalBitrateKbps = computeIntervalBitrateKbps
VoiceDebugData._computeLossPercent = computeLossPercent
VoiceDebugData._computeOutgoingLossPercent = computeOutgoingLossPercent
VoiceDebugData._computeIntervalJitterBufferDelayMs = computeIntervalJitterBufferDelayMs
VoiceDebugData._computeSubscriptionBitrates = computeSubscriptionBitrates
VoiceDebugData._countActiveIncomingStreams = countActiveIncomingStreams
VoiceDebugData._nativeSecondsToWallClockSeconds = nativeSecondsToWallClockSeconds
VoiceDebugData._formatWallClockTime = formatWallClockTime
VoiceDebugData._decorateOperationEntries = decorateOperationEntries
VoiceDebugData._decorateRemoteOperationsPayload = decorateRemoteOperationsPayload

return VoiceDebugData