local Globals = {}

local default = require(script.DEV).default
Globals.DEV = default

local removeTemporaryGlobals = require(script.graphql).removeTemporaryGlobals
Globals.removeTemporaryGlobals = removeTemporaryGlobals

local null = require(script.null)
local NULL = null.NULL
Globals.NULL = NULL

removeTemporaryGlobals()

return Globals