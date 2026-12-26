local parent = script.Parent.Parent.Parent
local parent2 = script.Parent.Parent

local inGameMenu = parent.InGameMenu
local Url = require(inGameMenu.Network.Url)
local Constants = require(parent2.Resources.Constants)
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local CorePackages = game:GetService("CorePackages")
local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Promise = InGameMenuDependencies.Promise
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local GetFFlagEnableSendImageFeedbackToBackend = require(RobloxGui.Modules.Flags.GetFFlagEnableSendImageFeedbackToBackend)

local function request(p, resolve, reject) -- 1 equivalent call inferred from this helper
	return HttpService:RequestInternal(p):Start(function(flag, p)
		if flag then
			resolve()
		else
			reject(tostring(p.StatusMessage))
		end
	end)
end

return function(contentType, value, value2, externalId, value3, comments, reasonType)
	local value4

	if GetFFlagEnableSendImageFeedbackToBackend() then
		local kind = Constants.ServiceSourceType.InGameTranslations

		if externalId == "" or externalId == nil then
			externalId = "UID_" .. game.GameId
			kind = Constants.ServiceSourceType.InGameTranslationsNoEntryId
		end

		if contentType == Constants.ContentType.Image then
			kind = Constants.ServiceSourceType.InGameUniverseAndImageAsset
		end

		local translation = {
			ContentType = contentType,
			Value = value2,
		}
		if contentType == Constants.ContentType.Image and (value2 == nil or value2 == "") then
			translation = nil
		end

		value4 = {
			LocalizationFeedback = {
				FeedbackTarget = {
					ServiceSource = {
						Type = kind,
						ExternalId = externalId,
					},
					Source = {
						ContentType = contentType,
						Value = value,
					},
					Translation = translation,
				},

				Locale = if Players.LocalPlayer.LocaleId then Players.LocalPlayer.LocaleId:gsub("-", "_") else "",
				ReasonType = reasonType,
				Suggestion = {
					ContentType = Constants.ContentType.Text,
					Value = value3,
				},
				Comments = comments,
			},
		}
	else
		local kind = 1

		if externalId == "" or externalId == nil then
			externalId = "UID_" .. game.GameId
			kind = 2
		end

		value4 = {
			LocalizationFeedback = {
				FeedbackTarget = {
					ServiceSource = {
						Type = kind,
						ExternalId = externalId,
					},
					Source = {
						ContentType = 1,
						Value = value,
					},
					Translation = {
						ContentType = 1,
						Value = value2,
					},
				},
				Locale = if Players.LocalPlayer.LocaleId then Players.LocalPlayer.LocaleId:gsub("-", "_") else "",
				ReasonType = reasonType,
				Suggestion = {
					ContentType = 1,
					Value = value3,
				},
				Comments = comments,
			},
		}
	end

	local url = string.format("%sfeedback-api/v1/feedback/create-localization", Url.APIS_URL)

	local v = {
		Url = url,
		Method = "POST",
		Body = HttpService:JSONEncode(value4),
		Headers = {
			["Content-Type"] = "application/json",
			Accept = "application/json",
		},
	}

	return Promise.new(function(resolve, reject)
		spawn(function()
			request(v, resolve, reject) -- inferred equivalent call
		end)
	end)
end