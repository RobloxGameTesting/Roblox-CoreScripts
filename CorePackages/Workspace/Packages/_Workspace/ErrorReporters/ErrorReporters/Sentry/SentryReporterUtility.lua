local ErrorReport = require(script.Parent.ErrorReport)
local parent = script:FindFirstAncestor("ErrorReporters").Parent

local SentryReporterUtility = {}

local defineFastFlag = game:DefineFastFlag("SentryIncludeRolloutFlagsContext", false)

local defineFastFlag2 = game:DefineFastFlag("SentryIncludeIxpEnrolledExperimentsContext", false)

local function isJsonCompatible(value): boolean -- 1 equivalent call inferred from this helper
	local typeName = typeof(value)

	if value == nil or typeName == "string" or typeName == "boolean" then
		return true
	end

	if typeName == "number" then
		return value == value and value ~= math.huge and value ~= -math.huge
	end

	return false
end

function SentryReporterUtility.safeGet(attributes, key: string)
	local success, result = pcall(function()
		return attributes[key]
	end)

	if not success then
		return "unparsable"
	elseif not isJsonCompatible(result) then -- inferred equivalent call
		return "json_incompatible"
	end

	return result
end

local function toUnsignedInt(safeGet): number? -- 6 equivalent calls inferred from this helper
	if safeGet == nil then
		return nil
	end

	local number = tonumber(safeGet)
	if number == nil then
		return nil
	end

	if number < 0 then
		return 0
	end

	return math.floor(number)
end

local function convertErrorStackToSentryFrame(data)
	local errorStackToSentryFrame = {
		lineno = tonumber(data.line) or 0,
	}

	if data.funcName then
		errorStackToSentryFrame["function"] = data.funcName
	end

	if data.sourceCode then
		errorStackToSentryFrame.filename = data.sourceCode
		errorStackToSentryFrame.abs_path = data.sourceCode
	end

	if data.column then
		errorStackToSentryFrame.colno = tonumber(data.column)
	end

	if data.library then
		errorStackToSentryFrame.module = data.library
	end

	if data.address then
		errorStackToSentryFrame.instruction_addr = data.address
	end

	if data.guessed_frame == false then
		errorStackToSentryFrame.in_app = true
	end

	return errorStackToSentryFrame
end

function SentryReporterUtility.parseThreadsToSentry(items)
	if not items then
		return nil
	end

	local values = {}
	local id = 1

	for k, item in pairs(items) do
		local state = {
			id = id,
			name = item.name or k,
		}

		if k == "main" or item.name == "main" then
			state.main = true
		end

		if item.fault == true then
			state.crashed = true
		end

		if item.stack and #item.stack > 0 then
			local errorStackToSentryFrames = {}

			for _, data in ipairs(item.stack) do
				local errorStackToSentryFrame = convertErrorStackToSentryFrame(data)
				table.insert(errorStackToSentryFrames, errorStackToSentryFrame)
			end

			local frames = {}
			for i = #errorStackToSentryFrames, 1, -1 do
				table.insert(frames, errorStackToSentryFrames[i])
			end

			state.stacktrace = { frames = frames }
		end

		table.insert(values, state)
		id += 1
	end

	if #values == 0 then
		return nil
	end

	return { values = values }
end

local function parseAppContext(p)
	local appContext = ({})
	local attributes = p.attributes

	local app_version = SentryReporterUtility.safeGet(attributes, "appVersion")
	if app_version ~= nil then
		appContext.app_version = app_version
	end

	local device_app_hash = SentryReporterUtility.safeGet(attributes, "AppInstallationId")
	if device_app_hash ~= nil then
		appContext.device_app_hash = device_app_hash
	end

	local core_script_version = SentryReporterUtility.safeGet(attributes, "CoreScriptVersion")
	if core_script_version ~= nil then
		appContext.core_script_version = core_script_version
	end

	local roblox_channel = SentryReporterUtility.safeGet(attributes, "RobloxChannel")
	if roblox_channel ~= nil then
		appContext.roblox_channel = roblox_channel
	end

	local app_running_time = SentryReporterUtility.safeGet(attributes, "AppRunningTime")
	if app_running_time ~= nil then
		appContext.app_running_time = app_running_time
	end

	local user_agent = SentryReporterUtility.safeGet(attributes, "UserAgent")
	if user_agent ~= nil then
		appContext.user_agent = user_agent
	end

	local base_url = SentryReporterUtility.safeGet(attributes, "BaseUrl")
	if base_url ~= nil then
		appContext.base_url = base_url
	end

	local windows_launch_type = SentryReporterUtility.safeGet(attributes, "WindowsLaunchType")
	if windows_launch_type ~= nil then
		appContext.windows_launch_type = windows_launch_type
	end

	local country_code = SentryReporterUtility.safeGet(attributes, "CountryCode")
	if country_code ~= nil then
		appContext.country_code = country_code
	end

	if defineFastFlag then
		local rollout_flags_in_control = SentryReporterUtility.safeGet(attributes, "RolloutFlagsInControl")
		if rollout_flags_in_control ~= nil then
			appContext.rollout_flags_in_control = rollout_flags_in_control
		end

		local rollout_flags_in_variant = SentryReporterUtility.safeGet(attributes, "RolloutFlagsInVariant")
		if rollout_flags_in_variant ~= nil then
			appContext.rollout_flags_in_variant = rollout_flags_in_variant
		end
	end

	if defineFastFlag2 then
		local ixp_enrolled_experiments = SentryReporterUtility.safeGet(attributes, "IxpEnrolledExperiments")
		if ixp_enrolled_experiments ~= nil then
			appContext.ixp_enrolled_experiments = ixp_enrolled_experiments
		end
	end

	return appContext
