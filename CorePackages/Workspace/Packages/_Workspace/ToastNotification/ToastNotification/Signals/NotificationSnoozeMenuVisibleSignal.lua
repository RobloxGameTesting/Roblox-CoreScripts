local parent = script.Parent.Parent
local dependencies = require(parent.dependencies)
local Signal = dependencies.Signal

return Signal.new()