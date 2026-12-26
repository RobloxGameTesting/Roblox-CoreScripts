local Url = {}

local ContentProvider = game:GetService("ContentProvider")

local function getBaseDomain(baseUrl) -- 1 equivalent call inferred from this helper
	local _, finish = baseUrl:find("%.")
	local baseDomain = baseUrl:sub(finish + 1)

	if baseDomain:sub(-1) ~= "/" then
		baseDomain ..= "/"
	end
	return baseDomain
end

local BaseUrl = ContentProvider.BaseUrl
local baseDomain = getBaseDomain(BaseUrl) -- inferred equivalent call

local text = string.format("https://games.%s", baseDomain)
local text2 = string.format("https://apis.rcs.%s", baseDomain)
local text3 = string.format("https://apis.%s", baseDomain)
local text4 = string.format("https://accountsettings.%s", baseDomain)
local text5 = string.format("https://gameinternationalization.%s", baseDomain)
local text6 = string.format("https://locale.%s", baseDomain)
local text7 = string.format("https://users.%s", baseDomain)
local text8 = string.format("https://catalog.%s", baseDomain)
local text9 = string.format("https://create.%s", baseDomain)
local text10 = string.format("https://develop.%s", baseDomain)

local texts = {
	GAME_URL = text,
	RCS_URL = text2,
	APIS_URL = text3,
	ACCOUNT_SETTINGS_URL = text4,
	GAME_INTERNATIONALIZATION_URL = text5,
	LOCALE_URL = text6,
	ROLES_URL = text7,
	CATALOG_URL = text8,
	CREATE_URL = text9,
	DEVELOP_URL = text10,
}

setmetatable(Url, {
	__newindex = function(self, _, _) end,
	__index = function(self, key)
		return texts[key]
	end,
})

return Url