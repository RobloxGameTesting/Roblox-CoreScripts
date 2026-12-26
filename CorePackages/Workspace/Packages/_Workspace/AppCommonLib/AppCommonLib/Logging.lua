game:DefineFastFlag("LoggingRethrowUsingError", false)

local function GetFFlagLoggingRethrowUsingError() -- 1 equivalent call inferred from this helper
	return game:GetFastFlag("LoggingRethrowUsingError")
end

local v = true
local logInfoSet = {}

local function createLogInfo()
	local self = { warnings = {} }

	setmetatable(self, {
		__tostring = function(self): string
			return ("LogInfo\n\tWarnings (%d):\n\t\t%s"):format(#self.warnings, table.concat(self.warnings, "\n\t\t"))
		end,
	})

	return self
end

local Logging = {}

function Logging.capture(callback)
	local logInfo = createLogInfo()

	local v2 = v
	v = false
	logInfoSet[logInfo] = true

	local success, result = pcall(callback)

	logInfoSet[logInfo] = nil
	v = v2
	if GetFFlagLoggingRethrowUsingError() then -- inferred equivalent call
		if not success then
			error(result)
		end
	else
		assert(success, result)
	end

	return logInfo
end

function Logging.warn(message)
	for k in pairs(logInfoSet) do
		table.insert(k.warnings, message)
	end

	if v then
		warn(message)
	end
end

return Logging