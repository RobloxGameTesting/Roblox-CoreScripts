local AppDebug = script:FindFirstAncestor("AppDebug")
local parent = AppDebug.Parent
local Dash = require(parent.Dash)
local Lumberyak = require(parent.Lumberyak)
local Levels = Lumberyak.Logger.Levels
local SharedSink = require(AppDebug.SharedSink)

local logger2 = Lumberyak.Logger.new(nil, "root")

local startTime = tick()

local loggers = { ["*"] = logger2 }

local function argToString(value)
	local typeName = typeof(value)
	if typeName == "string" then
		return value
	end

	local metatable = getmetatable(value)
	if metatable and metatable.__tostring then
		return tostring(value)
	end
	return Dash.pretty(value)
end

logger2:setContext({ tostring = argToString })

local function newLogger(logger, key) -- 1 equivalent call inferred from this helper
	local logger3 = Lumberyak.Logger.new(logger, key)
	loggers[key] = logger3
	return logger3
end

local function createLoggerTree(text: string)
	local parts = text:split(".")
	local v = ""
	local logger = logger2
	for k, part in parts do
		if part == "" then
			error("Invalid log tag: " .. text)
		end
		v = if k == 1 then part else v .. "." .. part

		logger = loggers[v] or newLogger(logger, v) -- inferred equivalent call
	end

	return logger
end

local function logger(text: string) -- 1 equivalent call inferred from this helper
	return loggers[text] or createLoggerTree(text)
end

local function parseTag(text: string) -- 1 equivalent call inferred from this helper
	local parts = text:split(":")
	if #parts ~= 2 then
		warn("Invalid LogTree value: " .. text)
		return nil, nil
	end

	local v, v2 = table.unpack(parts)
	return Dash.trim(v), Levels.fromString(v2)
end

local function formatLog(p, p2, flag) -- 1 equivalent call inferred from this helper
	local level = p2.level
	local text = string.format("%s [%s] %s", level:sub(1, 1), p2.loggerName, p)
	if flag then
		local elapsed = tick() - startTime
		text = string.format("[%0.3f] %s", elapsed, text)
	end
	return text
end

local function logToConsole(_, p, p2)
	local level = p2.level
	local message = formatLog(p, p2) -- inferred equivalent call
	if level == Levels.Error or level == Levels.Warning then
		warn(message)
	else
		print(message)
	end
end

local function splitNonEmpty(p: string) -- 1 equivalent call inferred from this helper
	local splitOn = Dash.splitOn(p, "%s+")
	return Dash.filter(splitOn, function(list)
		return #list > 0
	end)
end

local function setLogTags(p: string, logTags)
	local sharedSink = SharedSink.new(logTags)
	local texts = splitNonEmpty(p) -- inferred equivalent call

	for _, text in texts do
		local tag, v = parseTag(text) -- inferred equivalent call
		if tag == nil then
			continue
		end
		local logger3 = logger(tostring(tag)) -- inferred equivalent call
		local sink = sharedSink:newSink(v)
		logger3:addSink(sink)
	end
end

return {
	logger = logger,
	formatLog = formatLog,
	logToConsole = logToConsole,
	setLogTags = setLogTags,
}