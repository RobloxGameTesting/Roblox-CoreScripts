local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Url = require(CorePackages.Workspace.Packages.CoreScriptsCommon).Url
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Utility = require(RobloxGui.Modules.Settings.Utility)
local result = require(CorePackages.Workspace.Packages.CoreScriptsInitializer).CoreLogger:new(script.Name)

local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local ugcLocaleFromGameJoinEnabled = game:GetEngineFeature("UgcLocaleFromGameJoinEnabled")

local experienceSettingsLocaleIds = {
	sq = "sq_al",
	ar = "ar_001",
	bn = "bn_bd",
	nb = "nb_no",
	bs = "bs_ba",
	bg = "bg_bg",
	my = "my_mm",
	["zh-hans"] = "zh_cn",
	["zh-hant"] = "zh_tw",
	hr = "hr_hr",
	cs = "cs_cz",
	da = "da_dk",
	nl = "nl_nl",
	en = "en_us",
	et = "et_ee",
	fil = "fil_ph",
	fi = "fi_fi",
	fr = "fr_fr",
	ka = "ka_ge",
	de = "de_de",
	el = "el_gr",
	hi = "hi_in",
	hu = "hu_hu",
	id = "id_id",
	it = "it_it",
	ja = "ja_jp",
	kk = "kk_kz",
	km = "km_kh",
	ko = "ko_kr",
	lv = "lv_lv",
	lt = "lt_lt",
	ms = "ms_my",
	pl = "pl_pl",
	pt = "pt_br",
	ro = "ro_ro",
	ru = "ru_ru",
	sr = "sr_rs",
	si = "si_lk",
	sk = "sk_sk",
	sl = "sl_sl",
	es = "es_es",
	sv = "sv_se",
	th = "th_th",
	tr = "tr_tr",
	uk = "uk_ua",
	vi = "vi_vn",
}