end

local function parseNetworkContext(p) -- 1 equivalent call inferred from this helper
	local networkContext = {}

	local network_type = SentryReporterUtility.safeGet(p.attributes, "networkType")
	if network_type ~= nil then
		networkContext.network_type = network_type
	end

	return networkContext
end

local function parseOSContext(p)
	local osContext = ({})
	local attributes = p.attributes

	local name = SentryReporterUtility.safeGet(attributes, "baseOs")
	if name ~= nil then
		osContext.name = name
	end

	local version = SentryReporterUtility.safeGet(attributes, "systemVersion")
	if version ~= nil then
		osContext.version = version
	end

	return osContext
end

local function parseDeviceContext(p)
	local deviceContext = ({})
	local attributes = p.attributes

	local name = SentryReporterUtility.safeGet(attributes, "deviceName")
	if name ~= nil then
		deviceContext.name = name
	end

	local safeGet = SentryReporterUtility.safeGet(attributes, "batteryLevel")
	if safeGet ~= nil then
		local battery_level = tonumber(safeGet)
		if battery_level ~= nil then
			deviceContext.battery_level = battery_level
		end
	end

	local manufacturer = SentryReporterUtility.safeGet(attributes, "manufacturer")
	if manufacturer ~= nil then
		deviceContext.manufacturer = manufacturer
	end

	local safeGet2 = SentryReporterUtility.safeGet(attributes, "maxMemory")
	if safeGet2 ~= nil then
		local memory_size = toUnsignedInt(safeGet2) -- inferred equivalent call
		if memory_size ~= nil then
			deviceContext.memory_size = memory_size
		end
	end

	local safeGet3 = SentryReporterUtility.safeGet(attributes, "availRAM")
	if safeGet3 ~= nil then
		local free_memory = toUnsignedInt(safeGet3) -- inferred equivalent call
		if free_memory ~= nil then
			deviceContext.free_memory = free_memory
		end
	end

	local screen_resolution = SentryReporterUtility.safeGet(attributes, "maxResolution")
	if screen_resolution ~= nil then
		deviceContext.screen_resolution = screen_resolution
	end

	local thermal_status = SentryReporterUtility.safeGet(attributes, "thermalStatus")
	if thermal_status ~= nil then
		deviceContext.thermal_status = thermal_status
	end

	local safeGet4 = SentryReporterUtility.safeGet(attributes, "cpuLogicalCount")
	if safeGet4 ~= nil then
		local processor_count = toUnsignedInt(safeGet4) -- inferred equivalent call
		if processor_count ~= nil then
			deviceContext.processor_count = processor_count
		end
	end

	local safeGet5 = SentryReporterUtility.safeGet(attributes, "cpuCoreCount")
	if safeGet5 ~= nil then
		local cpu_core_count = toUnsignedInt(safeGet5) -- inferred equivalent call
		if cpu_core_count ~= nil then
			deviceContext.cpu_core_count = cpu_core_count
		end
	end

	local cpu_description = SentryReporterUtility.safeGet(attributes, "cpuMake")
	if cpu_description ~= nil then
		deviceContext.cpu_description = cpu_description
	end

	local safeGet6 = SentryReporterUtility.safeGet(attributes, "cpuPhysCount")
	if safeGet6 ~= nil then
		local cpu_physical_count = toUnsignedInt(safeGet6) -- inferred equivalent call
		if cpu_physical_count ~= nil then
			deviceContext.cpu_physical_count = cpu_physical_count
		end
	end

	local safeGet7 = SentryReporterUtility.safeGet(attributes, "cpuSpeed")
	if safeGet7 ~= nil then
		local cpu_speed = toUnsignedInt(safeGet7) -- inferred equivalent call
		if cpu_speed ~= nil then
			deviceContext.cpu_speed = cpu_speed
		end
	end

	return deviceContext
end

local function parseCustomMetadataContexts(p)
	local customMetadataContexts = {}
	local customMetadata = p.customMetadata

	if type(customMetadata) ~= "table" then
		return customMetadataContexts
	end

	for k, customMetadataContext in customMetadata do
		if type(customMetadataContext) == "table" and next(customMetadataContext) ~= nil then
			customMetadataContexts[k] = customMetadataContext
		end
	end

	return customMetadataContexts
end

function SentryReporterUtility.parseErrorToContext(p)
	local customMetadataContexts = ({})

	customMetadataContexts.app = parseAppContext(p)
	customMetadataContexts.network = parseNetworkContext(p) -- inferred equivalent call
	customMetadataContexts.os = parseOSContext(p)
	customMetadataContexts.device = parseDeviceContext(p)

	for k, customMetadataContext in parseCustomMetadataContexts(p) do
		customMetadataContexts[k] = customMetadataContext
	end

	return customMetadataContexts
end

return SentryReporterUtility