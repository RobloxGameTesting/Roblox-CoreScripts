local parent = script.Parent.Parent
local Lumberyak = require(parent.Lumberyak)

local defineFastFlag = game:DefineFastFlag("RoactPolicyLoggerName", false)

if defineFastFlag then
	return (Lumberyak.Logger.new(nil, "LuaRoactPolicyProvider"))
end
local logger = Lumberyak.Logger.new()

return logger