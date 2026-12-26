local ProfileQRCode = script:FindFirstAncestor("ProfileQRCode")
local parent = ProfileQRCode.Parent
local Http = require(parent.Http)
local configuredRoduxNetworking = require(script.Parent.configuredRoduxNetworking)

local function fn(callback, _)
	return callback(Http.Url.FRIEND_URL):path("my"):path("friends"):path("refresh-qr-session"):body({})
end

local function fn2(configuredRoduxNetworking)
	return configuredRoduxNetworking.POST(script.Name, fn)
end

return fn2(configuredRoduxNetworking)