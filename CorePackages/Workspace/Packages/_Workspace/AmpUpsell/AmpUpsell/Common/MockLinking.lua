local AmpUpsell = script:FindFirstAncestor("AmpUpsell")
local parent = AmpUpsell.Parent
local Promise = require(parent.Promise)

local MockLinking = {}

MockLinking.__index = MockLinking

function MockLinking.new()
	return setmetatable({}, MockLinking)
end

function MockLinking:registerURL(_: string) end

function MockLinking:detectURL(_: string) end

function MockLinking:isInternalDlicEnabled(): boolean
	return false
end

function MockLinking:createInternalDlic(_: string, _: string): string
	return "mock-deeplink-id"
end

function MockLinking:detectDeeplinkIntent(_: string) end

function MockLinking:listenForLuaURLs(_) end

function MockLinking:stopListeningForLuaURLs() end

function MockLinking:openURL(lastOpenedURL: string)
	self.lastOpenedURL = lastOpenedURL
	return Promise.resolve(true)
end

function MockLinking:isURLRegistered(_: string)
	return Promise.resolve(true)
end

return MockLinking