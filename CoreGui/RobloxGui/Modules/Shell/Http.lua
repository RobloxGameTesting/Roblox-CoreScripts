local HttpService = game:GetService("HttpService")
local HttpRbxApiService = game:GetService("HttpRbxApiService")
local CorePackages = game:GetService("CorePackages")

local CoreGui = game:GetService("CoreGui")
local Modules = CoreGui.RobloxGui.Modules
local Utility = require(Modules.Shell.Utility)
local Url = require(CorePackages.Workspace.Packages.Http).Url

local Http = {}

local baseUrl = game:GetService("ContentProvider").BaseUrl:lower()
baseUrl = string.gsub(baseUrl, "/m.", "/www.")
baseUrl = string.gsub(baseUrl, "http://", "https://")

local assetGameBaseUrl = string.gsub(baseUrl, "https://www.", "https://assetgame.")
string.gsub(baseUrl, "https://www.", "https://accountsettings.")

Http.BaseUrl = baseUrl
Http.AssetGameBaseUrl = assetGameBaseUrl

local GetFStringAppLocationForAppPresence = require(Modules.Shell.Flags.GetFStringAppLocationForAppPresence)

local function decodeJSON(json) -- 6 equivalent calls inferred from this helper
	if json == nil or #json == 0 then
		return nil
	end

	local success, result = pcall(function()
		return HttpService:JSONDecode(json)
	end)
	if not success then
		return nil
	end

	return result
end

local function rbxGetAsync(p, flag) -- 19 equivalent calls inferred from this helper
	local success, result = pcall(function()
		return game:HttpGetAsync(p)
	end)

	if not success then
		return nil
	end

	if flag then
		return result
	end
	return decodeJSON(result) -- inferred equivalent call
end

local function rbxPostAsync(text, p, p2) -- 7 equivalent calls inferred from this helper
	local success, result = pcall(function()
		return game:HttpPostAsync(text, p, p2)
	end)

	if not success then
		return nil
	end
	return decodeJSON(result) -- inferred equivalent call
end

local function rbxApiGetAsync(key)
	local success, result = pcall(function()
		return HttpRbxApiService:GetAsync(key)
	end)

	if not success then
		return nil
	end
	return decodeJSON(result) -- inferred equivalent call
end

local function rbxApiPostAsync(key, value, p, options)
	local success, result = pcall(function()
		return HttpRbxApiService:PostAsync(key, value, p, options)
	end)

	if not success then
		return nil
	end
	return decodeJSON(result) -- inferred equivalent call
end

local function rbxApiPostAsyncFullUrl(text, json, default, applicationJson) -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return HttpRbxApiService:PostAsyncFullUrl(text, json, default, applicationJson)
	end)

	if not success then
		return nil
	end
	return decodeJSON(result) -- inferred equivalent call
end

local function rbxRequestInternal(p) -- 10 equivalent calls inferred from this helper
	local json
	local signal = Utility.Signal()
	local internal = HttpService:RequestInternal(p)

	internal:Start(function(flag, p)
		if flag and p.StatusCode ~= 401 and not (p.StatusCode < 200 or p.StatusCode >= 400) then
			json = decodeJSON(p.Body) -- inferred equivalent call
		end

		signal:fire()
	end)

	signal:wait()
	return json
end

local function buildServiceUrl(p) -- 10 equivalent calls inferred from this helper
	return string.gsub(baseUrl, "https://www.", "https://" .. p .. ".")
end

local function isStringNilOrEmpty(list): boolean -- 4 equivalent calls inferred from this helper
	return list == nil or #list == 0
end

function Http.GetCuratedSortAsync(a, b)
	return rbxGetAsync(string.format("%sgames/set?GameSetTargetId=%d&MaxRows=%d", baseUrl, a, b)) -- inferred equivalent call
end

function Http.GetCuratedSortByUrlAsync(p)
	return rbxGetAsync(p) -- inferred equivalent call
end

