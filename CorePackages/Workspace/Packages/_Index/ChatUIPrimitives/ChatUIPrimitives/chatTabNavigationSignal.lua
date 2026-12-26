local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local AppCommonLib = require(parent.AppCommonLib)

return (AppCommonLib.Signal.new())