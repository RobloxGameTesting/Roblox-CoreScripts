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
local text7 = string.format("https://chat.%sv2", domain)
local text8 = string.format("https://create.%s", domain)
local text9 = string.format("https://friends.%sv1", domain)
local text10 = string.format("https://assetgame.%s", domain)
local text11 = string.format("https://games.%s", domain)
local text12 = string.format("https://notifications.%s", domain)
local text13 = string.format("https://presence.%sv1", domain)
local text14 = string.format("https://realtime.%s", domain)
local text15 = string.format("https://web.%s", domain)
local text16 = string.format("https://www.%s", domain)
local text17 = string.format("https://ads.%s", domain)
local text18 = string.format("https://followings.%s", domain)
local text19 = string.format("https://economy.%s", domain)
local text20 = string.format("https://thumbnails.%s", domain)
local text21 = string.format("https://accountsettings.%s", domain)
local text22 = string.format("https://premiumfeatures.%s", domain)
local locale = string.format("https://locale.%s", domain)
local text23 = string.format("https://badges.%s", domain)
local text24 = string.format("https://metrics.%sv1", domain)
local text25 = string.format("https://apis.rcs.%s", domain)
local text26 = string.format("https://discussions.%s", domain)
local text27 = string.gsub(baseUrlInformation, "http://", "https://")
local text28 = string.format("https://gameinternationalization.%s", domain)

local v = {
	DOMAIN = domain,
	PREFIX = prefix,
	BASE_URL = baseUrlInformation,
	BASE_URL_SECURE = text27,
	API_URL = text,
	APIS_URL = text2,
	AUTH_URL = text3,
	ACCOUNT_SETTINGS_URL = text4,
	AVATAR_URL = text5,
	CATALOG_URL = text6,
	CREATOR_HUB_URL = text8,
	GAME_URL = text11,
	GAME_ASSET_URL = text10,
	CHAT_URL = text7,
	FRIEND_URL = text9,
	PRESENCE_URL = text13,
	NOTIFICATION_URL = text12,
	REALTIME_URL = text14,
	WEB_URL = text15,
	WWW_URL = text16,
	ADS_URL = text17,
	FOLLOWINGS_URL = text18,
	ECONOMY_URL = text19,
	THUMBNAILS_URL = text20,
	BADGES_URL = text23,
	ACCOUNT_SETTINGS = text21,
	PREMIUM_FEATURES = text22,
	LOCALE = locale,
	METRICS_URL = text24,
	APIS_RCS_URL = text25,
	DISCUSSIONS_URL = text26,
	BLOG_URL = "https://blog.roblox.com/",
	CORP_URL = "https://corp.roblox.com/",
	GAME_I18N_URL = text28,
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
}

return createReadOnlyTable(v) -- inferred equivalent call