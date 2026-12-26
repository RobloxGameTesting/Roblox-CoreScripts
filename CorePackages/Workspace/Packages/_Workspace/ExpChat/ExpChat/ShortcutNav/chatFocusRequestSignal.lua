local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local AppCommonLib = require(parent.AppCommonLib)

return (AppCommonLib.Signal.new())