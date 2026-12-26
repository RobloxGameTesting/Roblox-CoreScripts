local parent = script.Parent
local FFlagLuaAppSupportInterestTagCatcher = require(parent.SharedFlags).FFlagLuaAppSupportInterestTagCatcher

local UserSignalTypes = require(script.UserSignalTypes)
local PostSendUserSignals = require(script.PostSendUserSignals)

return {
	PostSendUserSignal = require(script.PostSendUserSignal),
	PostSendUserSignals = if FFlagLuaAppSupportInterestTagCatcher then PostSendUserSignals else nil,
	UserSignalTypes = UserSignalTypes,
	["jest.config"] = script["jest.config"],
}