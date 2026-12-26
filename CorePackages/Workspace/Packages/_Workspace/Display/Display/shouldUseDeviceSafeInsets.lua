local parent = script.Parent
local parent2 = parent.Parent
local SharedFlags = require(parent2.SharedFlags)

return SharedFlags.FFlagLuaAppUseDeviceSafeInsetsForAppContainer and SharedFlags.FFlagLuaAppSupportDeviceSafeInsets