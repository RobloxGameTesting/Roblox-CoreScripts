local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local AppCommonLib = require(parent.AppCommonLib)
local SocialCommon = require(parent.SocialCommon)

return (AppCommonLib.Signal.new())