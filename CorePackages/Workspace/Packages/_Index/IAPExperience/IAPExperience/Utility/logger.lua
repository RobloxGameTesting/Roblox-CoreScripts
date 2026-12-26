local parent = script.Parent.Parent.Parent
local Logger = require(parent.Loggers).Logger
local HttpService = game:GetService("HttpService")

local function attachPackageName(p) -- 4 equivalent calls inferred from this helper
	if not p then
		p = {}
	end
	p.packageName = "IAPExperience"
	return p
end

local function debug(p)
	Logger:debug(HttpService:JSONEncode(attachPackageName(p))) -- inferred equivalent call
end
local function info(p)
	Logger:info(HttpService:JSONEncode(attachPackageName(p))) -- inferred equivalent call
end
local function warn(p)
	Logger:warn(HttpService:JSONEncode(attachPackageName(p))) -- inferred equivalent call
end
local function error(p)
	Logger:error(HttpService:JSONEncode(attachPackageName(p))) -- inferred equivalent call
end

return {
	debug = debug,
	info = info,
	warn = warn,
	error = error,
}