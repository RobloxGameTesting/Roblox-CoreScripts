local parent = script:FindFirstAncestor("UiShellEvents").Parent
local Logger = require(parent.Loggers).Logger
local logger = Logger.new(Logger, "UiShellEvents")

return logger