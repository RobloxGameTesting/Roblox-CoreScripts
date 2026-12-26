local parent = script.Parent
local parent2 = parent.Parent
local PolicyProvider = require(parent2.PolicyProvider)
local Logger = require(parent2.Loggers).Logger

local UniversalAppPolicy = require(script.Parent.UniversalAppPolicy)

PolicyProvider.Logger:setParent(Logger)

return UniversalAppPolicy