return function(state, p, callback)
	local foundKey = 1
	local selectionIndex = 1
	local flag = false

	local experienceSettingsLocaleId
	local text = Players.LocalPlayer.LocaleId:gsub("-", "_")
	local v
	local localesByName = {}
	local keys = {}

	local valuesByKey = {}
	local localesById = {}

	local dict = {}

	local currentLocales = {}

	local url = Url.LOCALE_URL
		.. string.format("v1/locales?displayValueLocale=%s", Players.LocalPlayer.LocaleId:gsub("-", "_"))
	local internal = HttpService:RequestInternal({
		Url = url,
		Method = "GET",
	})

	local url2 = Url.GAME_INTERNATIONALIZATION_URL .. string.format("v1/source-language/games/%d", game.GameId)
	local httpServiceInternal = HttpService:RequestInternal({
		Url = url2,
		Method = "GET",
	})

	local url3 = Url.GAME_INTERNATIONALIZATION_URL
		.. string.format("v1/supported-languages/games/%d/in-experience-language-selection", game.GameId)
	local internal2 = HttpService:RequestInternal({
		Url = url3,
		Method = "GET",
	})

	local url4 = Url.GAME_INTERNATIONALIZATION_URL
		.. string.format("v1/user-localization-settings/universe/%d", game.GameId)
	local internal3 = HttpService:RequestInternal({
		Url = url4,
		Method = "GET",
	})

	local function tryGetErrorMessage(flag, p) -- 5 equivalent calls inferred from this helper
		local statusCode
		if not flag or not p or not p.StatusCode then
			statusCode = "Connection error"
		elseif p.StatusCode == 401 then
			statusCode = "Unauthorized"
		elseif p.StatusCode < 200 or p.StatusCode >= 400 then
			statusCode = p.StatusCode
		end
		return statusCode
	end

	local function createSessionDormantLanguageSwitcherRow()
		state.LanguageSelectorFrame, state.LanguageSelectorLabel, state.LanguageSelectorMode = Utility:AddNewRow(
			state,
			RobloxTranslator:FormatByKey("Feature.SettingsHub.LanguageSelection.SettingLabel"),
			"DropDown",
			{ RobloxTranslator:FormatByKey("Feature.SettingsHub.LanguageSelection.Unavailable") },
			1
		)
		state.LanguageSelectorMode:SetInteractable(false)
		state.LanguageSelectorFrame.LayoutOrder = p.LanguageSelectorFrame
	end

	local function userExperienceLanguageSettingsCallback(success, userId) -- 1 equivalent call inferred from this helper
		if not success then
			if userId == nil then
				userId = "Execution path did not set earliest error to non-nil value."
			end

			result:warning(
				"GameSettings language selector initialization failed to get all required information; defaulting to player locale and disabling language selection toggle. Earliest error message: "
					.. userId
			)

			createSessionDormantLanguageSwitcherRow()
		else
			local flag2 = false

			for _, key in keys do
				if key == v then
					flag2 = true
				end

				if key ~= experienceSettingsLocaleId then
					table.insert(currentLocales, valuesByKey[key].localeName)
				end
			end

			table.sort(currentLocales)

			local flag3 = true

			if experienceSettingsLocaleId == nil or valuesByKey[experienceSettingsLocaleId].localeName == nil then
				flag3 = false
			end

			if not flag3 then
				createSessionDormantLanguageSwitcherRow()
				return
			end

			table.insert(
				currentLocales,
				1,
				valuesByKey[experienceSettingsLocaleId].localeName .. " (Original)"
			)

			if flag2 == true then
				for k, currentLocale in currentLocales do
					if k ~= 1 and localesByName[currentLocale] == v then
						foundKey = k
						selectionIndex = k
					end
				end
			end

			state.LanguageSelectorFrame, state.LanguageSelectorLabel, state.LanguageSelectorMode = Utility:AddNewRow(
				state,
				RobloxTranslator:FormatByKey("Feature.SettingsHub.LanguageSelection.SettingLabel"),
				"DropDown",
				currentLocales,
				foundKey
			)
			state.LanguageSelectorFrame.LayoutOrder = p.LanguageSelectorFrame

			if not ugcLocaleFromGameJoinEnabled then
				if foundKey == 1 then
					LocalPlayer:SetExperienceSettingsLocaleId(experienceSettingsLocaleId)
				else
					local experienceSettingsLocaleId2 = localesByName[currentLocales[foundKey]]
					LocalPlayer:SetExperienceSettingsLocaleId(experienceSettingsLocaleId2)
				end
			end

			state.LanguageSelectorMode.CurrentLocale = state.LanguageSelectorMode.DropDownFrame.DropDownFrameTextLabel.Text

			local function toggleTranslation(key)
				state.LanguageSelectorMode:SetInteractable(false)

				local localeId
				if key == 1 and valuesByKey[experienceSettingsLocaleId] ~= nil then
					localeId = valuesByKey[experienceSettingsLocaleId].localeId
				else
					localeId = valuesByKey[localesByName[currentLocales[key]]].localeId
				end

				local currentLocale = state.LanguageSelectorMode.CurrentLocale
				local currentLocale2 = currentLocales[key]
				if currentLocale ~= currentLocale2 then
					state.LanguageSelectorMode.CurrentLocale = currentLocale2
					callback("experience_locale", currentLocale, currentLocale2)
				end

				local value = {
					settingValue = {
						settingType = "SupportedLocale",
						settingTargetId = localeId,
					},
				}

				local url = Url.GAME_INTERNATIONALIZATION_URL
					.. string.format("v1/user-localization-settings/universe/%d", game.GameId)
				local internal = HttpService:RequestInternal({
					Url = url,
					Method = "POST",
					Headers = { ["Content-Type"] = "application/json" },
					Body = HttpService:JSONEncode(value),
				})

				local function userExperienceLanguageSettingsUpdateCallback(flag4, errorMessage) -- 3 equivalent calls inferred from this helper
					if flag4 then
						selectionIndex = key
						if key == 1 then
							LocalPlayer:SetExperienceSettingsLocaleId(experienceSettingsLocaleId)
						else
							local experienceSettingsLocaleId2 = localesByName[currentLocales[key]]
							LocalPlayer:SetExperienceSettingsLocaleId(experienceSettingsLocaleId2)
						end
					else
						result:warning(
							"Request to update user experience language status failed, keeping language toggle disabled for the remainder of the session. Error: "
								.. errorMessage
						)

						flag = true
						state.LanguageSelectorMode:SetSelectionIndex(selectionIndex)
					end

					state.LanguageSelectorMode:SetInteractable(true)
				end

				if RunService:IsStudio() then
					userExperienceLanguageSettingsUpdateCallback(true) -- inferred equivalent call
				elseif flag then
					flag = false
					userExperienceLanguageSettingsUpdateCallback(true) -- inferred equivalent call
				elseif localeId == nil then
					userExperienceLanguageSettingsUpdateCallback(false) -- inferred equivalent call
				else
					internal:Start(function(p, p2)
						local flag = false

						local errorMessage = tryGetErrorMessage(p, p2) -- inferred equivalent call
						if errorMessage ~= nil then
							errorMessage = "User Experience Language Settings Update Request: " .. errorMessage
							result:warning(
								"GameSettings language selector toggle: Failed to update user experience language status from GameInternationalization API for "
									.. url .. " with error message: " .. errorMessage
							)
						else
							result:info(
								"User Experience Language Settings Update Request: "
									.. "Succeeded with code - " .. p2.StatusCode
							)
							flag = true
						end
						userExperienceLanguageSettingsUpdateCallback(flag, errorMessage)
					end)
				end
			end

			state.LanguageSelectorMode.IndexChanged:connect(toggleTranslation)
		end
	end

	local function experienceSourceLanguageCallback(flag, p) -- 2 equivalent calls inferred from this helper
		if flag then
			internal3:Start(function(p, p2)
				local success = false

				local v2 = tryGetErrorMessage(p, p2) -- inferred equivalent call
				if v2 ~= nil then
					v2 = "User Experience Language Setting Get Request: " .. v2
				else
					success, v2 = pcall(function()
						local decoded = HttpService:JSONDecode(p2.Body)
						local userUniverseLocalizationSettingValue = decoded.userUniverseLocalizationSettingValue
						if userUniverseLocalizationSettingValue == nil then
							v = text
							return
						end

						local settingTargetId = userUniverseLocalizationSettingValue.settingTargetId
						local settingType = userUniverseLocalizationSettingValue.settingType
						if settingTargetId == nil then
							v = text
						end

						if settingType == "SourceOrTranslation" then
							if settingTargetId == 1 then
								v = experienceSettingsLocaleId
							else
								v = text
							end
						elseif settingType == "LanguageFamily" then
							if dict[settingTargetId] == nil then
								v = text
							else
								v = localesById[dict[settingTargetId]]
							end
						elseif settingType == "SupportedLocale" then
							if localesById[settingTargetId] == nil then
								v = text
							else
								v = localesById[settingTargetId]
							end
						end
					end)
				end
				if not success then
					result:warning(
						"GameSettings language selector initialization: Failed to get response from GameInternationalization API for "
							.. url4 .. " with error message: " .. v2
					)
				end
				userExperienceLanguageSettingsCallback(success, v2)
			end)
		else
			userExperienceLanguageSettingsCallback(false, p) -- inferred equivalent call
		end
	end

	local function experienceSupportedLanguagesCallback(p, p2) -- 2 equivalent calls inferred from this helper
		if p then
			httpServiceInternal:Start(function(p3, p4)
				local success = false

				local v = tryGetErrorMessage(p3, p4) -- inferred equivalent call
				if v ~= nil then
					v = "Experience Source Language Request: " .. v
				else
					success, v = pcall(function()
						local decoded = HttpService:JSONDecode(p4.Body)

						local languageCode = decoded.languageCode
						experienceSettingsLocaleId = experienceSettingsLocaleIds[languageCode]
					end)
				end
				if not success then
					result:warning(
						"GameSettings language selector initialization: Failed to get response from GameInternationalization API for "
							.. url2 .. " with error message: " .. v
					)
				end

				if p2 == nil then
					p2 = v
				end

				experienceSourceLanguageCallback(success and p, p2) -- inferred equivalent call
			end)
		else
			experienceSourceLanguageCallback(false, p2) -- inferred equivalent call
		end
	end

	local function localeInformationCallback(success, p) -- 1 equivalent call inferred from this helper
		if success then
			internal2:Start(function(p2, p3)
				local success2 = false

				local v = tryGetErrorMessage(p2, p3) -- inferred equivalent call
				if v ~= nil then
					v = "Experience Supported Language Language Request: " .. v
				else
					success2, v = pcall(function()
						local decoded = HttpService:JSONDecode(p3.Body)
						local languageCodes = {}

						for k, v in pairs(decoded.data) do
							languageCodes[k] = v.languageCode
						end

						for _, languageCode in languageCodes do
							for key, value in valuesByKey do
								if value.languageCode == languageCode then
									table.insert(keys, key)
								end
							end
						end
					end)
				end

				if not success2 then
					result:warning(
						"GameSettings language selector initialization: Failed to get response from Localization API for "
							.. url3 .. " with error message: " .. v
					)
				end

				if p == nil then
					p = v
				end

				experienceSupportedLanguagesCallback(success2 and success, p) -- inferred equivalent call
			end)
		else
			experienceSupportedLanguagesCallback(nil, p) -- inferred equivalent call
		end
	end

	internal:Start(function(p, p2)
		local success = false

		local v = tryGetErrorMessage(p, p2) -- inferred equivalent call
		if v ~= nil then
			v = "Locale Information Request: " .. v
		else
			success, v = pcall(function()
				local decoded = HttpService:JSONDecode(p2.Body)

				for _, v in pairs(decoded.data) do
					local languageCode = v.locale.language.languageCode
					local id = v.locale.language.id
					local name = v.locale.language.name
					local locale = v.locale.locale
					local localeId = v.locale.id
					local localeName = v.locale.name

					if experienceSettingsLocaleIds[languageCode] == locale then
						dict[id] = localeId
					end

					valuesByKey[locale] = {
						localeName = localeName,
						localeId = localeId,
						languageName = name,
						languageId = id,
						languageCode = languageCode,
					}

					localesById[localeId] = locale
					localesByName[localeName] = locale
				end
			end)
		end
		if not success then
			result:warning(
				"GameSettings language selector initialization: Failed to get response from Localization API for "
					.. url .. " with error message: " .. v
			)
		end

		localeInformationCallback(success, v) -- inferred equivalent call
	end)
end