function Http.GetUserPlacesAsync(p, userId, p2)
	return rbxGetAsync(string.format( -- inferred equivalent call
		"%sgames/list-users-games-json?userid=%d&startIndex=%d&pageSize=%d",
		baseUrl,
		p2,
		p,
		userId
	))
end

function Http.SearchGamesAsync(p, p2, p3)
	return rbxGetAsync(string.format( -- inferred equivalent call
		"%sgames/list-json?keyword=%s&StartRows=%d&MaxRows=%d&filterByDeviceType=true",
		baseUrl,
		HttpService:UrlEncode(p3),
		p,
		p2
	))
end

function Http.GetGamesAsync(list)
	return rbxGetAsync(buildServiceUrl("games") .. "v1/games?universeIds=" .. table.concat(list, ",")) -- inferred equivalent call
end

function Http.PostExperienceGuidelines(universeId)
	return rbxRequestInternal({ -- inferred equivalent call
		Url = string.format(
			"%sexperience-guidelines-api/experience-guidelines/get-age-recommendation",
			buildServiceUrl("apis")
		),
		Method = "POST",
		Body = HttpService:JSONEncode({ universeId = universeId }),
		Headers = {
			["Content-Type"] = "application/json",
			Accept = "application/json",
		},
	})
end

function Http.GetGameIconIdAsync(p)
	return rbxGetAsync(baseUrl .. "places/icons/json?placeId=" .. tostring(p)) -- inferred equivalent call
end

function Http.GetGameVotesAsync(p)
	return rbxGetAsync(baseUrl .. "PlaceItem/GameDetailsVotingPanelJson?placeId=" .. tostring(p)) -- inferred equivalent call
end

function Http.GetRecommendedGamesAsync(p)
	return rbxGetAsync(baseUrl .. "Games/GetRecommendedGamesJson?currentPlaceId=" .. tostring(p)) -- inferred equivalent call
end

function Http.GetGameThumbnailsAsync(p)
	return rbxGetAsync(baseUrl .. "thumbnail/place-thumbnails?placeId=" .. tostring(p)) -- inferred equivalent call
end

function Http.GetBadgesForUniverseAsync(p, p2)
	local text = string.format("%sv1/universes/%d/badges?sortOrder=Asc&limit=100", buildServiceUrl("badges"), p) -- inferred equivalent call

	if p2 then
		text = string.format(text .. "&cursor=%s", p2)
	end
	return rbxGetAsync(text) -- inferred equivalent call
end

function Http.GetUserAwardedBadgesAsync(p, list)
	local text = table.concat(list, ",")
	return rbxGetAsync(string.format( -- inferred equivalent call
		"%sv1/users/%d/badges/awarded-dates?badgeIds=%s",
		buildServiceUrl("badges"), -- inferred equivalent call
		p,
		text
	))
end

function Http.PostFavoriteToggleAsync(p)
	return rbxPostAsync(baseUrl .. "favorite/toggle?assetID=" .. tostring(p), "favoriteToggle") -- inferred equivalent call
end

function Http.PostGameVoteAsync(a, b)
	return rbxPostAsync(baseUrl .. "voting/vote?assetId=" .. tostring(a) .. "&vote=" .. tostring(b), "vote") -- inferred equivalent call
end

function Http.RegisterAppPresence()
	local text = string.format("%s/v1/presence/register-app-presence", buildServiceUrl("presence"))

	local value = {
		location = GetFStringAppLocationForAppPresence(),
	}

	value = HttpService:JSONEncode(value)
	return rbxPostAsync(text, value) -- inferred equivalent call
end

function Http.GetCrossplayEnabledStatusAsync()
	return rbxRequestInternal({ -- inferred equivalent call
		Url = string.format(
			"%suser-settings-api/v1/user-settings?requestedUserSettings=xboxCrossPlayStatusIsEnabled",
			buildServiceUrl("apis")
		),
		Method = "GET",
	})
end

