local AppDebug = script:FindFirstAncestor("AppDebug")
local parent = AppDebug.Parent
local LogTree = require(AppDebug.LogTree)
local Lumberyak = require(parent.Lumberyak)

local Levels = Lumberyak.Logger.Levels

local dict = {
	[Levels.Error] = "pink",
	[Levels.Warning] = "orange",
	[Levels.Info] = "yellow",
	[Levels.Debug] = "cyan",
	[Levels.Trace] = "green",
}

local dict2 = {
	[Levels.Error] = 1,
	[Levels.Warning] = 2,
	[Levels.Info] = 3,
	[Levels.Debug] = 4,
	[Levels.Trace] = 5,
}

local function maxLevelToGraphvizAttr(key) -- 1 equivalent call inferred from this helper
	local entry = dict[key]
	return entry and string.format(" fillcolor=%s style=filled", entry) or ""
end

local function getLevelRank(key) -- 2 equivalent calls inferred from this helper
	return dict2[key] or 0
end

local function maxLogLevel(p, maxLevel) -- 1 equivalent call inferred from this helper
	return getLevelRank(p) > getLevelRank(maxLevel) and p or maxLevel -- inferred equivalent call
end

local function dfsGraphviz(data, p)
	local text = ""
	local name = tostring(data.name)
	for _, sink in data.sinks do
		name ..= "\\n(sink: " .. tostring(sink.maxLevel) .. ")"
		p = maxLogLevel(p, sink.maxLevel) -- inferred equivalent call
	end
	local text2 = text .. string.format('"%s" [label="%s"%s];\n', data.name, name, maxLevelToGraphvizAttr(p)) -- inferred equivalent call
	for k, _ in data.children do
		text2 ..= string.format('"%s" -> "%s"\n', tostring(k.name), data.name)
		text2 ..= dfsGraphviz(k, p)
	end
	return text2
end

return function()
	local logger = LogTree.logger("*")
	return "digraph {\n" .. dfsGraphviz(logger) .. "}\n"
end