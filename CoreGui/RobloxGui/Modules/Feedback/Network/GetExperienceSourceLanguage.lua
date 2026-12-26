local CorePackages = game:GetService("CorePackages")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local Url = require(CorePackages.Workspace.Packages.CoreScriptsCommon).Url
local Promise = require(CorePackages.Packages.Promise)

local parent = script.Parent.Parent
local resolveSourceLanguageName = require(parent.Network.resolveSourceLanguageName)

local function requestJson(url) -- 1 equivalent call inferred from this helper
	return Promise.new(function(resolve, reject)
		HttpService:RequestInternal({
			Url = url,
			Method = "GET",
		}):Start(function(flag, p)
			if not flag then
				reject("Connection error")
			elseif p.StatusCode < 200 or p.StatusCode >= 400 then
				reject("Status code: " .. tostring(p.StatusCode))
			else
				local success, result = pcall(function()
					return HttpService:JSONDecode(p.Body)
				end)
				if success then
					resolve(result)
				else
					reject("Failed to decode response body")
				end
			end
		end)
	end)
end

return function()
	local localeId = Players.LocalPlayer.LocaleId

	local text = if localeId then localeId:gsub("-", "_") else ""

	local text2 = string.format("%sv1/locales?displayValueLocale=%s", Url.LOCALE_URL, text)

	local text3 = string.format("%sv1/source-language/games/%d", Url.GAME_INTERNATIONALIZATION_URL, game.GameId)

	return Promise.all({
		requestJson(text2), -- inferred equivalent call
		requestJson(text3),
	}):andThen(function(list)
		local item = list[1]
		local item2 = list[2]

		local sourceLanguageName = resolveSourceLanguageName(item.data, item2.languageCode)

		if sourceLanguageName == nil then
			return Promise.reject("Could not resolve source language name")
		end

		return sourceLanguageName
	end)
end