function Http.PostCrossplayStatusAsync(xboxCrossPlayStatusIsEnabled)
	return rbxRequestInternal({ -- inferred equivalent call
		Url = string.format("%suser-settings-api/v1/user-settings", buildServiceUrl("apis")),
		Method = "POST",
		Body = HttpService:JSONEncode({ xboxCrossPlayStatusIsEnabled = xboxCrossPlayStatusIsEnabled }),
		Headers = {
			["Content-Type"] = "application/json",
			Accept = "application/json",
		},
	})
end

function Http.GetRecommendedUsersndsAsync()
	return rbxGetAsync(string.format("%s/v1/recommended-users", buildServiceUrl("friends"))) -- inferred equivalent call
end

function Http.GetUsersPresenceAsync(userIds)
	local value = { userIds = userIds }
	value = HttpService:JSONEncode(value)
	return rbxPostAsync(string.format("%s/v1/presence/users", buildServiceUrl("presence")), value) -- inferred equivalent call
end

function Http.GetPlatformUserBalanceAsync()
	return rbxGetAsync(string.format("%sv1/user/currency", buildServiceUrl("economy"))) -- inferred equivalent call
end

function Http.GetTotalUserBalanceAsync()
	return rbxGetAsync(string.format("%sv1/user/currency", buildServiceUrl("economy"))) -- inferred equivalent call
end

function Http.GetUserOwnedPackagesAsync(player, value: number?)
	value = value or 1

	return rbxGetAsync( -- inferred equivalent call
		baseUrl .. "users/inventory/list-json?userId=" .. tostring(player) .. "&assetTypeId=" .. tostring(32)
			.. "&pageNumber=" .. tostring(value)
	)
end

function Http.GetCurrentlyWearingAsync(p)
	return rbxGetAsync(string.format( -- inferred equivalent call
		"%s/v1/users/%d/currently-wearing",
		buildServiceUrl("avatar"), -- inferred equivalent call
		p
	))
end

function Http.SetWearingAssetsAsync(assetIds)
	local body = { assetIds = assetIds }
	body = HttpService:JSONEncode(body)
	local url = string.format("%s/v1/avatar/set-wearing-assets", buildServiceUrl("avatar"))

	return rbxRequestInternal({ -- inferred equivalent call
		Url = url,
		Method = "POST",
		Body = body,
		Headers = { ["Content-Type"] = "application/json" },
	})
end

function Http.PurchaseProductAsync(player, expectedPrice, expectedSellerId, expectedCurrency)
	return rbxPostAsync( -- inferred equivalent call
		string.format("%s/v1/purchases/products/%d", buildServiceUrl("economy"), player), -- inferred equivalent call
		(HttpService:JSONEncode({
			expectedCurrency = expectedCurrency,
			expectedPrice = expectedPrice,
			expectedSellerId = expectedSellerId,
		}))
	)
end

function Http.MultiGetBundleDetailsAsync(list)
	local text = table.concat(list, ",")
	return rbxGetAsync(string.format("%sv1/bundles/details?bundleIds=%s", buildServiceUrl("catalog"), text)) -- inferred equivalent call
end

function Http.GetUserOwnedBundlesAsync(player, userId)
	local text = string.format(
		"%sv1/users/%s/bundles?sortOrder=Asc&limit=100",
		buildServiceUrl("catalog"), -- inferred equivalent call
		tostring(player)
	)

	if userId then
		text = string.format(text .. "&cursor=%s", userId)
	end
	return rbxGetAsync(text) -- inferred equivalent call
end

function Http.GetAssetThumbnailBatchAsync(list, p, p2)
	local formatString = buildServiceUrl("games") .. "v1/games/game-thumbnails?%s&height=" .. tostring(p2) -- inferred equivalent call
		.. "&width=" .. tostring(p)

	formatString = string.format(formatString, "imageTokens=" .. table.concat(list, "&imageTokens="))
	return rbxGetAsync(formatString) -- inferred equivalent call
end

