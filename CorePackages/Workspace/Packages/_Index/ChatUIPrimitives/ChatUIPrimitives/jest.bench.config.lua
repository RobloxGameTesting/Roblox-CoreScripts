local parent = script.Parent
local parent2 = parent.Parent

local JestConfigs = require(parent2.Dev.JestConfigs)

return JestConfigs.createBenchmarkConfig("ChatUIPrimitivesBenchmarks")