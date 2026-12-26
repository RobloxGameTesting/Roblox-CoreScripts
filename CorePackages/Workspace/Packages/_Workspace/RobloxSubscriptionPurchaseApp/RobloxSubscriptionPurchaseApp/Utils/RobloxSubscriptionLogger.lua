local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent
local Logger = require(parent.Loggers).Logger
local HttpService = game:GetService("HttpService")

local function debug(value)
	Logger:debug(HttpService:JSONEncode(value))
end
local function info(value)
	Logger:info(HttpService:JSONEncode(value))
end
local function warn(value)
	Logger:warn(HttpService:JSONEncode(value))
end
local function error(value)
	Logger:error(HttpService:JSONEncode(value))
end

return {
	debug = debug,
	info = info,
	warn = warn,
	error = error,
}