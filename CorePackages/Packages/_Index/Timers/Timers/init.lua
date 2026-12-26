local parent = script.Parent

local Object = require(parent.Collections).Object

local makeTimerImpl = require(script.makeTimerImpl)
local makeIntervalImpl = require(script.makeIntervalImpl)

return Object.assign({}, makeTimerImpl(task.delay), makeIntervalImpl(task.delay))