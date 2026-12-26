local ChatTranslationOptionsServices = require(script.Parent.ChatTranslationOptionsServices)
local TextChatService = ChatTranslationOptionsServices.TextChatService
local HttpService = ChatTranslationOptionsServices.HttpService
local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Url = require(CorePackages.Workspace.Packages.CoreScriptsCommon).Url
local GameSettings = ChatTranslationOptionsServices.GameSettings
local Players = ChatTranslationOptionsServices.Players
local LocalPlayer = Players.LocalPlayer
local Utility = require(RobloxGui.Modules.Settings.Utility)
local result = require(CorePackages.Workspace.Packages.CoreScriptsInitializer).CoreLogger:new(script.Name)
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local defineFastFlag = game:DefineFastFlag("FixChatLanguageSwitcherLabel", false)
local GetFStringChatTranslationEnabledLocales = require(RobloxGui.Modules.Flags.GetFStringChatTranslationEnabledLocales)
local textChatServiceSettingsSaved = game:GetEngineFeature("TextChatServiceSettingsSaved")

local FFlagChatTranslationReadsUserGameSettings = require(CorePackages.Workspace.Packages.SharedFlags).FFlagChatTranslationReadsUserGameSettings

local formatted = RobloxTranslator:FormatByKey("Feature.SettingsHub.LanguageSelection.Unavailable")

