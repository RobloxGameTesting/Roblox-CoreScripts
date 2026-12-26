local parent = script.Parent
local parent2 = parent.Parent

local LocalizationService = game:GetService("LocalizationService")

local Signals = require(parent2.Signals)

local Types = require(parent.Types)
local SettingEnum = require(parent.SettingEnum)
local ValueChangedSignal = require(parent.ValueChangedSignal)
local InExperienceLocales = require(parent2.InExperienceLocales)
local Localization = InExperienceLocales.Localization

local SettingsService = {}
SettingsService.__index = SettingsService

function SettingsService.new()
	local self = {}
	local robloxLocaleId = LocalizationService.RobloxLocaleId
	self._localization = Localization.new(robloxLocaleId)
	self._settings = {}
	self._signals = {}
	self._disposables = {}
	return setmetatable(self, SettingsService)
end

function SettingsService:registerSetting(state)
	self._disposables[state.id] = {}
	if state.alreadyLocalized == nil then
		state.alreadyLocalized = true
	end
	local signal, setAvailability = Signals.createSignal(true)
	if state.onAvailabilityChanged then
		table.insert(
			self._disposables[state.id],
			Signals.createEffect(function(p)
				local result = signal(p)
				state.onAvailabilityChanged(result)
			end)
		)
	end

	if state.initialAvailability ~= nil then
		setAvailability(state.initialAvailability)
	end
	local signal2, setVisibility = Signals.createSignal(true)
	if state.onVisibilityChanged then
		table.insert(
			self._disposables[state.id],
			Signals.createEffect(function(p)
				local result = signal2(p)
				state.onVisibilityChanged(result)
			end)
		)
	end

	if state.initialVisibility ~= nil then
		setVisibility(state.initialVisibility)
	end
	self._signals[state.id] = {
		availability = signal,
		setAvailability = setAvailability,
		visibility = signal2,
		setVisibility = setVisibility,
	}
	state.subscribeAvailable = signal
	state.subscribeVisible = signal2
	if not state.alreadyLocalized then
		state.label = self:_updateLocalization(state.label)
		state.description = self:_updateLocalization(state.description)
	end
	local setting = state

	if setting.field_type == SettingEnum.Selector then
		setting = self:_registerSelector(setting)
	elseif setting.field_type == SettingEnum.Slider then
		setting = self:_registerSlider(setting)
	elseif setting.field_type == SettingEnum.Dropdown then
		setting = self:_registerDropdown(setting)
	elseif setting.field_type == SettingEnum.TextButton then
		setting = self:_registerTextButton(setting)
	elseif setting.field_type == SettingEnum.Toggle then
		setting = self:_registerToggle(setting)
	else
		error(tostring(setting.field_type) .. " is not a valid field_type")
	end

	self._settings[setting.id] = setting
	return setting
end

function SettingsService:setting(key)
	if not self._settings[key] then
		error("No setting registered with id: " .. key)
	end
	return self._settings[key]
end

function SettingsService:updateSetting(key, value)
	assert(typeof(self:setting(key)) == "table", "No setting registered with id: " .. key)
	if value.available ~= nil then
		self._signals[key].setAvailability(value.available)
	end
	if value.visible ~= nil then
		self._signals[key].setVisibility(value.visible)
	end
end

function SettingsService:disconnect()
	for _, disposable in self._disposables do
		for _, fn in disposable do
			fn()
		end
	end
	self._disposables = {}
	self._signals = {}
	self._settings = {}
end

function SettingsService:_updateLocalization(value)
	if value == nil then
		return nil
	end
	local localization = self._localization
	if typeof(value) == "string" then
		return localization:Format(value)
	end
	return localization:Format(value.key, value.args)
end

function SettingsService:_registerToggle(setting)
	return setting
end

function SettingsService:_registerOptions(alreadyLocalized: boolean, list)
	for _, item in ipairs(list) do
		if not alreadyLocalized then
			item.text = self:_updateLocalization(item.text)
		end
		local v = item.initialAvailability == nil or item.initialAvailability

		if item.onAvailabilityChanged then
			item.onAvailabilityChanged(v)
		end
	end
	return list
end

function SettingsService:_registerSlider(setting)
	if not setting.alreadyLocalized then
		setting.sliderLeftLabel = self:_updateLocalization(setting.sliderLeftLabel)
		setting.sliderRightLabel = self:_updateLocalization(setting.sliderRightLabel)
	end
	return setting
end

function SettingsService:_registerTextButton(setting)
	if not setting.alreadyLocalized then
		setting.text = self:_updateLocalization(setting.text)
	end

	return setting
end

function SettingsService:_registerDropdown(setting)
	if not setting.alreadyLocalized then
		setting.placeholder = self:_updateLocalization(setting.placeholder)
	end
	setting.onMenuOpenChange = setting.onMenuOpenChange or ValueChangedSignal.new(nil)
	setting.options = self:_registerOptions(setting.alreadyLocalized, setting.options)
	return setting
end

function SettingsService:_registerSelector(setting)
	if not setting.alreadyLocalized then
		setting.placeholder = self:_updateLocalization(setting.placeholder)
	end
	setting.options = self:_registerOptions(setting.alreadyLocalized, setting.options)
	return setting
end

return SettingsService