local CollectionViews = script:FindFirstAncestor("CollectionViews")
local parent = CollectionViews.Parent

local JestConfigs = require(parent.Dev.JestConfigs)

return JestConfigs.createBenchmarkConfig("CollectionViewsBenchmarks")