return function(state, data, callback)
	local locales = { "en_us" }

	local byLocale = { en_us = 1 }

	local names = { "English" }

	local url = Url.LOCALE_URL
		.. string.format("v1/locales?displayValueLocale=%s", Players.LocalPlayer.LocaleId:gsub("-", "_"))
	local internal = HttpService:RequestInternal({
		Url = url,
		Method = "GET",
	})

	local function localeCodeToLanguageCodeMappingCallback(success, p)
		if not success then
			if p == nil then
				p = "Locales call did not set error message to non-nil value"
			end

			result:warning(
				"GameSettings chat language selector initialization failed to get all required information; defaulting to unavailable for the remainder of this session. Error message: "
					.. p
			)
			if defineFastFlag then
				state.ChatLanguageSelectorFrame, state.ChatLanguageSelectorLabel, state.ChatLanguageSelectorMode = Utility:AddNewRow(
					state,
					RobloxTranslator:FormatByKey("Feature.SettingsHub.Chat.ChatLanguageSelectionLabel"),
					"DropDown",
					{ formatted },
					1
				)
			else
				state.ChatLanguageSelectorFrame, state.ChatLanguageSelectorLabel, state.ChatLanguageSelectorMode = Utility:AddNewRow(
					state,
					"Chat Language",
					"DropDown",
					{ formatted },
					1
				)
			end

			state.ChatLanguageSelectorFrame.LayoutOrder = data.ChatLanguageSelectorFrame
		end

		local v

		local chatTranslationLocale = GameSettings.ChatTranslationLocale
		if chatTranslationLocale ~= "" then
			for k, locale in locales do
				if locale == chatTranslationLocale then
					v = k
				end
			end
		end

		if chatTranslationLocale == "" or v == nil then
			for k, locale in locales do
				if locale == LocalPlayer.LocaleId:gsub("-", "_") then
					v = k
					TextChatService.ChatTranslationEnabled = true
				end
			end
		end

		if v == nil then
			TextChatService.ChatTranslationEnabled = false
			v = 1
		else
			GameSettings.ChatTranslationLocale = locales[v]
		end

		LocalPlayer:SetChatTranslationSettingsLocaleId(locales[v])

		local locale_id = locales[v]

		if defineFastFlag then
			state.ChatLanguageSelectorFrame, state.ChatLanguageSelectorLabel, state.ChatLanguageSelectorMode = Utility:AddNewRow(
				state,
				"Chat Translation Language",
				"DropDown",
				names,
				v
			)
		else
			state.ChatLanguageSelectorFrame, state.ChatLanguageSelectorLabel, state.ChatLanguageSelectorMode = Utility:AddNewRow(
				state,
				"Chat Language",
				"DropDown",
				names,
				v
			)
		end
		state.ChatLanguageSelectorFrame.LayoutOrder = data.ChatLanguageSelectorFrame

		local function onChatSelectionIndexUpdated(key)
			local chatTranslationLocale = GameSettings.ChatTranslationLocale
			local locale = locales[key]
			GameSettings.ChatTranslationLocale = locale
			LocalPlayer:SetChatTranslationSettingsLocaleId(locale)
			locale_id = locale
			callback("chat_translation_locale", chatTranslationLocale, locale)
		end

		state.ChatLanguageSelectorMode.IndexChanged:connect(onChatSelectionIndexUpdated)

		local chatTranslationToggleEnabled
		if FFlagChatTranslationReadsUserGameSettings then
			chatTranslationToggleEnabled = GameSettings.ChatTranslationToggleEnabled
		else
			chatTranslationToggleEnabled = TextChatService.ChatTranslationToggleEnabled
		end

		local v2 = if chatTranslationToggleEnabled then 1 else 2
		state.ChatTranslationToggleFrame, state.ChatTranslationToggleLabel, state.ChatTranslationToggleEnabler = Utility:AddNewRow(
			state,
			RobloxTranslator:FormatByKey("Feature.SettingsHub.Chat.TranslationToggleSetting"),
			"Selector",
			{ "On", "Off" },
			v2
		)
		state.ChatTranslationToggleFrame.LayoutOrder = data.ChatTranslationToggleFrame

		state.ChatTranslationToggleEnabler.IndexChanged:connect(
			function(p)
				local chatTranslationToggleEnabled = p == 1

				local chatTranslationToggleEnabled2
				if FFlagChatTranslationReadsUserGameSettings then
					chatTranslationToggleEnabled2 = GameSettings.ChatTranslationToggleEnabled
				else
					chatTranslationToggleEnabled2 = TextChatService.ChatTranslationToggleEnabled
				end

				if chatTranslationToggleEnabled ~= chatTranslationToggleEnabled2 then
					if textChatServiceSettingsSaved then
						GameSettings.ChatTranslationToggleEnabled = chatTranslationToggleEnabled
					else
						TextChatService.ChatTranslationToggleEnabled = chatTranslationToggleEnabled
					end

					callback("chat_translation_toggle", chatTranslationToggleEnabled2, chatTranslationToggleEnabled, {
						locale_id = locale_id,
					})
				end
			end
		)

		local chatTranslationEnabled
		if FFlagChatTranslationReadsUserGameSettings then
			chatTranslationEnabled = GameSettings.ChatTranslationEnabled
		else
			chatTranslationEnabled = TextChatService.ChatTranslationEnabled
		end

		local v3 = if chatTranslationEnabled then 1 else 2
		if v3 == 2 then
			state.ChatLanguageSelectorFrame.Visible = false
			state.ChatTranslationToggleFrame.Visible = false
		end

		state.ChatTranslationFrame, state.ChatTranslationLabel, state.ChatTranslationEnabler = Utility:AddNewRow(
			state,
			RobloxTranslator:FormatByKey("Feature.SettingsHub.Chat.TranslationSetting"),
			"Selector",
			{ "On", "Off" },
			v3
		)
		state.ChatTranslationFrame.LayoutOrder = data.ChatTranslationFrame

		state.ChatTranslationEnabler.IndexChanged:connect(
			function(p)
				local chatTranslationEnabled = p == 1

				local chatTranslationEnabled2
				if FFlagChatTranslationReadsUserGameSettings then
					chatTranslationEnabled2 = GameSettings.ChatTranslationEnabled
				else
					chatTranslationEnabled2 = TextChatService.ChatTranslationEnabled
				end

				if textChatServiceSettingsSaved then
					GameSettings.ChatTranslationEnabled = chatTranslationEnabled
				else
					TextChatService.ChatTranslationEnabled = chatTranslationEnabled
				end

				callback("chat_translation", chatTranslationEnabled2, chatTranslationEnabled, {
					locale_id = LocalPlayer.LocaleId,
				})

				if p == 1 then
					state.ChatLanguageSelectorFrame.Visible = true
					state.ChatTranslationToggleFrame.Visible = true
				else
					state.ChatLanguageSelectorFrame.Visible = false
					state.ChatTranslationToggleFrame.Visible = false
				end
			end
		)
	end

	internal:Start(function(flag, p)
		local success = false
		local v

		if not flag then
			v = "Locale Code to Language Code Mapping Request: Connection error"
		elseif p.StatusCode == 401 then
			v = "Locale Code to Language Code Mapping Request: Unauthorized"
		elseif p.StatusCode < 200 or p.StatusCode >= 400 then
			v = "Locale Code to Language Code Mapping Request Status code: " .. p.StatusCode
		else
			success, v = pcall(function()
				local decoded = HttpService:JSONDecode(p.Body)

				local fStringChatTranslationEnabledLocales = GetFStringChatTranslationEnabledLocales()
				local result = fStringChatTranslationEnabledLocales:gmatch("([^,]+)")
				local keys = {}
				for key in result do
					table.insert(keys, key)
				end

				local function shouldAddLocaleAsChatTranslationOption(locale): boolean -- 1 equivalent call inferred from this helper
					for _, key in keys do
						if key == locale then
							return true
						end
					end

					return false
				end

				local i = 2
				for _, v in pairs(decoded.data) do
					local locale = v.locale.locale
					local name = v.locale.language.name

					if locale == "en_us" then
						names[1] = name
					elseif shouldAddLocaleAsChatTranslationOption(locale) then -- inferred equivalent call
						table.insert(names, name)
						locales[i] = locale
						byLocale[locale] = i
						i += 1
					end
				end
			end)
		end
		if not success then
			result:warning(
				"GameSettings chat language selector initialization: Failed to get response from Localization API for "
					.. url .. " with error message: " .. v
			)
		end

		localeCodeToLanguageCodeMappingCallback(success, v)
	end)
end