function Http.ReportAbuseAsyncV2(
	data: string,
	data2: string,
	data3: string,
	data4: string,
	data5: string,
	data6: string,
	data7: string,
	data8: string,
	data9: string
)
	local value = {
		tags = {
			ENTRY_POINT = {
				valueList = { { data = data6 } },
			},
			SUBMITTER_USER_ID = {
				valueList = { { data = data } },
			},
			REPORT_TARGET_USER_ID = {
				valueList = { { data = data3 } },
			},
			REPORTED_ABUSE_CATEGORY = {
				valueList = { { data = data8 } },
			},
			REPORTED_ABUSE_VECTOR = {
				valueList = { { data = data7 } },
			},
			REPORTER_COMMENT = {
				valueList = { { data = data9 } },
			},
			REPORT_TARGET_ASSET_ID = {
				valueList = { { data = data2 } },
			},
			REPORT_TARGET_ASSET_NAME = {
				valueList = { { data = data4 } },
			},
			REPORT_TARGET_ASSET_DESCRIPTION = {
				valueList = { { data = data5 } },
			},
		},
	}
	local json = HttpService:JSONEncode(value)
	local text = Url.APIS_URL .. "abuse-reporting/v2/abuse-report"

	if json then
		return rbxApiPostAsyncFullUrl(text, json, Enum.ThrottlingPriority.Default, Enum.HttpContentType.ApplicationJson) -- inferred equivalent call
	end

	return nil
end

function Http.GetConsecutiveDaysLoggedInAsync()
	return rbxRequestInternal({ -- inferred equivalent call
		Url = string.format("%sv1/xbox/get-login-consecutive-days", buildServiceUrl("auth")),
		Method = "GET",
	})
end

function Http.IsValidUsername(list, list2)
	if isStringNilOrEmpty(list) or isStringNilOrEmpty(list2) then -- inferred equivalent call
		return
	end

	return rbxRequestInternal({ -- inferred equivalent call
		Url = string.format(
			"%sv2/usernames/validate?request.username=%s&request.birthday=%s",
			buildServiceUrl("auth"), -- inferred equivalent call
			HttpService:UrlEncode(list),
			list2
		),
		Method = "GET",
	})
end

function Http.IsValidPassword(list, list2)
	if isStringNilOrEmpty(list) or isStringNilOrEmpty(list2) then -- inferred equivalent call
		return
	end

	return rbxRequestInternal({ -- inferred equivalent call
		Url = string.format(
			"%sv2/passwords/validate?request.username=%s&request.password=%s",
			buildServiceUrl("auth"), -- inferred equivalent call
			HttpService:UrlEncode(list),
			HttpService:UrlEncode(list2)
		),
		Method = "GET",
	})
end

function Http.PostSponsoredGameClickAsync(p)
	return rbxPostAsync(string.format("%sv1/sponsored-games/click", buildServiceUrl("ads")), string.format('"%s"', p)) -- inferred equivalent call
end

function Http.GetUserVoteCountFromVotingApiAsync()
	return rbxRequestInternal({ -- inferred equivalent call
		Url = string.format("%svoting-api/user/get-vote-count?targetType=Place", buildServiceUrl("apis")),
		Method = "GET",
	})
end

function Http.CreateCrossDeviceLoginCode()
	return rbxPostAsync(string.format("%sauth-token-service/v1/login/create", buildServiceUrl("apis")), "") -- inferred equivalent call
end

function Http.CheckCrossDeviceLoginStatus(code, privateKey)
	return rbxRequestInternal({ -- inferred equivalent call
		Url = string.format("%sauth-token-service/v1/login/status", buildServiceUrl("apis")),
		Method = "POST",
		Body = HttpService:JSONEncode({
			code = code,
			privateKey = privateKey,
		}),
		Headers = {
			["Content-Type"] = "application/json",
			Accept = "application/json",
		},
	})
end

function Http.CancelCrossDeviceLogin(code)
	return rbxRequestInternal({ -- inferred equivalent call
		Url = string.format("%sauth-token-service/v1/login/cancel", buildServiceUrl("apis")),
		Method = "POST",
		Body = HttpService:JSONEncode({ code = code }),
		Headers = {
			["Content-Type"] = "application/json",
			Accept = "application/json",
		},
	})
end

return Http