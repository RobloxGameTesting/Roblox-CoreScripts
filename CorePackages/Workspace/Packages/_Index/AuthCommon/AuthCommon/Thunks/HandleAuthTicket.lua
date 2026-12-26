local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local GuiService = game:GetService("GuiService")

local NotificationType = require(parent.RobloxAppEnums).NotificationType
local Promise = require(parent.Promise)
local ExperienceService = require(parent.ExperienceService).ExperienceService
local GameParams = require(parent.ExperienceService).GameParams

local SharedFlags = require(parent.SharedFlags)
local FFlagEnableLuaAccountSwitch = SharedFlags.FFlagEnableLuaAccountSwitch

local FFlagLuaEnableLoginAndSignupDifferentiatedStatusValues = SharedFlags.FFlagLuaEnableLoginAndSignupDifferentiatedStatusValues
local FFlagGameJoinRatingContextParams = SharedFlags.FFlagGameJoinRatingContextParams

local AppStorageUtilities = require(AuthCommon.Utils.AppStorageUtilities)
local User = require(AuthCommon.Thunks.User)
local AccountSwitcherConstants = require(AuthCommon.Common.AccountSwitcherConstants)
local RedeemAuthenticationTicket = require(AuthCommon.Http.Requests.RedeemAuthenticationTicket)

local function castStringToInferredType(accountSwitchStartupQueryParam: string): boolean | number | string | nil -- 1 equivalent call inferred from this helper
	local number = tonumber(accountSwitchStartupQueryParam)

	if number then
		return number
	end

	if accountSwitchStartupQueryParam == "true" then
		return true
	elseif accountSwitchStartupQueryParam == "false" then
		return false
	end

	return accountSwitchStartupQueryParam
end

local function parsePlaceLauncherUrl(text: string?)
	if not text or text == "" then
		return {}
	end

	local text2 = text:gsub("%%(%x%x)", function(p)
		return string.char(tonumber(p, 16))
	end)

	local result = {}
	local _, finish = string.find(text2, "?")

	if not finish then
		return result
	end

	local text3 = string.sub(text2, finish + 1)

	for text4 in string.gmatch(text3, "[^&]+") do
		local match, match2 = string.match(text4, "([^=]+)=?(.*)")
		if match then
			result[match] = match2
		end
	end

	return result
end

return function(p, p2, text, callback, callback2)
	local redeemAuthenticationTicket = RedeemAuthenticationTicket(p, p2)
	local promise = redeemAuthenticationTicket:andThen(function(p)
		local accountSwitchStartupQueryParams = parsePlaceLauncherUrl(text)
		if FFlagGameJoinRatingContextParams or game:GetEngineFeature("ExperienceJoinLaunchContext") then
			accountSwitchStartupQueryParams.showedMaturityRating = nil
			accountSwitchStartupQueryParams.universeId = nil
		end

		local placeId = tonumber(accountSwitchStartupQueryParams.placeId)
		if placeId then
			local gameParams = GameParams.fromPlaceId(placeId)

			for k, accountSwitchStartupQueryParam in pairs(accountSwitchStartupQueryParams) do
				if k ~= "placeId" then
					gameParams[k] = castStringToInferredType(accountSwitchStartupQueryParam) -- inferred equivalent call
				end
			end

			local accountBlob = AppStorageUtilities.getAccountBlob()
			local flag = User.fromLocalStorage().userId ~= -1

			if FFlagEnableLuaAccountSwitch and (flag or accountBlob ~= "") then
				Promise.resolve(callback2()):andThen(function()
					local status
					if FFlagLuaEnableLoginAndSignupDifferentiatedStatusValues then
						status = AccountSwitcherConstants.AccountSwitcherSwitchedFromLoginStatus
					else
						status = AccountSwitcherConstants.AccountSwitcherSwitchedStatus
					end
					AppStorageUtilities.setAccountSwitchStatus(status)
					AppStorageUtilities.setAccountBlob(p.responseBody.accountBlob)
					AppStorageUtilities.setAccountSwitchStartupQueryParams(accountSwitchStartupQueryParams)
					AppStorageUtilities.flush()

					GuiService:BroadcastNotification("", NotificationType.DID_SWITCH_ACCOUNT)
				end, function(err)
					print("error: ", err)
				end)
			else
				return Promise.resolve(callback()):andThen(function()
					ExperienceService:LaunchExperience(gameParams, "AuthTicket", nil)
				end)
			end
		end

		return Promise.resolve()
	end, function(err)
		return Promise.reject(err)
	end)

	return promise
end