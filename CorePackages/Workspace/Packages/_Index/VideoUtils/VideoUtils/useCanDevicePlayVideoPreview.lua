local TelemetryService = game:GetService("TelemetryService")

local VideoUtils = script:FindFirstAncestor("VideoUtils")
local parent = VideoUtils.Parent

local React = require(parent.React)
local LoggingProtocol = require(parent.LoggingProtocol)
local reportWarning = require(parent.DiscoveryAnalytics).Points.reportWarning
local SystemInfoProtocol = require(parent.SystemInfoProtocol).SystemInfoProtocol

local VideoBlockingHelpers = require(VideoUtils.VideoBlockingHelpers)

local VideoBlockingTelemetryConfig = VideoBlockingHelpers.VideoBlockingTelemetryConfig

local v

local function getSystemInfoLazy()
	if v then
		return v
	end

	local v2 = {
		manufacturer = nil,
		deviceName = nil,
		maxMemory = nil,
	}

	local success, result = pcall(function()
		local systemInfo = SystemInfoProtocol.default:getSystemInfo({
			SystemInfoProtocol.InfoNames.MANUFACTURER,
			SystemInfoProtocol.InfoNames.DEVICE_NAME,
			SystemInfoProtocol.InfoNames.MAX_MEMORY,
		})

		return {
			manufacturer = systemInfo.manufacturer,
			deviceName = systemInfo.deviceName,
			maxMemory = systemInfo.maxMemory,
		}
	end)

	if success then
		v2 = result
	else
		reportWarning(
			LoggingProtocol.default,
			"EdpVideoPreviewBlocking",
			`Error retrieving device info for video preview blocking check: {result}`
		)
	end

	v = v2
	return v2
end

local function useCanDevicePlayVideoPreview(data, universeId: string, pageContext: string)
	local systemInfoLazy = React.useMemo(function()
		return getSystemInfoLazy()
	end, {})

	local result = React.useMemo(function()
		if not data.enableManufacturerDeny or not data.manufacturerDenyList then
			return false
		end
		return VideoBlockingHelpers.isInPipeDenyList(systemInfoLazy.manufacturer, data.manufacturerDenyList)
	end, { data.enableManufacturerDeny, data.manufacturerDenyList, systemInfoLazy.manufacturer })

	local result2 = React.useMemo(function()
		if not data.enableDeviceDeny or not data.deviceDenyList then
			return false
		end
		return VideoBlockingHelpers.isInPipeDenyList(systemInfoLazy.deviceName, data.deviceDenyList)
	end, { data.enableDeviceDeny, data.deviceDenyList, systemInfoLazy.deviceName })

	local result3 = React.useMemo(function(): boolean
		if not data.enableMaxMemoryDeny then
			return false
		end

		local maxMemoryThresholdMb = data.maxMemoryThresholdMb or -1
		if maxMemoryThresholdMb > 0 and typeof(systemInfoLazy.maxMemory) == "string" then
			local match = tonumber(systemInfoLazy.maxMemory:match("(%d+)"))
			if match and maxMemoryThresholdMb > match then
				return true
			end
		end

		return false
	end, { data.enableMaxMemoryDeny, data.maxMemoryThresholdMb, systemInfoLazy.maxMemory })

	local callback = React.useCallback(
		function(): boolean
			local v = false
			local availRAM

			if data.enableAvailableRamDeny and data.availableRamThresholdMb and data.availableRamThresholdMb > 0 then
				local success, result4 = pcall(function(): boolean
					local systemInfo = SystemInfoProtocol.default:getSystemInfo({ SystemInfoProtocol.InfoNames.AVAIL_RAM })

					if typeof(systemInfo.availRAM) == "string" then
						availRAM = tonumber(systemInfo.availRAM)

						if availRAM and availRAM < data.availableRamThresholdMb then
							return true
						end
					end

					return false
				end)

				if success then
					v = result4
				else
					reportWarning(
						LoggingProtocol.default,
						"EdpVideoPreviewBlocking",
						`Error retrieving available RAM for video preview blocking check: {result4}`
					)
				end
			end

			TelemetryService:LogEvent(VideoBlockingTelemetryConfig, {
				standardizedFields = {
					Enum.TelemetryStandardizedField.AddOsInfo,
					Enum.TelemetryStandardizedField.AddSessionInfo,
				},
				customFields = {
					pageContext = pageContext,
					universeId = universeId,
					isBlockedByManufacturer = if data.enableManufacturerDeny then result else nil,

					isBlockedByDevice = if data.enableDeviceDeny then result2 else nil,
					isBlockedByMaxMemory = if data.enableMaxMemoryDeny then result3 else nil,
					isBlockedByAvailableRam = if data.enableAvailableRamDeny then v else nil,
					availableRam = if data.enableAvailableRamDeny then availRAM else nil,
				},
			})

			return not (data.enableManufacturerDeny and result or data.enableDeviceDeny and result2 or data.enableMaxMemoryDeny and result3 or data.enableAvailableRamDeny and v)
		end,
		{
			data.enableManufacturerDeny,
			data.enableDeviceDeny,
			data.enableMaxMemoryDeny,
			data.enableAvailableRamDeny,
			data.availableRamThresholdMb,
			result,
			result2,
			result3,
			universeId,
			pageContext,
		}
	)

	return callback
end

return useCanDevicePlayVideoPreview