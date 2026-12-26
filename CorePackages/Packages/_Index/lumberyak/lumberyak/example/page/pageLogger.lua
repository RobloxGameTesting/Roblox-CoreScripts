local Logger = require(script.Parent.Parent.Parent.Logger)
local logger = Logger.new()
logger:setContext({ foo = "foo" })
return logger