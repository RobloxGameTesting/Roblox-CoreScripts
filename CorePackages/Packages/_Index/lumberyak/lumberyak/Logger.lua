local parent = script.Parent.Parent
local Cryo = require(parent.Cryo)

local Logger = {}
Logger.__index = Logger

Logger.Levels = {
	Error = "Error",
	Warning = "Warning",
	Info = "Info",
	Debug = "Debug",
	Trace = "Trace",
}

local texts = {
	Logger.Levels.Error,
	Logger.Levels.Warning,
	Logger.Levels.Info,
	Logger.Levels.Debug,
	Logger.Levels.Trace,
}

local dict = {}
for k, text in pairs(texts) do
	dict[text] = k
end

function Logger.Levels.fromString(text)
	if type(text) ~= "string" then
		return nil
	end
	for _, text2 in pairs(texts) do
		if string.lower(text2) == string.lower(text) then
			return text2
		end
	end
	return nil
end

function Logger.new(parent, name)
	local self = {
		name = name,
		sinks = {},
		children = {},
		parent = parent,
		context = {},
		dirty = true,
		active = {},
		cache = {
			sinks = {},
			context = {},
		},
	}

	for k, _ in pairs(Logger.Levels) do
		if parent then
			self.active[k] = parent.active[k]
		else
			self.active[k] = false
		end
	end

	if parent then
		parent.children[self] = true
	end

	setmetatable(self, Logger)
	return self
end

local function setActive(key, active)
	local count = dict[key]
	if count then
		for i = 1, count do
			active.active[texts[i]] = true
		end
		for k, _ in pairs(active.children) do
			setActive(key, k)
		end
	end
end

local function setDirty(state) -- 3 equivalent calls inferred from this helper
	state.dirty = true
	for k, _ in pairs(state.children) do
		setDirty(k)
	end
end

local function updateCache(node)
	if not node.dirty then
		return
	end

	if not node.parent then
		node.cache.context = node.context
		node.cache.sinks = node.sinks
		node.dirty = false
		return
	end

	updateCache(node.parent)

	node.cache.context = Cryo.Dictionary.join(node.parent.cache.context, node.context)
	if node.parent.cache.context.prefix and node.context.prefix then
		node.cache.context.prefix = node.parent.cache.context.prefix .. node.context.prefix
	end
	node.cache.sinks = Cryo.List.join(node.parent.cache.sinks, node.sinks)
	node.dirty = false
end

function Logger:setParent(parent)
	if self.parent then
		self.parent.children[self] = nil
	end

	updateCache(parent)
	self.parent = parent
	self.parent.children[self] = true

	local maxValue = -1
	for _, sink in pairs(parent.cache.sinks) do
		local entry = dict[sink.maxLevel]
		if entry then
			maxValue = math.max(maxValue, dict[sink.maxLevel])
		end
	end

	if maxValue > -1 then
		setActive(texts[maxValue], self)
	end
	setDirty(self) -- inferred equivalent call
end

function Logger:addSink(sink)
	setActive(sink.maxLevel, self)
	table.insert(self.sinks, sink)
	setDirty(self) -- inferred equivalent call
end

function Logger:setContext(context)
	self.context = context
	setDirty(self) -- inferred equivalent call
end

local function log(level, node, rawMessage)
	if node.dirty then
		updateCache(node)
	end

	local v = {
		level = level,
		rawMessage = rawMessage,
		loggerName = node.name,
	}

	for k, fn in pairs(node.cache.context) do
		if type(fn) == "function" then
			v[k] = fn()
		else
			v[k] = fn
		end
	end

	local text = rawMessage.n == 0 and "LUMBERYAK INTERNAL: No log message given" or rawMessage[1]

	if v.prefix then
		text = v.prefix .. text
	end

	if text:find("{") then
		local i = 1
		text = text:gsub("{(.-)}", function(key)
			if key == "" then
				i += 1
				return tostring(rawMessage[i])
			end
			local entry = v[key]
			return entry and tostring(entry)
		end)
		if rawMessage.n > i then
			text ..= "\nLUMBERYAK INTERNAL: Too many arguments given for format string"
		elseif rawMessage.n < i then
			text ..= "\nLUMBERYAK INTERNAL: Too few arguments given for format string"
		end
	elseif rawMessage.n > 1 then
		text ..= "\nLUMBERYAK INTERNAL: Too many arguments given for format string"
	end

	local entry = dict[level]
	for _, sink in pairs(node.cache.sinks) do
		if dict[sink.maxLevel] and entry <= dict[sink.maxLevel] then
			sink:log(text, v)
		end
	end
end

function Logger:error(...)
	if not self.active[Logger.Levels.Error] then
		return
	end
	log(Logger.Levels.Error, self, table.pack(...))
end

function Logger:warning(...)
	if not self.active[Logger.Levels.Warning] then
		return
	end
	log(Logger.Levels.Warning, self, table.pack(...))
end

function Logger:info(...)
	if not self.active[Logger.Levels.Info] then
		return
	end
	log(Logger.Levels.Info, self, table.pack(...))
end

function Logger:debug(...)
	if not self.active[Logger.Levels.Debug] then
		return
	end
	log(Logger.Levels.Debug, self, table.pack(...))
end

function Logger:trace(...)
	if not self.active[Logger.Levels.Trace] then
		return
	end
	log(Logger.Levels.Trace, self, table.pack(...))
end

return Logger