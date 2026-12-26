local Logger = require(game.LoadedCode.Packages.Lumberyak.Logger)

local function timeit(callback, callback2): number
	local result = callback()

	local startTime = tick()
	for _ = 1, 2_000_000 do
		callback2(result)
	end
	return (tick() - startTime) / 2_000_000
end

local function callSimple(object)
	object:info("foo")
end

local function callInterp(object)
	object:info("foo {}", 2)
end

local function simple()
	local sum = 0
	local v = {
		maxLevel = Logger.Levels.Info,
		log = function(_, _, p)
			sum += p.number
		end,
	}

	local logger = Logger.new()
	logger:setContext({ number = 1 })
	logger:addSink(v)
	return logger
end

local function empty()
	return {
		info = function() end,
	}
end

local function off()
	local sum = 0
	local v = {
		maxLevel = Logger.Levels.Error,
		log = function(_, _, p)
			sum += p.number
		end,
	}

	local logger = Logger.new()
	logger:setContext({ number = 1 })
	logger:addSink(v)
	return logger
end

local function short()
	local sum = 0
	local v = {
		maxLevel = Logger.Levels.Info,
		log = function(_, _, p)
			sum += p.number
		end,
	}

	local logger = Logger.new()
	local result = logger:new()
	logger:setContext({ number = 1 })
	logger:addSink(v)
	return result
end

local function long()
	local sum = 0
	local v = {
		maxLevel = Logger.Levels.Info,
		log = function(_, _, p)
			sum += p.number
		end,
	}

	local logger = Logger.new()
	logger:setContext({ number = 1 })
	logger:addSink(v)
	local result = logger:new()
	local result2 = result:new()
	local result3 = result2:new()
	local result4 = result3:new()
	return result4
end

local function many()
	local sum = 0
	local v = {
		maxLevel = Logger.Levels.Error,
		log = function(_, _, p)
			sum += p.number
		end,
	}
	local v2 = {
		maxLevel = Logger.Levels.Warning,
		log = function(_, _, p)
			sum += p.number
		end,
	}
	local v3 = {
		maxLevel = Logger.Levels.Info,
		log = function(_, _, p)
			sum += p.number
		end,
	}
	local v4 = {
		maxLevel = Logger.Levels.Debug,
		log = function(_, _, p)
			sum += p.number
		end,
	}
	local v5 = {
		maxLevel = Logger.Levels.Trace,
		log = function(_, _, p)
			sum += p.number
		end,
	}

	local logger = Logger.new()
	logger:setContext({ number = 1 })
	logger:addSink(v)
	logger:addSink(v2)
	logger:addSink(v3)
	logger:addSink(v4)
	logger:addSink(v5)
	return logger
end

local timeit2 = timeit(empty, callSimple)
local timeit3 = timeit(empty, callInterp)

local v = {
	["Log level off"] = off,
	["Simple logger"] = simple,
	["Short chain"] = short,
	["Long chain"] = long,
	["Many sinks"] = many,
}

local function fmt(p, p2, p3) -- 2 equivalent calls inferred from this helper
	print(string.format("%-40s %0.3e [%0.4fx]", p .. " - " .. p2, p3, p3 / timeit2))
end

print(string.format("%-40s %0.3e [%0.4fx]", "Empty function - Simple", timeit2, timeit2 / timeit2))
print(string.format("%-40s %0.3e [%0.4fx]", "Empty function - Interpolation", timeit3, timeit3 / timeit2))

for k, callback in pairs(v) do
	local timeit4 = timeit(callback, callSimple)
	fmt(k, "Simple", timeit4) -- inferred equivalent call

	fmt(k, "Interpolation", timeit(callback, callInterp)) -- inferred equivalent call
end