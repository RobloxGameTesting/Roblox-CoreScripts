local ContentProvider = game:GetService("ContentProvider")

local baseUrl = ContentProvider.BaseUrl
baseUrl = string.gsub(baseUrl, ".*://", "")
baseUrl = string.gsub(baseUrl, "/.*", "")
baseUrl = string.gsub(baseUrl, "^www%.", "")

local UrlBase = {}

function UrlBase.new(name, params)
	assert(type(name) == "string", "UrlBase.new: `name` should be a string")
	if params == nil then
		params = {}
	end
	if type(params) == "number" or type(params) == "string" then
		params = { version = params }
	end
	assert(type(params) == "table", "UrlBase.new: `params` should be a table")
	local proto = params.proto
	local version = params.version
	local path = params.path
	if proto == nil then
		if params.secure == false then
			proto = "http"
		else
			proto = "https"
		end
	end
	local text = proto
	if #proto > 0 then
		text ..= "://"
	end
	text ..= name
	if #name > 0 then
		text ..= "."
	end
	text ..= baseUrl
	if version ~= nil and #tostring(version) > 0 then
		text ..= "/v" .. tostring(version)
	end
	if path ~= nil and #path > 0 then
		text ..= "/" .. path
	end
	return text
end

local flag = string.sub(baseUrl, -6) == "qq.com"

UrlBase.API = UrlBase.new("api")
UrlBase.APIS = UrlBase.new("apis")
UrlBase.APIS_RBXCDN = "https://apis.rbxcdn.com"
UrlBase.AUTH = UrlBase.new("auth")
UrlBase.CHAT = UrlBase.new("chat")
UrlBase.CREATE = UrlBase.new("create")
UrlBase.FRIENDS = UrlBase.new("friends", 1)
UrlBase.ASSETGAME = UrlBase.new("assetgame")
UrlBase.GAMES = UrlBase.new("games", 1)
UrlBase.NOTIFICATION = UrlBase.new("notification", 2)
UrlBase.NOTIFICATIONS = UrlBase.new("notifications", 2)
UrlBase.PRESENCE = UrlBase.new("presence", 1)
UrlBase.REALTIME = UrlBase.new("realtime")
UrlBase.WEB = UrlBase.new("web")
UrlBase.WWW = UrlBase.new("www")
UrlBase.ADS = UrlBase.new("ads", 1)
UrlBase.ADCONFIGURATION = UrlBase.new("adconfiguration", 2)
UrlBase.FOLLOWINGS = UrlBase.new("followings", 1)
UrlBase.PREMIUM = UrlBase.new("premiumfeatures", 1)
UrlBase.BLOG = "https://blog.roblox.com"
UrlBase.CORP = flag and "https://roblox.qq.com" or "https://corp.roblox.com"
UrlBase.USERMODERATION = UrlBase.new("usermoderation")
UrlBase.ACCOUNTINFORMATION = UrlBase.new("accountinformation", 1)

UrlBase.ACCOUNTSETTINGS = UrlBase.new("accountsettings")
UrlBase.BADGES = UrlBase.new("badges", 1)
UrlBase.INVENTORY = UrlBase.new("inventory", 1)
UrlBase.CATALOG = UrlBase.new("catalog", 1)

UrlBase.AVATAR = UrlBase.new("avatar", 1)

UrlBase.MOBILENAV = "roblox://navigation"
UrlBase.APPSFLYER = "https://ro.blox.com"

return UrlBase