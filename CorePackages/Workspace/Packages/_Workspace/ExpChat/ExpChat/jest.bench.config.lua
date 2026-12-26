local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local JestConfigs = require(parent.Dev.JestConfigs)

return JestConfigs.createBenchmarkConfig("ExpChatBenchmarks")