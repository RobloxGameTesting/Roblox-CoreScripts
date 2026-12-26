local ContentProvider = game:GetService("ContentProvider")

local function parseBaseUrlInformation()
	local baseUrl = ContentProvider.BaseUrl

	if baseUrl:sub(#baseUrl) ~= "/" then
		baseUrl ..= "/"
	end

	local _, finish = baseUrl:find("://")

	local start, finish2 = baseUrl:find("%.", finish + 1)
	local text = baseUrl:sub(finish + 1, start - 1)

	local baseUrlText = baseUrl:sub(finish2 + 1)

	return baseUrl, text, baseUrlText
end
local function preventTableModification(_, _, _)
	error("Attempt to modify read-only table")
end
local function createReadOnlyTable(p) -- 1 equivalent call inferred from this helper
	return setmetatable({}, {
		__index = p,
		__newindex = preventTableModification,
		__metatable = false,
	})
end

local baseUrlInformation, prefix, domain = parseBaseUrlInformation()

local text = string.format("https://api.%s", domain)
local text2 = string.format("https://apis.%s", domain)
local text3 = string.format("https://auth.%s", domain)
local text4 = string.format("https://accountsettings.%s", domain)
local text5 = string.format("https://avatar.%s", domain)
local text6 = string.format("https://catalog.%s", domain)
local text7 = string.format("https://create.%s", domain)
local text8 = string.format("https://inventory.%s", domain)
local text9 = string.format("https://chat.%sv2", domain)
local text10 = string.format("https://friends.%sv1", domain)
local text11 = string.format("https://users.%sv1", domain)
local text12 = string.format("https://assetgame.%s", domain)
local text13 = string.format("https://games.%s", domain)
local text14 = string.format("https://groups.%s", domain)
local text15 = string.format("https://notifications.%s", domain)
local text16 = string.format("https://presence.%sv1", domain)
local text17 = string.format("https://realtime.%s", domain)
local text18 = string.format("https://web.%s", domain)
local text19 = string.format("https://www.%s", domain)
local text20 = string.format("https://ads.%s", domain)
local text21 = string.format("https://adconfiguration.%s", domain)
local text22 = string.format("https://followings.%s", domain)
local text23 = string.format("https://economy.%s", domain)
local text24 = string.format("https://thumbnails.%s", domain)
local text25 = string.format("https://thumbnailsdelivery.%s", domain)
local text26 = string.format("https://accountsettings.%s", domain)
local text27 = string.format("https://premiumfeatures.%s", domain)
local locale = string.format("https://locale.%s", domain)
local text28 = string.format("https://badges.%s", domain)
local text29 = string.format("https://metrics.%sv1", domain)
local text30 = string.format("https://apis.rcs.%s", domain)
local text31 = string.format("https://discussions.%s", domain)
local text32 = string.format("https://contacts.%s", domain)
local text33 = string.format("https://search.%s", domain)
local text34 = string.format("https://static.%s", domain)
local text35 = string.format("https://gamesearchuitreatments.api.%s", domain)
local text36 = string.format("https://gameinternationalization.%s", domain)
local text37 = string.format("https://economycreatorstats.%s", domain)
local text38 = string.format("https://usermoderation.%s", domain)
local text39 = string.gsub(baseUrlInformation, "http://", "https://")
local text40 = string.format("https://voice.%s", domain)
local text41 = string.format("https://translations.%s", domain)
local text42 = string.format("https://twostepverification.%s", domain)
local text43 = string.format("https://privatemessages.%sv1", domain)

local text44 = text34
if domain == "roblox.com/" then
	text44 = string.gsub(text44, domain, "rbxcdn.com/")
end

local v = {
	DOMAIN = domain,
	PREFIX = prefix,
	BASE_URL = text39,
	BASE_URL_SECURE = text39,
	API_URL = text,
	APIS_URL = text2,
	AUTH_URL = text3,
	ACCOUNT_SETTINGS_URL = text4,
	AVATAR_URL = text5,
	CATALOG_URL = text6,
	CREATOR_HUB_URL = text7,
	INVENTORY_URL = text8,
	GAME_URL = text13,
	GAME_ASSET_URL = text12,
	GROUPS_URL = text14,
	CHAT_URL = text9,
	FRIEND_URL = text10,
	USERS_URL = text11,
	PRESENCE_URL = text16,
	NOTIFICATION_URL = text15,
	REALTIME_URL = text17,
	WEB_URL = text18,
	WWW_URL = text19,
	ADS_URL = text20,
	AD_CONFIGURATION_URL = text21,
	SEARCH_URL = text33,
	GAME_SEARCH_UI_TREATMENTS = text35,
	GAME_INTERNATIONALIZATION_URL = text36,
	FOLLOWINGS_URL = text22,
	ECONOMY_URL = text23,
	THUMBNAILS_URL = text24,
	THUMBNAILSDELIVERY_URL = text25,
	BADGES_URL = text28,
	ACCOUNT_SETTINGS = text26,
	PREMIUM_FEATURES = text27,
	LOCALE = locale,
	METRICS_URL = text29,
	APIS_RCS_URL = text30,
	DISCUSSIONS_URL = text31,
	CONTACTS_URL = text32,
	STATIC_URL = text34,
	STATIC_CDN_URL = text44,
	BLOG_URL = "https://blog.roblox.com/",
	CORP_URL = "https://corp.roblox.com/",
	STORE_URL = "https://www.amazon.com/roblox",
	ECNOMY_CREATOR_STATS = text37,
	USER_MODERATION_URL = text38,
	VOICE_URL = text40,
	TRANSLATIONS_URL = text41,
	TWOSTEPVERIFICATION_URL = text42,
	PRIVATEMESSAGES_URL = text43,
	getUserProfileUrl = function(p, userId): string
		return string.format("%susers/%s/profile", p.BASE_URL, userId)
	end,

	getUserFriendsUrl = function(p, userId): string
		return string.format("%susers/%s/friends", p.BASE_URL, userId)
	end,

	getUserInventoryUrl = function(p, userId): string
		return string.format("%susers/%s/inventory", p.BASE_URL, userId)
	end,

	getPlaceDefaultThumbnailUrl = function(p, p2, p3, p4): string
		return string.format(
			"%sThumbs/Asset.ashx?width=%d&height=%d&assetId=%s&ignorePlaceMediaItems=true",
			p.BASE_URL,
			p3,
			p4,
			tostring(p2)
		)
	end,

	isVanitySite = function(p): boolean
		return p.PREFIX ~= "www"
	end,

	makeQueryString = function(_, items): string
		local texts = {}

		for k, item in pairs(items) do
			if item ~= nil then
				if type(item) == "table" then
					for i = 1, #item do
						table.insert(texts, k .. "=" .. item[i])
					end
				else
					table.insert(texts, k .. "=" .. tostring(item))
				end
			end
		end

		return table.concat(texts, "&")
	end,

	stripHttpsAndTrailingSlash = function(text: string)
		return (string.gsub(string.gsub(text, "^https://", ""), "/*$", ""))
	end,
}

return createReadOnlyTable(v) -- inferred equivalent call